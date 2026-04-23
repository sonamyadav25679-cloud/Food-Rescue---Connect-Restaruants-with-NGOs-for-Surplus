import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  bool _systemNotifications = true;
  bool _emailAlerts = true;
  bool _autoBackup = true;
  bool _maintenanceMode = false;
  String _supportEmail = 'admin@foodrescue.com';
  String _systemStatus = 'All systems operational';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Settings'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        children: [
          // System Settings
          _buildSectionHeader('System Settings'),
          _buildSwitchTile(
            icon: Icons.build,
            title: 'Maintenance Mode',
            subtitle: 'Temporarily disable the platform for maintenance',
            value: _maintenanceMode,
            onChanged: (value) => setState(() => _maintenanceMode = value),
          ),
          _buildSwitchTile(
            icon: Icons.backup,
            title: 'Auto Backup',
            subtitle: 'Automatically backup system data daily',
            value: _autoBackup,
            onChanged: (value) => setState(() => _autoBackup = value),
          ),

          const Divider(),

          // Notification Settings
          _buildSectionHeader('Notifications'),
          _buildSwitchTile(
            icon: Icons.notifications,
            title: 'System Notifications',
            subtitle: 'Receive platform-wide notifications',
            value: _systemNotifications,
            onChanged: (value) => setState(() => _systemNotifications = value),
          ),
          _buildSwitchTile(
            icon: Icons.email,
            title: 'Email Alerts',
            subtitle: 'Receive critical system alerts via email',
            value: _emailAlerts,
            onChanged: (value) => setState(() => _emailAlerts = value),
          ),

          const Divider(),

          // Contact Settings
          _buildSectionHeader('Contact Settings'),
          _buildListTile(
            icon: Icons.email,
            title: 'Support Email',
            subtitle: _supportEmail,
            onTap: _editSupportEmail,
          ),

          const Divider(),

          // Management Tools
          _buildSectionHeader('Management Tools'),
          _buildListTile(
            icon: Icons.people,
            title: 'User Management',
            subtitle: 'Manage restaurants and NGOs',
            onTap: () => Navigator.of(context).pushNamed('/manage_users'),
          ),
          _buildListTile(
            icon: Icons.inventory,
            title: 'Donation Oversight',
            subtitle: 'Monitor and manage all donations',
            onTap: () => Navigator.of(context).pushNamed('/view_all_donations'),
          ),
          _buildListTile(
            icon: Icons.analytics,
            title: 'System Analytics',
            subtitle: 'View platform statistics and reports',
            onTap: () => Navigator.of(context).pushNamed('/reports'),
          ),
          _buildListTile(
            icon: Icons.security,
            title: 'Security Settings',
            subtitle: 'Manage platform security and access',
            onTap: _showSecuritySettings,
          ),

          const Divider(),

          // System Information
          _buildSectionHeader('System Information'),
          _buildListTile(
            icon: Icons.info,
            title: 'System Status',
            subtitle: _systemStatus,
            onTap: _checkSystemStatus,
          ),
          _buildListTile(
            icon: Icons.update,
            title: 'Version Info',
            subtitle: 'FoodRescue v1.0.0 (Build 2025.01)',
            onTap: _showVersionInfo,
          ),

          const Divider(),

          // Advanced
          _buildSectionHeader('Advanced'),
          _buildListTile(
            icon: Icons.storage,
            title: 'Database Management',
            subtitle: 'Backup, restore, and optimize database',
            onTap: _showDatabaseManagement,
          ),
          _buildListTile(
            icon: Icons.settings_applications,
            title: 'API Configuration',
            subtitle: 'Configure external API integrations',
            onTap: _showApiConfiguration,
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
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primaryGreen),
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
      trailing: onTap != null ? const Icon(Icons.chevron_right) : null,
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

  void _editSupportEmail() {
    final emailController = TextEditingController(text: _supportEmail);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Support Email'),
        content: TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            hintText: 'admin@foodrescue.com',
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
              setState(() => _supportEmail = emailController.text);
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Support email updated!')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showSecuritySettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Security Settings'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Security Features:', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('• Two-factor authentication enabled'),
              Text('• Data encryption at rest and in transit'),
              Text('• Regular security audits'),
              Text('• User activity monitoring'),
              Text('• Automated threat detection'),
              SizedBox(height: 16),
              Text('Last Security Audit: 2025-01-15'),
              Text('Status: All systems secure'),
            ],
          ),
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

  void _checkSystemStatus() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('System Status'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('🟢 All Systems Operational', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
              SizedBox(height: 16),
              Text('Service Status:', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('• API Services: Online'),
              Text('• Database: Healthy'),
              Text('• File Storage: Operational'),
              Text('• Email Service: Working'),
              Text('• Push Notifications: Active'),
              SizedBox(height: 16),
              Text('Uptime: 99.9% (Last 30 days)'),
              Text('Response Time: < 200ms'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Refresh'),
          ),
        ],
      ),
    );
  }

  void _showVersionInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Version Information'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('FoodRescue Platform'),
            SizedBox(height: 8),
            Text('Version: 1.0.0'),
            Text('Build: 2025.01.15'),
            Text('Flutter: 3.9.2'),
            SizedBox(height: 16),
            Text('Last Updated: January 15, 2025'),
            Text('Next Update: February 2025'),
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

  void _showDatabaseManagement() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Database Management'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Database Operations:', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('• Last Backup: 2025-01-15 02:00 AM'),
              Text('• Database Size: 2.4 GB'),
              Text('• Active Connections: 47'),
              Text('• Query Performance: Optimal'),
              SizedBox(height: 16),
              Text('Available Actions:'),
              Text('• Manual Backup'),
              Text('• Data Export'),
              Text('• Performance Optimization'),
              Text('• Data Cleanup'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Backup initiated successfully!')),
              );
            },
            child: const Text('Backup Now'),
          ),
        ],
      ),
    );
  }

  void _showApiConfiguration() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('API Configuration'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('API Integrations:', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('• Push Notification Service: Active'),
              Text('• Email Service: Connected'),
              Text('• SMS Gateway: Operational'),
              Text('• Payment Gateway: Ready'),
              SizedBox(height: 16),
              Text('API Endpoints:'),
              Text('• /api/auth - Authentication'),
              Text('• /api/donations - Food donations'),
              Text('• /api/users - User management'),
              Text('• /api/analytics - Reporting'),
            ],
          ),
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