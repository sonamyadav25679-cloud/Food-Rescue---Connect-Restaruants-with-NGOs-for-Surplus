import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/user_provider.dart';
import '../../utils/constants.dart';

class RestaurantSettingsScreen extends StatefulWidget {
  const RestaurantSettingsScreen({super.key});

  @override
  State<RestaurantSettingsScreen> createState() => _RestaurantSettingsScreenState();
}

class _RestaurantSettingsScreenState extends State<RestaurantSettingsScreen> {
  bool _donationNotifications = true;
  bool _requestNotifications = true;
  bool _autoShareLocation = false;
  bool _businessHoursOnly = true;
  String _defaultFoodType = 'Meals';

  final List<String> _foodTypes = ['Meals', 'Groceries', 'Fruits', 'Vegetables', 'Bakery', 'Other'];

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Restaurant Settings'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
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
          // Restaurant-Specific Settings
          _buildSectionHeader('Restaurant Settings'),
          _buildListTile(
            icon: Icons.restaurant,
            title: 'Default Food Type',
            subtitle: _defaultFoodType,
            onTap: _selectDefaultFoodType,
          ),
          _buildSwitchTile(
            icon: Icons.schedule,
            title: 'Business Hours Only',
            subtitle: 'Only show donations during business hours',
            value: _businessHoursOnly,
            onChanged: (value) => setState(() => _businessHoursOnly = value),
          ),

          const Divider(),

          // Notification Settings
          _buildSectionHeader('Notifications'),
          _buildSwitchTile(
            icon: Icons.notifications,
            title: 'Donation Notifications',
            subtitle: 'Get notified about your donations',
            value: _donationNotifications,
            onChanged: (value) => setState(() => _donationNotifications = value),
          ),
          _buildSwitchTile(
            icon: Icons.request_page,
            title: 'Request Notifications',
            subtitle: 'Get notified when NGOs request your donations',
            value: _requestNotifications,
            onChanged: (value) => setState(() => _requestNotifications = value),
          ),

          const Divider(),

          // Location Settings
          _buildSectionHeader('Location & Privacy'),
          _buildSwitchTile(
            icon: Icons.location_on,
            title: 'Auto-share Location',
            subtitle: 'Automatically share location for better matching',
            value: _autoShareLocation,
            onChanged: (value) => setState(() => _autoShareLocation = value),
          ),

          const Divider(),

          // App Settings
          _buildSectionHeader('App Settings'),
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
            title: 'Restaurant Help',
            subtitle: 'Get help with donations and requests',
            onTap: _showRestaurantHelp,
          ),
          _buildListTile(
            icon: Icons.feedback,
            title: 'Send Feedback',
            subtitle: 'Help us improve the restaurant experience',
            onTap: _showFeedbackDialog,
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

  void _selectDefaultFoodType() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Default Food Type'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _foodTypes.map((type) {
            return RadioListTile<String>(
              title: Text(type),
              value: type,
              groupValue: _defaultFoodType,
              onChanged: (value) {
                if (value != null) {
                  setState(() => _defaultFoodType = value);
                  Navigator.of(context).pop();
                }
              },
              activeColor: AppColors.primaryGreen,
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showRestaurantHelp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restaurant Help'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Restaurant FAQ:\n\n'
                '• How to add donations?\n'
                '  Tap the + button on your home screen.\n\n'
                '• How to manage requests?\n'
                '  Check your notifications and messages.\n\n'
                '• Best practices for donations:\n'
                '  - Provide accurate descriptions\n'
                '  - Set realistic pickup times\n'
                '  - Include portion sizes\n\n'
                '• Safety tips:\n'
                '  - Verify NGO credentials\n'
                '  - Meet in public places\n'
                '  - Keep records of donations',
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
            hintText: 'Tell us how we can improve the restaurant experience...',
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
              Navigator.of(context).pushNamedAndRemoveUntil('/role_selection', (route) => false);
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
}