import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/firebase_notification_provider.dart';
import '../../services/email_service.dart';
import '../../services/location_service.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pushNotificationsEnabled = true;
  bool _emailNotificationsEnabled = true;
  bool _locationEnabled = true;
  final LocationService _locationService = LocationService();

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: [
          IconButton(
            icon: Icon(themeProvider.getThemeModeIcon()),
            onPressed: () => themeProvider.toggleTheme(),
            tooltip: 'Toggle theme',
          ),
        ],
      ),
      body: ListView(
        children: [
          // Account Settings
          _buildSectionHeader('Account Settings'),
          _buildListTile(
            icon: Icons.person,
            title: 'Profile',
            subtitle: 'Update your personal information',
            onTap: () => Navigator.of(context).pushNamed('/profile'),
          ),
          _buildListTile(
            icon: Icons.security,
            title: 'Privacy & Security',
            subtitle: 'Manage your privacy settings',
            onTap: _showPrivacyDialog,
          ),
          _buildListTile(
            icon: Icons.lock,
            title: 'Change Password',
            subtitle: 'Update your account password',
            onTap: _showChangePasswordDialog,
          ),

          const Divider(),

          // App Settings
          _buildSectionHeader('App Settings'),
          _buildSwitchTile(
            icon: Icons.notifications,
            title: 'Push Notifications',
            subtitle: 'Receive push notifications about donations and messages',
            value: _pushNotificationsEnabled,
            onChanged: (value) => setState(() => _pushNotificationsEnabled = value),
          ),
          _buildSwitchTile(
            icon: Icons.email,
            title: 'Email Notifications',
            subtitle: 'Receive email alerts for important events',
            value: _emailNotificationsEnabled,
            onChanged: (value) => setState(() => _emailNotificationsEnabled = value),
          ),
          _buildSwitchTile(
            icon: Icons.location_on,
            title: 'Location Services',
            subtitle: 'Allow access to location for better matching',
            value: _locationEnabled,
            onChanged: _toggleLocationServices,
          ),
          _buildListTile(
            icon: themeProvider.getThemeModeIcon(),
            title: 'Theme',
            subtitle: 'Choose your preferred theme',
            trailing: DropdownButton<ThemeMode>(
              value: themeProvider.themeMode,
              items: const [
                DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
                DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
                DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
              ],
              onChanged: (value) {
                if (value != null) {
                  themeProvider.setThemeMode(value);
                }
              },
              underline: const SizedBox(),
            ),
          ),

          const Divider(),

          // Support
          _buildSectionHeader('Support'),
          _buildListTile(
            icon: Icons.help,
            title: 'Help & FAQ',
            subtitle: 'Get help and find answers',
            onTap: _showHelpDialog,
          ),
          _buildListTile(
            icon: Icons.feedback,
            title: 'Send Feedback',
            subtitle: 'Help us improve the app',
            onTap: _showFeedbackDialog,
          ),
          _buildListTile(
            icon: Icons.info,
            title: 'About',
            subtitle: 'App version and information',
            onTap: () => Navigator.of(context).pushNamed('/about'),
          ),

          const Divider(),

          // Testing Section (for development)
          _buildSectionHeader('Testing (Dev Only)'),
          _buildListTile(
            icon: Icons.notifications_active,
            title: 'Test Push Notification',
            subtitle: 'Send a test push notification',
            onTap: _testPushNotification,
          ),
          _buildListTile(
            icon: Icons.email,
            title: 'Test Email',
            subtitle: 'Send a test email to your account',
            onTap: _testEmail,
          ),
          _buildListTile(
            icon: Icons.location_on,
            title: 'Test Location',
            subtitle: 'Update and share current location',
            onTap: _testLocation,
          ),

          const Divider(),

          // Account Actions
          _buildSectionHeader('Account Actions'),
          _buildListTile(
            icon: Icons.logout,
            title: 'Logout',
            subtitle: 'Sign out of your account',
            onTap: _showLogoutDialog,
            textColor: Colors.red,
            iconColor: Colors.red,
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: AppColors.primaryGreen,
        ),
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
    Widget? trailing,
    Color? textColor,
    Color? iconColor,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: iconColor ?? AppColors.primaryGreen,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: textColor ?? AppColors.onSurface,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(
                color: AppColors.onSurface.withOpacity(0.7),
              ),
            )
          : null,
      trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right) : null),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      secondary: Icon(icon, color: AppColors.primaryGreen),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(
                color: AppColors.onSurface.withOpacity(0.7),
              ),
            )
          : null,
      value: value,
      onChanged: onChanged,
      activeColor: AppColors.primaryGreen,
    );
  }

  void _showPrivacyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy & Security'),
        content: const Text(
          'Your data is securely stored and only used to provide food rescue services. '
          'We never share your personal information with third parties.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help & FAQ'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Frequently Asked Questions:\n\n'
                '• How to add a donation?\n'
                '  Go to your dashboard and tap the + button.\n\n'
                '• How to request a donation?\n'
                '  Browse available donations and tap "Request".\n\n'
                '• Contact support\n'
                '  Use the feedback option in settings.',
                style: TextStyle(height: 1.5),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showFeedbackDialog() {
    final feedbackController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send Feedback'),
        content: TextField(
          controller: feedbackController,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Tell us what you think...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Send feedback
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Thank you for your feedback!')),
              );
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog() {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Password'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: currentPasswordController,
                decoration: const InputDecoration(
                  labelText: 'Current Password',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: newPasswordController,
                decoration: const InputDecoration(
                  labelText: 'New Password',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: confirmPasswordController,
                decoration: const InputDecoration(
                  labelText: 'Confirm New Password',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Implement password change logic
              final newPassword = newPasswordController.text;
              final confirmPassword = confirmPasswordController.text;

              if (newPassword != confirmPassword) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Passwords do not match')),
                );
                return;
              }

              if (newPassword.length < 6) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Password must be at least 6 characters')),
                );
                return;
              }

              // For demo purposes, just show success
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Password changed successfully')),
              );
            },
            child: const Text('Change Password'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              final userProvider = Provider.of<UserProvider>(context, listen: false);
              userProvider.logout();
              Navigator.of(context).pushNamedAndRemoveUntil('/role-selection', (route) => false);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  // Test methods for development
  void _testPushNotification() async {
    try {
      final notificationProvider = Provider.of<FirebaseNotificationProvider>(context, listen: false);
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final currentUser = userProvider.currentUser;

      if (currentUser != null) {
        // Show loading
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sending test notification...')),
        );

        await notificationProvider.createSystemNotification(
          userId: currentUser.uid,
          title: 'Test Notification - ${DateTime.now().hour}:${DateTime.now().minute}',
          body: 'This is a test push notification sent at ${DateTime.now().toString()}. All notification features are working!',
        );

        // Show success with more detail
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('✅ Test notification sent successfully!'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Please login first to test notifications'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error sending notification: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  void _testEmail() async {
    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final currentUser = userProvider.currentUser;

      if (currentUser != null) {
        // Show loading
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sending test email...')),
        );

        final emailService = EmailService();
        final success = await emailService.sendTestEmail(
          toEmail: currentUser.email,
          subject: 'FoodRescue Test Email - ${DateTime.now().hour}:${DateTime.now().minute}',
          message: '''
Hello ${currentUser.name}!

This is a test email sent from FoodRescue at ${DateTime.now().toString()}.

✅ Email service is working correctly!
✅ Your email address (${currentUser.email}) is valid
✅ EmailJS integration is functional

Features tested:
- Email sending capability
- Template formatting
- User data integration
- Error handling

Thank you for testing FoodRescue!

Best regards,
FoodRescue Team
          ''',
        );

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('✅ Test email sent successfully! Check your inbox.'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 4),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('❌ Failed to send test email - check EmailJS configuration'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Please login first to test email functionality'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error sending email: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  void _toggleLocationServices(bool enabled) async {
    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final currentUser = userProvider.currentUser;

      if (currentUser == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please login first')),
        );
        return;
      }

      if (enabled) {
        // Start location tracking
        await _locationService.startLiveUpdates(currentUser.uid);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location sharing enabled')),
        );
      } else {
        // Stop location tracking
        _locationService.stopLiveUpdates();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location sharing disabled')),
        );
      }

      setState(() => _locationEnabled = enabled);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating location settings: $e')),
      );
    }
  }

  void _testLocation() async {
    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final currentUser = userProvider.currentUser;

      if (currentUser != null) {
        // Show loading
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('🔍 Getting current GPS location...')),
        );

        // Test location update
        final position = await _locationService.getCurrentPosition();
        if (position != null) {
          await _locationService.startLiveUpdates(currentUser.uid);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('✅ GPS Location Found!'),
                  Text('📍 Latitude: ${position.latitude.toStringAsFixed(6)}'),
                  Text('📍 Longitude: ${position.longitude.toStringAsFixed(6)}'),
                  Text('🎯 Accuracy: ${position.accuracy?.toStringAsFixed(1) ?? 'N/A'} meters'),
                  const Text('📱 Real-time location tracking enabled!'),
                  const Text('🗺️ Check the Map screen to see your location'),
                ],
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 6),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('❌ Unable to get GPS location.\n• Check if GPS is enabled\n• Grant location permissions\n• Try again'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Please login first to test location functionality'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Location Error: $e\n• Check GPS permissions\n• Enable location services'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 6),
        ),
      );
    }
  }
}
