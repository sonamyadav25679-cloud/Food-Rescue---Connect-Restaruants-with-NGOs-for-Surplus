import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message.dart';

class FirebaseMessageService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Send a message
  Future<void> sendMessage(Message message) async {
    try {
      await _firestore.collection('messages').doc(message.id).set(message.toJson());
    } catch (e) {
      print('Error sending message: $e');
      throw e;
    }
  }

  // Get messages between two users
  Stream<List<Message>> getMessagesBetweenUsers(String userId1, String userId2) {
    return _firestore
        .collection('messages')
        .where('senderId', whereIn: [userId1, userId2])
        .where('receiverId', whereIn: [userId1, userId2])
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Message.fromJson(doc.data())).toList());
  }

  // Get all conversations for a user
  Future<List<Map<String, dynamic>>> getConversationsForUser(String userId) async {
    try {
      // Get all messages where user is sender or receiver
      final sentMessages = await _firestore
          .collection('messages')
          .where('senderId', isEqualTo: userId)
          .get();

      final receivedMessages = await _firestore
          .collection('messages')
          .where('receiverId', isEqualTo: userId)
          .get();

      final allMessages = [...sentMessages.docs, ...receivedMessages.docs];

      // Group by conversation partner
      final conversations = <String, Map<String, dynamic>>{};

      for (final doc in allMessages) {
        final data = doc.data();
        final message = Message.fromJson(data);
        final partnerId = message.senderId == userId ? message.receiverId : message.senderId;

        if (!conversations.containsKey(partnerId)) {
          conversations[partnerId] = {
            'partnerId': partnerId,
            'lastMessage': message,
            'unreadCount': 0,
          };
        }

        // Update last message if newer
        final existingLastMessage = conversations[partnerId]!['lastMessage'] as Message;
        if (message.timestamp.isAfter(existingLastMessage.timestamp)) {
          conversations[partnerId]!['lastMessage'] = message;
        }

        // Count unread messages
        if (message.receiverId == userId && !message.isRead) {
          conversations[partnerId]!['unreadCount']++;
        }
      }

      return conversations.values.toList();
    } catch (e) {
      print('Error getting conversations: $e');
      return [];
    }
  }

  // Mark messages as read
  Future<void> markMessagesAsRead(String userId, String partnerId) async {
    try {
      final batch = _firestore.batch();

      final unreadMessages = await _firestore
          .collection('messages')
          .where('senderId', isEqualTo: partnerId)
          .where('receiverId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      for (final doc in unreadMessages.docs) {
        batch.update(doc.reference, {'isRead': true});
      }

      await batch.commit();
    } catch (e) {
      print('Error marking messages as read: $e');
      throw e;
    }
  }

  // Get unread message count for user
  Future<int> getUnreadMessageCount(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('messages')
          .where('receiverId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      return snapshot.docs.length;
    } catch (e) {
      print('Error getting unread count: $e');
      return 0;
    }
  }

  // Delete message
  Future<void> deleteMessage(String messageId) async {
    try {
      await _firestore.collection('messages').doc(messageId).delete();
    } catch (e) {
      print('Error deleting message: $e');
      throw e;
    }
  }

  // Send image message
  Future<void> sendImageMessage(String senderId, String receiverId, String imageUrl, {String? donationId}) async {
    final message = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: senderId,
      receiverId: receiverId,
      content: '[Image]',
      timestamp: DateTime.now(),
      isRead: false,
      donationId: donationId,
    );

    // In a real implementation, you'd store the image URL in the message content or a separate field
    await sendMessage(message);
  }
}