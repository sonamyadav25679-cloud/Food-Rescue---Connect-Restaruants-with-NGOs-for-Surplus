import 'package:flutter/material.dart';
import '../models/message.dart';
import '../models/firebase_user.dart';
import '../services/firebase_message_service.dart';

class FirebaseMessageProvider with ChangeNotifier {
  FirebaseMessageService? _messageService;
  bool _firebaseAvailable = false;

  List<Map<String, dynamic>> _conversations = [];
  List<Message> _currentMessages = [];
  bool _isLoading = false;
  String? _error;
  int _unreadCount = 0;

  FirebaseMessageProvider() {
    _initializeFirebase();
  }

  void _initializeFirebase() {
    try {
      // Try to create the service - if Firebase is not available, it will fail
      _messageService = FirebaseMessageService();
      _firebaseAvailable = true;
    } catch (e) {
      print('Firebase not available for messaging: $e');
      _firebaseAvailable = false;
      _messageService = null;
    }
  }

  List<Map<String, dynamic>> get conversations => _conversations;
  List<Message> get currentMessages => _currentMessages;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get unreadCount => _unreadCount;

  // Load conversations for current user
  Future<void> loadConversations({String? userId}) async {
    if (userId == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (_firebaseAvailable && _messageService != null) {
        _conversations = await _messageService!.getConversationsForUser(userId);
        _unreadCount = await _messageService!.getUnreadMessageCount(userId);
      } else {
        // Fallback to mock data when Firebase is not available
        _conversations = [];
        _unreadCount = 0;
      }
    } catch (e) {
      _error = e.toString();
      print('Error loading conversations: $e');
      // Fallback to empty state
      _conversations = [];
      _unreadCount = 0;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load messages between two users
  void loadMessagesBetweenUsers(String userId1, String userId2) {
    if (_firebaseAvailable && _messageService != null) {
      _messageService!.getMessagesBetweenUsers(userId1, userId2).listen((messages) {
        _currentMessages = messages;
        notifyListeners();
      });
    } else {
      // Fallback to empty messages when Firebase is not available
      _currentMessages = [];
      notifyListeners();
    }
  }

  // Send a text message
  Future<bool> sendMessage({
    required String senderId,
    required String receiverId,
    required String content,
    String? donationId,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final message = Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        senderId: senderId,
        receiverId: receiverId,
        content: content,
        timestamp: DateTime.now(),
        isRead: false,
        donationId: donationId,
      );

      await _messageService!.sendMessage(message);

      // Update unread count for receiver
      _unreadCount = await _messageService!.getUnreadMessageCount(receiverId);

      return true;
    } catch (e) {
      _error = e.toString();
      print('Error sending message: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Send an image message
  Future<bool> sendImageMessage({
    required String senderId,
    required String receiverId,
    required String imageUrl,
    String? donationId,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (_firebaseAvailable && _messageService != null) {
        await _messageService!.sendImageMessage(senderId, receiverId, imageUrl, donationId: donationId);
        return true;
      } else {
        // Simulate successful image message sending when Firebase is not available
        print('Firebase not available - simulating image message send');
        return true;
      }
    } catch (e) {
      _error = e.toString();
      print('Error sending image message: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Mark messages as read
  Future<void> markMessagesAsRead(String userId, String partnerId) async {
    try {
      if (_firebaseAvailable && _messageService != null) {
        await _messageService!.markMessagesAsRead(userId, partnerId);
      }
      // Reload conversations to update unread counts
      await loadConversations(userId: userId);
    } catch (e) {
      _error = e.toString();
      print('Error marking messages as read: $e');
      notifyListeners();
    }
  }

  // Delete message
  Future<bool> deleteMessage(String messageId) async {
    try {
      if (_firebaseAvailable && _messageService != null) {
        await _messageService!.deleteMessage(messageId);
        return true;
      } else {
        // Simulate successful deletion when Firebase is not available
        print('Firebase not available - simulating message deletion');
        return true;
      }
    } catch (e) {
      _error = e.toString();
      print('Error deleting message: $e');
      return false;
    }
  }

  // Get conversation partner info
  Future<FirebaseUser?> getConversationPartner(String partnerId) async {
    // This would typically come from the user service
    // For now, return null - implement when user service is available
    return null;
  }

  // Clear current messages
  void clearCurrentMessages() {
    _currentMessages = [];
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Refresh conversations
  Future<void> refreshConversations(String userId) async {
    await loadConversations(userId: userId);
  }
}