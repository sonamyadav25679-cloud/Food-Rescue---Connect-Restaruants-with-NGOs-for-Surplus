import 'package:flutter/material.dart';
import '../models/firebase_notification.dart';
import '../models/user.dart';
import '../models/donation.dart';
import '../services/firebase_notification_service.dart';
import '../services/email_service.dart';
import '../main.dart';

class FirebaseNotificationProvider with ChangeNotifier {
  final FirebaseNotificationService _notificationService = FirebaseNotificationService();
  final EmailService _emailService = EmailService();

  List<FirebaseNotification> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;

  List<FirebaseNotification> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;

  FirebaseNotificationProvider() {
    _initializeNotifications();
  }

  void _initializeNotifications() {
    // Set up navigation callback
    _notificationService.onNotificationTap = _handleNotificationTap;
  }

  // Initialize FCM for a user
  Future<void> initializeForUser(String userId) async {
    await _notificationService.initializeFCM();
    await _loadNotifications(userId);
    await _setupUnreadCountListener(userId);
  }

  // Load notifications for user
  Future<void> _loadNotifications(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await for (final notifications in _notificationService.getNotificationsForUser(userId)) {
        _notifications = notifications;
        _isLoading = false;
        notifyListeners();
        break; // Only take first snapshot
      }
    } catch (e) {
      print('Error loading notifications: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  // Set up unread count listener
  Future<void> _setupUnreadCountListener(String userId) async {
    try {
      _notificationService.getUnreadCount(userId).listen((count) {
        _unreadCount = count;
        notifyListeners();
      });
    } catch (e) {
      print('Error setting up unread count listener: $e');
    }
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    await _notificationService.markAsRead(notificationId);
    // Update local state
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      _unreadCount = _unreadCount > 0 ? _unreadCount - 1 : 0;
      notifyListeners();
    }
  }

  // Mark all as read
  Future<void> markAllAsRead(String userId) async {
    await _notificationService.markAllAsRead(userId);
    // Update local state
    for (var i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    _unreadCount = 0;
    notifyListeners();
  }

  // Show in-app notification
  Future<void> showInAppNotification({
    required String title,
    required String body,
    String? route,
    Map<String, dynamic>? data,
  }) async {
    await _notificationService.showInAppNotification(
      title: title,
      body: body,
      route: route,
      data: data,
    );
  }

  // Handle notification tap navigation
  void _handleNotificationTap(String route, Map<String, dynamic> data) {
    // This will be called from the service when a notification is tapped
    // The navigation logic will be handled in the main app
    print('Notification tapped: $route with data: $data');

    // Navigate to the appropriate screen based on the route
    final context = navigatorKey.currentContext;

    if (context != null) {
      switch (route) {
        case '/donation-details':
          // Navigate to donation details
          if (data.containsKey('donationId')) {
            // For now, navigate to browse donations or my requests
            Navigator.of(context).pushNamed('/browse-donations');
          }
          break;
        case '/request-details':
          // Navigate to request details
          Navigator.of(context).pushNamed('/my-requests');
          break;
        case '/my-donations':
          // Navigate to my donations
          Navigator.of(context).pushNamed('/restaurant_home');
          break;
        case '/notifications':
        default:
          // Navigate to notifications screen
          Navigator.of(context).pushNamed('/notifications');
          break;
      }
    }
  }

  // Create notification for donation request
  Future<void> createDonationRequestNotification({
    required String restaurantId,
    required String ngoId,
    required String donationTitle,
    required String ngoName,
    String? restaurantPhone,
    String? restaurantEmail,
  }) async {
    await _notificationService.createDonationNotification(
      userId: restaurantId,
      title: 'New Donation Request',
      body: '$ngoName requested your donation: $donationTitle',
      donationId: 'donation_id', // This should be passed
    );

    // Also show in-app notification
    await showInAppNotification(
      title: 'New Donation Request',
      body: '$ngoName wants your $donationTitle',
      route: '/my-donations',
      data: {'restaurantId': restaurantId},
    );

    // Send SMS if phone number available
    if (restaurantPhone != null && restaurantPhone.isNotEmpty) {
      await _notificationService.sendSMS(
        phoneNumber: restaurantPhone,
        message: 'FoodRescue: $ngoName has requested your donation "$donationTitle". Please check your app for details.',
      );
    }

    // Send email if email available
    if (restaurantEmail != null && restaurantEmail.isNotEmpty) {
      try {
        // Create mock user and donation objects for email service
        final mockRestaurant = User(
          uid: restaurantId,
          name: 'Restaurant Owner', // This should come from actual user data
          email: restaurantEmail,
          role: UserRole.restaurant,
        );
        final mockNgo = User(
          uid: ngoId,
          name: ngoName,
          email: 'ngo@example.com', // This should come from actual user data
          role: UserRole.ngo,
        );
        final mockDonation = Donation(
          id: 'donation_id',
          title: donationTitle,
          description: 'Donation requested by NGO',
          quantity: 1,
          foodType: 'Food',
          status: DonationStatus.pending,
          imageUrl: '',
          pickupTime: 'TBD',
          address: 'TBD',
          donorId: restaurantId,
          donorName: 'Restaurant',
        );

        await _emailService.sendDonationRequestEmail(
          restaurant: mockRestaurant,
          ngo: mockNgo,
          donation: mockDonation,
        );

        // Show email sent notification
        showInAppNotification(
          title: 'Email Sent',
          body: 'Notification email sent to restaurant',
        );
      } catch (e) {
        print('Error sending email notification: $e');
      }
    }
  }

  // Create notification for donation status update
  Future<void> createDonationStatusNotification({
    required String userId,
    required String donationTitle,
    required String status,
  }) async {
    await _notificationService.createDonationNotification(
      userId: userId,
      title: 'Donation Status Updated',
      body: 'Your donation "$donationTitle" status changed to: $status',
      donationId: 'donation_id',
    );

    await showInAppNotification(
      title: 'Donation Status Updated',
      body: '"$donationTitle" is now $status',
      route: '/my-requests',
      data: {'userId': userId},
    );
  }

  // Create system notification
  Future<void> createSystemNotification({
    required String userId,
    required String title,
    required String body,
  }) async {
    await _notificationService.createSystemNotification(
      userId: userId,
      title: title,
      body: body,
    );

    await showInAppNotification(
      title: title,
      body: body,
      route: '/notifications',
    );
  }

  // Update FCM token
  Future<void> updateFcmToken(String userId, String token) async {
    await _notificationService.updateFcmToken(userId, token);
  }

  // Get notification statistics
  Future<Map<String, dynamic>> getNotificationStatistics() async {
    return await _notificationService.getNotificationStatistics();
  }
}