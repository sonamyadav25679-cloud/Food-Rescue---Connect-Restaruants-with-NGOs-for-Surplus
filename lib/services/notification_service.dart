import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification tap
        print('Notification tapped: ${response.payload}');
      },
    );

    // Create notification channel for Android
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'foodrescue_channel',
      'FoodRescue Notifications',
      description: 'Notifications for food donations and requests',
      importance: Importance.high,
      playSound: true,
    );

    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  Future<void> showDonationRequestNotification({
    required String restaurantName,
    required String foodType,
    required int quantity,
  }) async {
    const NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        'foodrescue_channel',
        'FoodRescue Notifications',
        channelDescription: 'Notifications for food donations and requests',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      'New Donation Request!',
      '$restaurantName wants to donate $quantity $foodType',
      details,
      payload: 'donation_request',
    );
  }

  Future<void> showDonationStatusUpdateNotification({
    required String title,
    required String body,
  }) async {
    const NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        'foodrescue_channel',
        'FoodRescue Notifications',
        channelDescription: 'Notifications for food donations and requests',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: 'status_update',
    );
  }

  Future<void> showEmergencyAlertNotification({
    required String title,
    required String body,
  }) async {
    try {
      const NotificationDetails details = NotificationDetails(
        android: AndroidNotificationDetails(
          'emergency_channel',
          'Emergency Alerts',
          channelDescription: 'Urgent notifications for food needs',
          importance: Importance.max,
          priority: Priority.max,
          playSound: true,
          enableVibration: true,
          fullScreenIntent: true,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          interruptionLevel: InterruptionLevel.critical,
        ),
      );

      await _flutterLocalNotificationsPlugin.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        details,
        payload: 'emergency_alert',
      );
    } catch (e) {
      print('Error showing emergency notification: $e');
      // Fallback to regular notification
      try {
        const NotificationDetails fallbackDetails = NotificationDetails(
          android: AndroidNotificationDetails(
            'foodrescue_channel',
            'FoodRescue Notifications',
            channelDescription: 'Notifications for food donations and requests',
            importance: Importance.high,
            priority: Priority.high,
            playSound: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        );

        await _flutterLocalNotificationsPlugin.show(
          DateTime.now().millisecondsSinceEpoch ~/ 1000,
          title,
          body,
          fallbackDetails,
          payload: 'emergency_alert',
        );
      } catch (fallbackError) {
        print('Error showing fallback emergency notification: $fallbackError');
        // If notifications fail completely, at least print to console
        print('EMERGENCY ALERT: $title - $body');
      }
    }
  }

  Future<void> schedulePickupReminder({
    required String donationTitle,
    required DateTime pickupTime,
  }) async {
    await _flutterLocalNotificationsPlugin.zonedSchedule(
      pickupTime.millisecondsSinceEpoch ~/ 1000,
      'Pickup Reminder',
      'Don\'t forget to pick up: $donationTitle',
      tz.TZDateTime.from(pickupTime.subtract(const Duration(hours: 1)), tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'foodrescue_channel',
          'FoodRescue Notifications',
          channelDescription: 'Notifications for food donations and requests',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }
}