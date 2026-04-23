import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:overlay_support/overlay_support.dart';
import '../models/firebase_notification.dart';

class FirebaseNotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  // Navigation callback for handling notification taps
  Function(String route, Map<String, dynamic> data)? onNotificationTap;

  // Create a new notification
  Future<void> createNotification(FirebaseNotification notification) async {
    try {
      await _firestore.collection('notifications').doc(notification.id).set(notification.toFirestore());

      // Send push notification if FCM token exists
      await _sendPushNotification(notification);
    } catch (e) {
      print('Error creating notification: $e');
      rethrow;
    }
  }

  // Get notifications for a user
  Stream<List<FirebaseNotification>> getNotificationsForUser(String userId) {
    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => FirebaseNotification.fromFirestore(doc)).toList();
    });
  }

  // Get unread notifications count
  Stream<int> getUnreadCount(String userId) {
    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).update({
        'isRead': true,
      });
    } catch (e) {
      print('Error marking notification as read: $e');
      rethrow;
    }
  }

  // Mark all notifications as read for a user
  Future<void> markAllAsRead(String userId) async {
    try {
      final batch = _firestore.batch();

      final snapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      for (final doc in snapshot.docs) {
        batch.update(doc.reference, {'isRead': true});
      }

      await batch.commit();
    } catch (e) {
      print('Error marking all notifications as read: $e');
      rethrow;
    }
  }

  // Delete notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).delete();
    } catch (e) {
      print('Error deleting notification: $e');
      rethrow;
    }
  }

  // Delete all notifications for a user
  Future<void> deleteAllNotifications(String userId) async {
    try {
      final batch = _firestore.batch();

      final snapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .get();

      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    } catch (e) {
      print('Error deleting all notifications: $e');
      rethrow;
    }
  }

  // Send push notification via FCM
  Future<void> _sendPushNotification(FirebaseNotification notification) async {
    try {
      // Get user's FCM token
      final userDoc = await _firestore.collection('users').doc(notification.userId).get();
      if (!userDoc.exists) return;

      final userData = userDoc.data();
      final fcmToken = userData?['fcmToken'] as String?;
      if (fcmToken == null) return;

      // In a real implementation, you would send the notification via FCM HTTP API
      // or use Firebase Cloud Functions. For now, we'll just log it.
      print('Sending push notification to $fcmToken: ${notification.title}');

      // TODO: Implement actual FCM sending
      // This would typically be done via Firebase Cloud Functions or a backend service

    } catch (e) {
      print('Error sending push notification: $e');
    }
  }

  // Get FCM token
  Future<String?> getFcmToken() async {
    return await _firebaseMessaging.getToken();
  }

  // Initialize FCM and local notifications
  Future<void> initializeFCM() async {
    try {
      // Initialize local notifications
      const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const DarwinInitializationSettings iosSettings = DarwinInitializationSettings();
      const InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTap,
      );

      // Try to initialize FCM (may not be available on all platforms)
      try {
        // Request permission
        final settings = await _firebaseMessaging.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );

        print('FCM permission status: ${settings.authorizationStatus}');

        // Get FCM token
        final fcmToken = await _firebaseMessaging.getToken();
        print('FCM Token: $fcmToken');

        // Listen for token updates
        _firebaseMessaging.onTokenRefresh.listen((newToken) {
          print('FCM Token refreshed: $newToken');
          // Update token in user document when it changes
        });

        // Handle foreground messages
        FirebaseMessaging.onMessage.listen((RemoteMessage message) {
          print('Received foreground message: ${message.notification?.title}');
          _showLocalNotification(message);
        });

        // Handle background messages
        FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
      } catch (e) {
        print('FCM not available on this platform: $e');
        print('Using local notifications only');
      }

    } catch (e) {
      print('Error initializing notifications: $e');
    }
  }

  // Update FCM token for user
  Future<void> updateFcmToken(String userId, String fcmToken) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'fcmToken': fcmToken,
        'fcmTokenUpdatedAt': Timestamp.now(),
      });
    } catch (e) {
      print('Error updating FCM token: $e');
      rethrow;
    }
  }

  // Get notification statistics (admin)
  Future<Map<String, dynamic>> getNotificationStatistics() async {
    try {
      final snapshot = await _firestore.collection('notifications').get();

      int total = snapshot.docs.length;
      int read = 0;
      int unread = 0;

      Map<String, int> typeCounts = {};

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final isRead = data['isRead'] ?? false;
        final type = data['type'] ?? 'system';

        if (isRead) {
          read++;
        } else {
          unread++;
        }

        typeCounts[type] = (typeCounts[type] ?? 0) + 1;
      }

      return {
        'total': total,
        'read': read,
        'unread': unread,
        'byType': typeCounts,
      };
    } catch (e) {
      print('Error getting notification statistics: $e');
      return {
        'total': 0,
        'read': 0,
        'unread': 0,
        'byType': {},
      };
    }
  }

  // Create system notification
  Future<void> createSystemNotification({
    required String userId,
    required String title,
    required String body,
  }) async {
    final notification = FirebaseNotification.system(
      id: _firestore.collection('notifications').doc().id,
      userId: userId,
      title: title,
      body: body,
    );

    await createNotification(notification);
  }

  // Create donation-related notification
  Future<void> createDonationNotification({
    required String userId,
    required String title,
    required String body,
    required String donationId,
  }) async {
    final notification = FirebaseNotification(
      id: _firestore.collection('notifications').doc().id,
      userId: userId,
      title: title,
      body: body,
      type: NotificationType.donationUpdate,
      createdAt: DateTime.now(),
      data: {'donationId': donationId},
    );

    await createNotification(notification);
  }

  // Create request-related notification
  Future<void> createRequestNotification({
    required String userId,
    required String title,
    required String body,
    required String requestId,
  }) async {
    final notification = FirebaseNotification(
      id: _firestore.collection('notifications').doc().id,
      userId: userId,
      title: title,
      body: body,
      type: NotificationType.request,
      createdAt: DateTime.now(),
      data: {'requestId': requestId},
    );

    await createNotification(notification);
  }

  // Show local notification
  Future<void> _showLocalNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'foodrescue_channel',
      'FoodRescue Notifications',
      channelDescription: 'Notifications for FoodRescue app',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      message.hashCode,
      message.notification?.title ?? 'FoodRescue',
      message.notification?.body ?? 'You have a new notification',
      notificationDetails,
      payload: message.data.toString(),
    );
  }

  // Handle notification tap
  void _onNotificationTap(NotificationResponse response) {
    if (response.payload != null && onNotificationTap != null) {
      try {
        // Parse payload to extract navigation data
        final data = _parseNotificationPayload(response.payload!);
        final route = _getRouteFromNotificationData(data);
        onNotificationTap!(route, data);
      } catch (e) {
        print('Error handling notification tap: $e');
      }
    }
  }

  // Parse notification payload
  Map<String, dynamic> _parseNotificationPayload(String payload) {
    try {
      // Simple parsing - in production, use JSON parsing
      final Map<String, dynamic> data = {};
      final pairs = payload.split(',');
      for (final pair in pairs) {
        final keyValue = pair.split(':');
        if (keyValue.length == 2) {
          data[keyValue[0].trim()] = keyValue[1].trim();
        }
      }
      return data;
    } catch (e) {
      return {};
    }
  }

  // Get route from notification data
  String _getRouteFromNotificationData(Map<String, dynamic> data) {
    if (data.containsKey('donationId')) {
      return '/donation-details';
    } else if (data.containsKey('requestId')) {
      return '/request-details';
    } else {
      return '/notifications';
    }
  }

  // Show in-app notification popup
  Future<void> showInAppNotification({
    required String title,
    required String body,
    String? route,
    Map<String, dynamic>? data,
  }) async {
    // Show overlay notification
    showSimpleNotification(
      Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      subtitle: Text(body, style: const TextStyle(color: Colors.white)),
      background: Colors.blue.shade600,
      duration: const Duration(seconds: 4),
      leading: const Icon(Icons.notifications, color: Colors.white),
      trailing: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => OverlaySupportEntry.of(context)?.dismiss(),
        ),
      ),
    );

    // Also show local notification for persistence
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'in_app_channel',
      'In-App Notifications',
      channelDescription: 'In-app notification popups',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final payload = data != null ? data.toString() : null;

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch,
      title,
      body,
      notificationDetails,
      payload: payload,
    );
  }

  // Send SMS notification (mock implementation)
  Future<void> sendSMS({
    required String phoneNumber,
    required String message,
  }) async {
    try {
      // In a real implementation, this would call an SMS service like Twilio
      print('📱 SMS sent to $phoneNumber: $message');

      // Show in-app notification about SMS
      showSimpleNotification(
        const Text('SMS Sent', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        subtitle: Text('Notification sent to $phoneNumber', style: const TextStyle(color: Colors.white)),
        background: Colors.purple.shade600,
        duration: const Duration(seconds: 3),
        leading: const Icon(Icons.sms, color: Colors.white),
      );
    } catch (e) {
      print('Error sending SMS: $e');
    }
  }

  // Send email notification (mock implementation)
  Future<void> sendEmail({
    required String email,
    required String subject,
    required String body,
  }) async {
    try {
      // In a real implementation, this would call an email service like SendGrid
      print('📧 Email sent to $email:');
      print('Subject: $subject');
      print('Body: $body');

      // Show in-app notification about email
      showSimpleNotification(
        const Text('Email Sent', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        subtitle: Text('Notification sent to $email', style: const TextStyle(color: Colors.white)),
        background: Colors.orange.shade600,
        duration: const Duration(seconds: 3),
        leading: const Icon(Icons.email, color: Colors.white),
      );
    } catch (e) {
      print('Error sending email: $e');
    }
  }
}

// Background message handler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Handling background message: ${message.messageId}');
  // Handle background notification
}