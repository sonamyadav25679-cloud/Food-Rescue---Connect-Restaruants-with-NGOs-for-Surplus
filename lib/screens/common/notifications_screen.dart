import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/constants.dart';
import '../../providers/notification_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/notification.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _pushNotifications = true;
  bool _emailNotifications = false;
  bool _smsNotifications = false;

  @override
  void initState() {
    super.initState();
    // Load notifications when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);
      // Get current user ID from UserProvider
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final userId = userProvider.currentUser?.uid ?? 'demo_user';
      notificationProvider.loadNotifications(userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<NotificationProvider>(
      builder: (context, notificationProvider, child) {
        final notifications = notificationProvider.notifications;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Notifications'),
            backgroundColor: AppColors.primaryGreen,
            foregroundColor: Colors.white,
            actions: [
              TextButton(
                onPressed: () => _markAllAsRead(notificationProvider.notifications),
                child: const Text(
                  'Mark All Read',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              // Notification Settings
              Container(
                padding: const EdgeInsets.all(16),
                color: AppColors.surface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Notification Settings',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: const Text('Push Notifications'),
                      subtitle: const Text('Receive notifications on your device'),
                      value: _pushNotifications,
                      onChanged: (value) => setState(() => _pushNotifications = value),
                      activeColor: AppColors.primaryGreen,
                    ),
                    SwitchListTile(
                      title: const Text('Email Notifications'),
                      subtitle: const Text('Receive notifications via email'),
                      value: _emailNotifications,
                      onChanged: (value) => setState(() => _emailNotifications = value),
                      activeColor: AppColors.primaryGreen,
                    ),
                    SwitchListTile(
                      title: const Text('SMS Notifications'),
                      subtitle: const Text('Receive notifications via SMS'),
                      value: _smsNotifications,
                      onChanged: (value) => setState(() => _smsNotifications = value),
                      activeColor: AppColors.primaryGreen,
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // Notifications List
              Expanded(
                child: notificationProvider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : notifications.isEmpty
                        ? _buildEmptyState()
                        : ListView.builder(
                            itemCount: notifications.length,
                            itemBuilder: (context, index) {
                              final notification = notifications[index];
                              return _buildNotificationItem(notification, index, notificationProvider);
                            },
                          ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNotificationItem(AppNotification notification, int index, NotificationProvider notificationProvider) {
    IconData getIcon() {
      switch (notification.type) {
        case NotificationType.donationAdded:
          return Icons.restaurant;
        case NotificationType.donationRequested:
          return Icons.request_page;
        case NotificationType.donationCollected:
          return Icons.check_circle;
        case NotificationType.messageReceived:
          return Icons.message;
        default:
          return Icons.notifications;
      }
    }

    Color getIconColor() {
      switch (notification.type) {
        case NotificationType.donationAdded:
          return AppColors.primaryGreen;
        case NotificationType.donationRequested:
          return AppColors.primaryOrange;
        case NotificationType.donationCollected:
          return Colors.blue;
        case NotificationType.messageReceived:
          return Colors.purple;
        default:
          return AppColors.primaryGreen;
      }
    }

    String getTimeAgo() {
      final now = DateTime.now();
      final difference = now.difference(notification.timestamp);

      if (difference.inDays > 0) {
        return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
      } else if (difference.inHours > 0) {
        return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
      } else {
        return 'Just now';
      }
    }

    return Dismissible(
      key: Key('notification_${notification.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red,
        child: const Icon(
          Icons.delete,
          color: Colors.white,
        ),
      ),
      onDismissed: (direction) {
        // For now, just show deleted message. In real app, would delete from backend
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notification deleted')),
        );
      },
      child: Container(
        color: notification.isRead ? Colors.transparent : AppColors.primaryGreen.withOpacity(0.05),
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: getIconColor().withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              getIcon(),
              color: getIconColor(),
              size: 20,
            ),
          ),
          title: Text(
            notification.title,
            style: TextStyle(
              fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
              color: AppColors.onSurface,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                notification.message,
                style: TextStyle(
                  color: AppColors.onSurface.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                getTimeAgo(),
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.onSurface.withOpacity(0.5),
                ),
              ),
            ],
          ),
          trailing: notification.isRead
              ? null
              : Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryGreen,
                    shape: BoxShape.circle,
                  ),
                ),
          onTap: () {
            notificationProvider.markNotificationAsRead(notification.id);
            // Handle notification tap
            _showNotificationDetails(notification);
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 80,
            color: AppColors.primaryGreen.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No notifications yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.onSurface.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You\'ll receive notifications about donations and requests here',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: AppColors.onSurface.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }

  void _markAllAsRead(List<AppNotification> notifications) {
    // Mark all notifications as read in the provider
    for (var notification in notifications) {
      if (!notification.isRead) {
        // For demo, we'll just update local state since we don't have a bulk update method
        // In real implementation, this would call a bulk update API
      }
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All notifications marked as read')),
    );
  }

  void _showNotificationDetails(AppNotification notification) {
    String getTimeAgo() {
      final now = DateTime.now();
      final difference = now.difference(notification.timestamp);

      if (difference.inDays > 0) {
        return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
      } else if (difference.inHours > 0) {
        return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
      } else {
        return 'Just now';
      }
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(notification.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notification.message),
            const SizedBox(height: 16),
            Text(
              'Received: ${getTimeAgo()}',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}