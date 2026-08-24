// chat_list_screen.dart
// ignore_for_file: deprecated_member_use, unnecessary_underscores

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'conversation_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final _supabase = Supabase.instance.client;

  String? get _currentUserId => _supabase.auth.currentUser?.id;

  // Cache for user/store names & avatars
  final Map<String, Map<String, String>> _participantCache = {};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_currentUserId == null) {
      return const Scaffold(
        body: Center(child: Text('Please log in to view your conversations.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
        ],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _supabase
            .from('conversations')
            .stream(primaryKey: ['id'])
            .order('last_message_at', ascending: false),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final conversations = (snapshot.data ?? []).where((chat) {
            final participants = List<String>.from(chat['participants'] ?? []);
            return participants.contains(_currentUserId);
          }).toList();

          if (conversations.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: conversations.length,
            separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
            itemBuilder: (context, index) {
              final chat = conversations[index];
              final conversationId = chat['id'];
              final participants = List<String>.from(chat['participants'] ?? []);
              final otherUserId = participants.firstWhere(
                (id) => id != _currentUserId,
                orElse: () => '',
              );

              // Fetch participant details (name, avatar) asynchronously
              return FutureBuilder<Map<String, String>>(
                future: _fetchParticipantDetails(otherUserId),
                builder: (context, participantSnapshot) {
                  if (participantSnapshot.connectionState == ConnectionState.waiting) {
                    return const ListTile(
                      leading: CircleAvatar(child: CircularProgressIndicator()),
                      title: Text('Loading...'),
                    );
                  }

                  final details = participantSnapshot.data ?? {};
                  final name = details['name'] ?? 'Unknown User';
                  final avatarUrl = details['avatar'] ?? '';

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: CircleAvatar(
                      radius: 26,
                      backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                      backgroundImage: avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
                      child: avatarUrl.isEmpty
                          ? Text(
                              name.isNotEmpty ? name[0].toUpperCase() : '?',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            )
                          : null,
                    ),
                    title: Text(
                      name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    subtitle: Text(
                      chat['last_message'] ?? 'No messages yet',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _formatTime(chat['last_message_at']),
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ConversationScreen(
                            conversationId: conversationId,
                            storeName: name,
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  // ---------- Helpers ----------

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          const Text(
            'No conversations yet',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'When you message sellers or buyers, your chats will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Future<Map<String, String>> _fetchParticipantDetails(String userId) async {
    if (userId.isEmpty) return {'name': 'Unknown', 'avatar': ''};

    // Check cache first
    if (_participantCache.containsKey(userId)) {
      return _participantCache[userId]!;
    }

    try {
      // 1. Check if this user has a store (they are a seller)
      final storeResponse = await _supabase
          .from('stores')
          .select('store_name, store_image_url')
          .eq('owner_id', userId)
          .maybeSingle();

      if (storeResponse != null) {
        final details = <String, String>{
          'name': storeResponse['store_name']?.toString() ?? 'Store Owner',
          'avatar': storeResponse['store_image_url']?.toString() ?? '',
        };
        _participantCache[userId] = details;
        return details;
      }

      // 2. If no store, fetch profile from a 'profiles' table (you may have one)
      final profileResponse = await _supabase
          .from('profiles')
          .select('full_name, avatar_url')
          .eq('id', userId)
          .maybeSingle();

      final name = profileResponse?['full_name']?.toString() ?? 'User';
      final avatar = profileResponse?['avatar_url']?.toString() ?? '';
      final details = <String, String>{'name': name, 'avatar': avatar};
      _participantCache[userId] = details;
      return details;
    } catch (e) {
      return {'name': 'User', 'avatar': ''};
    }
  }

  String _formatTime(dynamic timestamp) {
    if (timestamp == null) return '';
    try {
      final time = DateTime.parse(timestamp.toString()).toLocal();
      final now = DateTime.now();
      if (now.difference(time).inDays > 0) {
        return '${time.day}/${time.month}';
      } else {
        return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
      }
    } catch (_) {
      return '';
    }
  }
}