import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/user_provider.dart';
import '../../utils/constants.dart';

class NgoSettingsScreen extends StatefulWidget {
  const NgoSettingsScreen({super.key});

  @override
  State<NgoSettingsScreen> createState() => _NgoSettingsScreenState();
}

class _NgoSettingsScreenState extends State<NgoSettingsScreen> {
  bool _donationAlerts = true;
  bool _requestUpdates = true;
  bool _locationServices = true;
  bool _autoMatch = false;
  String _preferredDistance = '5 km';

  final List<String> _distanceOptions = ['1 km', '5 km', '10 km', '25 km', '50 km'];

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('NGO Settings'),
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
          // NGO-Specific Settings
          _buildSectionHeader('NGO Settings'),
          _buildListTile(
            icon: Icons.location_on,
            title: 'Preferred Distance',
            subtitle: _preferredDistance,
            onTap: _selectPreferredDistance,
          ),
          _buildSwitchTile(
            icon: Icons.auto_fix_high,
            title: 'Auto Match Donations',
            subtitle: 'Automatically match with nearby donations',
            value: _autoMatch,
            onChanged: (value) => setState(() => _autoMatch = value),
          ),

          const Divider(),

          // Notification Settings
          _buildSectionHeader('Notifications'),
          _buildSwitchTile(
            icon: Icons.notifications,
            title: 'Donation Alerts',
            subtitle: 'Get notified about new donations in your area',
            value: _donationAlerts,
            onChanged: (value) => setState(() => _donationAlerts = value),
          ),
          _buildSwitchTile(
            icon: Icons.update,
            title: 'Request Updates',
            subtitle: 'Get updates on your donation requests',
            value: _requestUpdates,
            onChanged: (value) => setState(() => _requestUpdates = value),
          ),

          const Divider(),

          // Location Settings
          _buildSectionHeader('Location & Privacy'),
          _buildSwitchTile(
            icon: Icons.location_on,
            title: 'Location Services',
            subtitle: 'Allow access to location for better donation matching',
            value: _locationServices,
            onChanged: (value) => setState(() => _locationServices = value),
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
            title: 'NGO Help',
            subtitle: 'Get help with donations and requests',
            onTap: _showNgoHelp,
          ),
          _buildListTile(
            icon: Icons.feedback,
            title: 'Send Feedback',
            subtitle: 'Help us improve the NGO experience',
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

  void _selectPreferredDistance() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Preferred Distance'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _distanceOptions.map((distance) {
            return RadioListTile<String>(
              title: Text(distance),
              value: distance,
              groupValue: _preferredDistance,
              onChanged: (value) {
                if (value != null) {
                  setState(() => _preferredDistance = value);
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

  void _showNgoHelp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('NGO Help'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'NGO FAQ:\n\n'
                '• How to browse donations?\n'
                '  Use the "Browse Donations" option in the menu.\n\n'
                '• How to request donations?\n'
                '  Tap on any available donation and select "Request".\n\n'
                '• How to track requests?\n'
                '  Check "My Requests" to see your donation status.\n\n'
                '• Best practices:\n'
                '  - Respond quickly to confirmations\n'
                '  - Coordinate pickup times carefully\n'
                '  - Keep communication clear\n\n'
                '• Safety tips:\n'
                '  - Meet in public places\n'
                '  - Bring identification\n'
                '  - Inform colleagues about pickup',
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
            hintText: 'Tell us how we can improve the NGO experience...',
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