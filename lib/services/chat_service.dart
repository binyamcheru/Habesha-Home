import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/chat_model.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Start or Get existing Chat
  Future<String> startChat({
    required String ownerId,
    required String listingId,
    required String listingTitle,
    required String listingImage,
  }) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw 'User must be logged in';

    // Check if chat room already exists
    final query = await _firestore
        .collection('chats')
        .where('participants', arrayContains: currentUser.uid)
        .get();

    final exisitingRoom = query.docs.where((doc) {
      final data = doc.data();
      return (data['participants'] as List).contains(ownerId) && 
             data['listingId'] == listingId;
    }).firstOrNull;

    if (exisitingRoom != null) {
      return exisitingRoom.id; // Return existing room ID
    }

    // Create new room
    final roomData = {
      'participants': [currentUser.uid, ownerId],
      'listingId': listingId,
      'listingTitle': listingTitle,
      'listingImage': listingImage,
      'lastMessage': '',
      'lastMessageTime': FieldValue.serverTimestamp(),
      'startedAt': FieldValue.serverTimestamp(),
      // Store user minimal info for easier list display without extra fetches
      'users': {
        currentUser.uid: {
          'name': currentUser.displayName ?? 'Renter',
          'photo': currentUser.photoURL ?? '',
        }
        // Owner info will be fetched or stored later, for now we rely on IDs
      }
    };

    final docRef = await _firestore.collection('chats').add(roomData);
    return docRef.id;
  }

  // Send Message
  Future<void> sendMessage(String chatId, String text) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw 'User must be logged in';
    if (text.trim().isEmpty) return;

    final messageData = {
      'senderId': currentUser.uid,
      'text': text.trim(),
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    };

    final batch = _firestore.batch();
    
    // Add message to subcollection
    final msgRef = _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc();
    batch.set(msgRef, messageData);

    // Update Room's last message
    final roomRef = _firestore.collection('chats').doc(chatId);
    batch.update(roomRef, {
      'lastMessage': text.trim(),
      'lastMessageTime': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  // Get User's Chats (Inbox)
  Stream<List<ChatRoom>> getUserChats() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return const Stream.empty();

    return _firestore
        .collection('chats')
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatRoom.fromFirestore(doc.data(), doc.id))
            .toList());
  }

  // Get Messages for a specific chat
  Stream<List<ChatMessage>> getMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatMessage.fromFirestore(doc.data(), doc.id))
            .toList());
  }
}
