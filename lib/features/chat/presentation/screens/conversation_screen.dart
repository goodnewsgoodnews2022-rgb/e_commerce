// conversation_screen.dart – with visible input and auto‑scroll
// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ConversationScreen extends StatefulWidget {
  final String conversationId;
  final String storeName;

  const ConversationScreen({
    super.key,
    required this.conversationId,
    required this.storeName,
  });

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final SupabaseClient _supabase = Supabase.instance.client;

  List<Map<String, dynamic>> _messages = [];
  final Set<String> _messageIds = {};
  RealtimeChannel? _chatChannel;

  @override
  void initState() {
    super.initState();
    _fetchMessages();
    _subscribeToRealtimeChat();
  }

  // ---------- Load messages ----------
  Future<void> _fetchMessages() async {
    final response = await _supabase
        .from('messages')
        .select()
        .eq('conversation_id', widget.conversationId)
        .order('created_at', ascending: true);

    final newMessages = List<Map<String, dynamic>>.from(response);
    setState(() {
      _messages = newMessages;
      _messageIds.clear();
      _messageIds.addAll(_messages.map((m) => m['id'].toString()));
    });
    _scrollToBottom();
  }

  // ---------- Realtime subscription ----------
  void _subscribeToRealtimeChat() {
    _chatChannel = _supabase
        .channel('chat_${widget.conversationId}')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'conversation_id',
            value: widget.conversationId,
          ),
          callback: (payload) {
            final newMsg = payload.newRecord;
            final id = newMsg['id'].toString();
            if (!_messageIds.contains(id)) {
              setState(() {
                _messages.add(newMsg);
                _messageIds.add(id);
              });
              _scrollToBottom();
            }
          },
        )
        .subscribe();
  }

  // ---------- Send message ----------
  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final content = _messageController.text.trim();
    _messageController.clear();

    try {
      await _supabase.from('messages').insert({
        'conversation_id': widget.conversationId,
        'sender_id': _supabase.auth.currentUser?.id,
        'content': content,
        'message_type': 'text',
      });

      // Update conversation's last_message
      await _supabase.from('conversations').update({
        'last_message': content,
        'last_message_at': DateTime.now().toIso8601String(),
      }).eq('id', widget.conversationId);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send: $e'), backgroundColor: Colors.red),
      );
    }
  }

  // ---------- Auto‑scroll to latest message ----------
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _chatChannel?.unsubscribe();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ---------- Build ----------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.storeName)),
      body: Column(
        children: [
          // Message list – reverse: true so new messages appear at bottom
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              reverse: true, // ← latest messages at bottom
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                // Reverse index so we show newest first? Actually with reverse:true,
                // index 0 is the last message. So we need to access messages from the end.
                final msg = _messages[_messages.length - 1 - index];
                final isMe = msg['sender_id'] == _supabase.auth.currentUser?.id;

                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isMe ? Theme.of(context).colorScheme.primary : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      msg['content'] ?? '',
                      style: TextStyle(color: isMe ? Colors.white : Colors.black87),
                    ),
                  ),
                );
              },
            ),
          ),

          // ---------- Input area (always visible) ----------
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 6,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.attach_file),
                    onPressed: () {},
                  ),
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: const InputDecoration(
                        hintText: 'Type a message...',
                        border: InputBorder.none,
                        filled: true,
                        fillColor: Color(0xFFF0F0F0),
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.send, color: Theme.of(context).colorScheme.primary),
                    onPressed: _sendMessage,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}