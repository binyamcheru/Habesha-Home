import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../models/chat_model.dart';
import '../../services/chat_service.dart';
import 'chat_detail_screen.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = ChatService();
    final currentUser = FirebaseAuth.instance.currentUser;
    final theme = Theme.of(context);

    if (currentUser == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(title: const Text('Messages'), elevation: 0, backgroundColor: Colors.white, foregroundColor: Colors.black),
        body: const Center(child: Text('Please log in to see your messages')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        title: const Text('Messages', 
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: Color(0xFF1A1C1E))),
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF1A1C1E),
        elevation: 0,
        centerTitle: false,
      ),
      body: StreamBuilder<List<ChatRoom>>(
        stream: service.getUserChats(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final chats = snapshot.data ?? [];

          if (chats.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   Container(
                    padding: const EdgeInsets.all(32),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.chat_bubble_outline_rounded, size: 64, color: Colors.grey[300]),
                  ),
                  const SizedBox(height: 24),
                  const Text('No messages yet',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 8),
                  Text('Contact a host to start chatting',
                    style: TextStyle(color: Colors.grey[500])),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            itemCount: chats.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final chat = chats[index];
              
              // Determine Other User Name
              // This is basic; in a real app, you might fetch user profiles or have correct updated maps
              String otherName = 'User';
              final otherId = chat.participants.firstWhere((id) => id != currentUser.uid, orElse: () => '');
              
              // Try to get name from stored map if available
              // Try to get name from stored map if available
               if (chat.userInfo.containsKey(otherId)) {
                // This logic depends on how 'otherUser' map handles IDs. 
                // The current ChatService dummy implementation puts CurrentUser info there, 
                // but real implementation should probably put BOTH or fetch dynamically.
                // For MVP, we'll try to use listing title or a generic fallback if logic isn't perfect
                otherName = chat.userInfo[otherId]?['name'] ?? 'Hosted by Owner'; 
              } else {
                 // Fallback if we don't have the other user's name stored directly suitable for display
                 // Ideally we query the User collection or store both names at creation
                 otherName = 'Host of ${chat.listingTitle}';
              }

              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatDetailScreen(
                        chatId: chat.id,
                        otherUserName: otherName,
                        listingTitle: chat.listingTitle,
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                          image: chat.listingImage.isNotEmpty 
                            ? DecorationImage(image: NetworkImage(chat.listingImage), fit: BoxFit.cover)
                            : null,
                        ),
                        child: chat.listingImage.isEmpty ? Icon(Icons.person, color: theme.colorScheme.primary) : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    otherName,
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  timeago.format(chat.lastMessageTime, locale: 'en_short'),
                                  style: TextStyle(fontSize: 12, color: Colors.grey[400], fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              chat.lastMessage.isNotEmpty ? chat.lastMessage : 'Started a conversation',
                              style: TextStyle(
                                color: chat.lastMessage.isNotEmpty ? Colors.grey[600] : Colors.grey[400],
                                fontSize: 13,
                                fontWeight: chat.lastMessage.isNotEmpty ? FontWeight.w500 : FontWeight.w400,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
