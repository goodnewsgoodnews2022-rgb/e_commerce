// ignore_for_file: unused_local_variable, prefer_function_declarations_over_variables

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ============================================================
//  MAIN SCREEN - Entry point (decides Inbox vs Chat)
// ============================================================

class StoreMessageScreen extends StatelessWidget {
  final String storeId;
  final String storeName;
  final String ownerId;
  final String? storeImageUrl;

  const StoreMessageScreen({
    super.key,
    required this.storeId,
    required this.storeName,
    required this.ownerId,
    this.storeImageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Messages')),
        body: const Center(child: Text('Please log in to view messages.')),
      );
    }

    // If current user is the store owner -> show inbox of all customers
    if (user.id == ownerId) {
      return _InboxScreen(
        storeId: storeId,
        ownerId: ownerId,
        storeName: storeName,
        storeImageUrl: storeImageUrl,
      );
    }

    // Otherwise (customer) -> open direct chat with the owner
    return _ChatScreen(
      storeId: storeId,
      senderId: user.id,
      receiverId: ownerId,
      storeName: storeName,
      otherUserName: 'Store Owner', // could be replaced with owner's name
      otherUserImageUrl: storeImageUrl,
    );
  }
}

// ============================================================
//  INBOX SCREEN (for store owners)
// ============================================================

class _InboxScreen extends StatefulWidget {
  final String storeId;
  final String ownerId;
  final String storeName;
  final String? storeImageUrl;

  const _InboxScreen({
    required this.storeId,
    required this.ownerId,
    required this.storeName,
    this.storeImageUrl,
  });

  @override
  State<_InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<_InboxScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _conversations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchConversations();
  }

  Future<void> _fetchConversations() async {
    setState(() => _isLoading = true);
    try {
      // Get all messages for this store where the owner is either sender or receiver.
      final response = await _supabase
          .from('store_messages')
          .select(
              'sender_id, receiver_id, content, created_at, sender:users!sender_id(first_name, last_name)')
          .or(
              'store_id.eq.${widget.storeId},and(sender_id.eq.${widget.ownerId},receiver_id.neq.${widget.ownerId}),and(receiver_id.eq.${widget.ownerId},sender_id.neq.${widget.ownerId})')
          .order('created_at', ascending: false);

      // Extract unique conversation partners (the customer)
      Map<String, Map<String, dynamic>> uniqueCustomers = {};
      for (var msg in response) {
        final senderId = msg['sender_id'] as String;
        final receiverId = msg['receiver_id'] as String;
        final otherId = (senderId == widget.ownerId) ? receiverId : senderId;

        if (otherId == widget.ownerId) continue;

        if (!uniqueCustomers.containsKey(otherId)) {
          final senderData = msg['sender'] as Map?;
          final name = senderData != null
              ? '${senderData['first_name'] ?? ''} ${senderData['last_name'] ?? ''}'.trim()
              : 'User';
          uniqueCustomers[otherId] = {
            'user_id': otherId,
            'name': name.isEmpty ? 'Customer' : name,
            'last_message': msg['content'] ?? '',
            'last_time': msg['created_at'],
          };
        }
      }

      setState(() {
        _conversations = uniqueCustomers.values.toList();
        _conversations.sort((a, b) => (b['last_time'] as String)
            .compareTo(a['last_time'] as String));
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading inbox: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.storeName} - Inbox'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _conversations.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No customer messages yet.'),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _conversations.length,
                  itemBuilder: (ctx, index) {
                    final conv = _conversations[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.grey[300],
                        child: Text(
                          conv['name'][0].toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(conv['name']),
                      subtitle: Text(
                        conv['last_message'] ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),
                      trailing: Text(
                        _formatTime(conv['last_time']),
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => _ChatScreen(
                              storeId: widget.storeId,
                              senderId: widget.ownerId,
                              receiverId: conv['user_id'],
                              storeName: widget.storeName,
                              otherUserName: conv['name'],
                              otherUserImageUrl: null,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }

  String _formatTime(String? timestamp) {
    if (timestamp == null) return '';
    try {
      final time = DateTime.parse(timestamp);
      final now = DateTime.now();
      if (time.day == now.day && time.month == now.month && time.year == now.year) {
        return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
      }
      return '${time.day}/${time.month}/${time.year}';
    } catch (_) {
      return '';
    }
  }
}

// ============================================================
//  CHAT SCREEN (Direct 1-on-1 messages)
// ============================================================

class _ChatScreen extends StatefulWidget {
  final String storeId;
  final String senderId;
  final String receiverId;
  final String storeName;
  final String otherUserName;
  final String? otherUserImageUrl;

  const _ChatScreen({
    required this.storeId,
    required this.senderId,
    required this.receiverId,
    required this.storeName,
    required this.otherUserName,
    this.otherUserImageUrl,
  });

  @override
  State<_ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<_ChatScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;

  late final Stream<List<Map<String, dynamic>>> _messageStream;

  @override
  void initState() {
    super.initState();
    _fetchMessages();
    _subscribeToMessages();
  }

  void _subscribeToMessages() {
    _messageStream = _supabase
        .from('store_messages')
        .stream(primaryKey: ['id'])
        .eq('store_id', widget.storeId)
        .order('created_at', ascending: true);

    _messageStream.listen((data) {
      if (mounted) {
        final newMessages = data.where((message) {
          final isOutgoing = message['sender_id'] == widget.senderId &&
              message['receiver_id'] == widget.receiverId;
          final isIncoming = message['sender_id'] == widget.receiverId &&
              message['receiver_id'] == widget.senderId;
          return isOutgoing || isIncoming;
        }).toList();
        setState(() {
          _messages.clear();
          _messages.addAll(newMessages);
        });
        _scrollToBottom();
      }
    });
  }

  Future<void> _fetchMessages() async {
    setState(() => _isLoading = true);
    try {
      final response = await _supabase
          .from('store_messages')
          .select('*')
          .or(
              'store_id.eq.${widget.storeId},and(sender_id.eq.${widget.senderId},receiver_id.eq.${widget.receiverId}),and(sender_id.eq.${widget.receiverId},receiver_id.eq.${widget.senderId})')
          .order('created_at', ascending: true);

      setState(() {
        _messages.clear();
        _messages.addAll(List<Map<String, dynamic>>.from(response));
      });
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load messages: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _sendMessage() async {
    final content = _messageController.text.trim();
    if (content.isEmpty || _isSending) return;

    setState(() => _isSending = true);

    try {
      await _supabase.from('store_messages').insert({
        'store_id': widget.storeId,
        'sender_id': widget.senderId,
        'receiver_id': widget.receiverId,
        'content': content,
        'created_at': DateTime.now().toIso8601String(),
      });

      _messageController.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _supabase.auth.currentUser;
    final isSender = (senderId) => senderId == user?.id;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundImage: widget.otherUserImageUrl != null
                  ? NetworkImage(widget.otherUserImageUrl!)
                  : null,
              child: widget.otherUserImageUrl == null
                  ? Text(widget.otherUserName[0].toUpperCase())
                  : null,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.otherUserName,
                    style: const TextStyle(fontSize: 16),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    widget.storeName,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.normal),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                    ? const Center(
                        child: Text('No messages yet. Say hello!'),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 16,
                        ),
                        itemCount: _messages.length,
                        itemBuilder: (ctx, index) {
                          final msg = _messages[index];
                          final sentByMe = msg['sender_id'] == user?.id;

                          return Align(
                            alignment: sentByMe
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: sentByMe
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context)
                                        .colorScheme
                                        .surfaceContainerHighest,
                                borderRadius: BorderRadius.only(
                                  topLeft: const Radius.circular(16),
                                  topRight: const Radius.circular(16),
                                  bottomLeft: sentByMe
                                      ? const Radius.circular(16)
                                      : const Radius.circular(4),
                                  bottomRight: sentByMe
                                      ? const Radius.circular(4)
                                      : const Radius.circular(16),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    msg['content'] ?? '',
                                    style: TextStyle(
                                      color: sentByMe ? Colors.white : null,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _formatTime(msg['created_at']),
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: sentByMe
                                          ? Colors.white70
                                          : Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(
                top: BorderSide(
                  color: Colors.grey[300]!,
                  width: 0.5,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(24)),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.transparent,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                IconButton(
                  onPressed: _isSending ? null : _sendMessage,
                  icon: _isSending
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send),
                  color: Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(String? timestamp) {
    if (timestamp == null) return '';
    try {
      final time = DateTime.parse(timestamp);
      return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '';
    }
  }
}