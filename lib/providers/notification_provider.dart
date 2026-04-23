import 'package:flutter/material.dart';
import '../models/notification.dart';
import '../models/message.dart';
import '../services/api_service.dart';
import '../services/mock_service.dart';

class NotificationProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final MockService _mockService = MockService();

  List<AppNotification> _notifications = [];
  List<Message> _messages = [];
  bool _isLoading = false;

  List<AppNotification> get notifications => _notifications;
  List<AppNotification> get unreadNotifications =>
      _notifications.where((n) => !n.isRead).toList();
  List<Message> get messages => _messages;
  bool get isLoading => _isLoading;
  int get unreadCount => unreadNotifications.length;

  Future<void> loadNotifications(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _notifications = await _apiService.getNotifications(userId);
    } catch (e) {
      print('Error loading notifications: $e, using mock data');
      _notifications = _mockService.getNotifications(userId);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMessages(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _messages = await _apiService.getMessages(userId);
    } catch (e) {
      print('Error loading messages: $e, using mock data');
      _messages = _mockService.getMessages(userId);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _apiService.markNotificationAsRead(notificationId);
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(isRead: true);
        notifyListeners();
      }
    } catch (e) {
      print('Error marking notification as read: $e, using mock');
      _mockService.markNotificationAsRead(notificationId);
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(isRead: true);
        notifyListeners();
      }
    }
  }

  Future<void> sendMessage(Message message) async {
    try {
      final sentMessage = await _apiService.sendMessage(message);
      _messages.add(sentMessage);
      notifyListeners();
    } catch (e) {
      print('Error sending message: $e, using mock');
      _mockService.sendMessage(message);
      _messages.add(message);
      notifyListeners();
    }
  }

  Future<void> markMessageAsRead(String messageId) async {
    try {
      await _apiService.markMessageAsRead(messageId);
      final index = _messages.indexWhere((m) => m.id == messageId);
      if (index != -1) {
        _messages[index] = _messages[index].copyWith(isRead: true);
        notifyListeners();
      }
    } catch (e) {
      print('Error marking message as read: $e, using mock');
      _mockService.markMessageAsRead(messageId);
      final index = _messages.indexWhere((m) => m.id == messageId);
      if (index != -1) {
        _messages[index] = _messages[index].copyWith(isRead: true);
        notifyListeners();
      }
    }
  }

  List<Message> getConversation(String userId1, String userId2) {
    return _messages.where((m) =>
        (m.senderId == userId1 && m.receiverId == userId2) ||
        (m.senderId == userId2 && m.receiverId == userId1)).toList();
  }

  void addNotification(AppNotification notification) {
    _notifications.insert(0, notification);
    notifyListeners();
  }

  void clearAllNotifications() {
    _notifications.clear();
    notifyListeners();
  }
}