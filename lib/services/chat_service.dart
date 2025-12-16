import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/match_model.dart';
import '../models/message_model.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 1. Get Chats (Inbox Stream)
  // Listening to matches collection where users contains currentUserId [cite: 168]
  Stream<List<MatchModel>> getMatchesStream(String currentUserId) {
    return _firestore
        .collection('matches')
        .where('users', arrayContains: currentUserId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return MatchModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // 2. Get Messages (Chat Room Stream)
  // Listening to matches/{matchId}/messages ordered by timestamp [cite: 169]
  Stream<List<MessageModel>> getMessagesStream(String matchId) {
    return _firestore
        .collection('matches')
        .doc(matchId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        // UPDATED: Passing doc.id so we can delete specific messages later
        return MessageModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // 3. Send Message
  // Add doc to messages subcollection AND update lastMessage in main matches doc [cite: 170]
  Future<void> sendMessage(String matchId, MessageModel message) async {
    try {
      // A. Add the message to the subcollection
      await _firestore
          .collection('matches')
          .doc(matchId)
          .collection('messages')
          .add(message.toMap());

      // B. Update the parent match document (for the Inbox view)
      await _firestore.collection('matches').doc(matchId).update({
        'lastMessage': message.text,
        'lastMessageTime': message.timestamp,
      });
    } catch (e) {
      print("Error sending message: $e");
    }
  }

  // 4. Mark Messages as Read (The "Seen" Logic)
  // Simplified logic to avoid "Composite Index" errors by filtering locally
  Future<void> markMessagesAsRead(String matchId, String currentUserId) async {
    try {
      // Get ALL unread messages
      final querySnapshot = await _firestore
          .collection('matches')
          .doc(matchId)
          .collection('messages')
          .where('isRead', isEqualTo: false)
          .get();

      if (querySnapshot.docs.isEmpty) return;

      final batch = _firestore.batch();
      bool hasUpdates = false;

      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        // Only mark as read if *I* didn't send it (so I don't read my own msg)
        if (data['senderId'] != currentUserId) {
          batch.update(doc.reference, {'isRead': true});
          hasUpdates = true;
        }
      }

      if (hasUpdates) {
        await batch.commit();
      }
    } catch (e) {
      print("Error marking messages as read: $e");
    }
  }

  // 5. Delete Message
  Future<void> deleteMessage(String matchId, String messageId) async {
    try {
      await _firestore
          .collection('matches')
          .doc(matchId)
          .collection('messages')
          .doc(messageId)
          .delete();
    } catch (e) {
      print("Error deleting message: $e");
    }
  }
}