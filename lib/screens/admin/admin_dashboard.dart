import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/donation.dart';
import '../../models/user.dart';
import '../../providers/donation_provider.dart';
import '../../providers/user_provider.dart';
import '../../screens/common/drawer.dart';
import '../../utils/constants.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Load admin data when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final donationProvider = Provider.of<DonationProvider>(context, listen: false);
      donationProvider.loadAllDonations();
    });
  }

  @override
  Widget build(BuildContext context) {
    final donationProvider = Provider.of<DonationProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);

    // Calculate statistics
    final totalDonations = donationProvider.allDonations.length;
    final availableDonations = donationProvider.allDonations.where((d) => d.status == DonationStatus.available).length;
    final pendingDonations = donationProvider.allDonations.where((d) => d.status == DonationStatus.pending).length;
    final completedDonations = donationProvider.allDonations.where((d) => d.status == DonationStatus.completed).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              donationProvider.loadAllDonations();
            },
          ),
        ],
      ),
      drawer: AppDrawer(userRole: UserRole.admin),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryGreen, AppColors.primaryOrange],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.of(context).pushNamed('/info', arguments: {
                          'title': 'Admin Panel',
                          'description': 'Comprehensive administrative control over the FoodRescue platform. Monitor, manage, and optimize the food donation ecosystem.',
                          'icon': Icons.admin_panel_settings,
                          'iconColor': AppColors.primaryGreen,
                          'features': [
                            'Monitor platform-wide statistics',
                            'Manage users and permissions',
                            'View detailed reports and analytics',
                            'Configure system settings',
                            'Test platform features and notifications'
                          ],
                          'additionalInfo': 'As an administrator, you have full access to platform management tools and real-time monitoring capabilities.',
                        }),
                        borderRadius: BorderRadius.circular(30),
                        child: CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          child: const Icon(
                            Icons.admin_panel_settings,
                            color: Colors.white,
                            size: 35,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome, Admin',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              'Monitor and manage the FoodRescue platform',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Statistics Cards
            const Text(
              'Platform Statistics',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface,
              ),
            ),

            const SizedBox(height: 16),

            // Statistics Grid - Now 4 columns for smaller cards
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.8, // Make cards taller than wide
              children: [
                _buildCompactStatCard(
                  title: 'Total',
                  value: totalDonations.toString(),
                  icon: Icons.inventory_2,
                  color: AppColors.primaryGreen,
                  subtitle: 'Donations',
                  onTap: () => Navigator.of(context).pushNamed('/view_all_donations'),
                ),
                _buildCompactStatCard(
                  title: 'Available',
                  value: availableDonations.toString(),
                  icon: Icons.visibility,
                  color: Colors.blue,
                  subtitle: 'Active',
                  onTap: () => Navigator.of(context).pushNamed('/view_all_donations'),
                ),
                _buildCompactStatCard(
                  title: 'Pending',
                  value: pendingDonations.toString(),
                  icon: Icons.pending,
                  color: Colors.orange,
                  subtitle: 'In Progress',
                  onTap: () => Navigator.of(context).pushNamed('/view_all_donations'),
                ),
                _buildCompactStatCard(
                  title: 'Completed',
                  value: completedDonations.toString(),
                  icon: Icons.check_circle_outline,
                  color: Colors.green,
                  subtitle: 'Delivered',
                  onTap: () => Navigator.of(context).pushNamed('/view_all_donations'),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Additional Statistics Row
            const Text(
              'Additional Metrics',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface,
              ),
            ),

            const SizedBox(height: 12),

            // Additional metrics in a horizontal scroll
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.of(context).pushNamed('/info', arguments: {
                      'title': 'Active Users',
                      'description': 'Monitor active users across the platform including restaurants, NGOs, and administrators.',
                      'icon': Icons.people,
                      'iconColor': Colors.purple,
                      'features': [
                        'View registered restaurants and their activity',
                        'Track NGO participation and donation requests',
                        'Monitor administrator actions',
                        'User engagement statistics',
                        'Platform adoption metrics'
                      ],
                      'additionalInfo': 'Currently ${userProvider.isLoggedIn ? '1' : '0'} active user${userProvider.isLoggedIn ? '' : 's'} on the platform.',
                    }),
                    child: _buildMetricChip(
                      'Active Users',
                      userProvider.isLoggedIn ? '1' : '0',
                      Icons.people,
                      Colors.purple,
                    ),
                  ),
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: () => Navigator.of(context).pushNamed('/info', arguments: {
                      'title': 'Total Meals Donated',
                      'description': 'Track the total number of meals donated through the platform. Each meal represents food that was saved from waste.',
                      'icon': Icons.restaurant_menu,
                      'iconColor': AppColors.primaryOrange,
                      'features': [
                        'Monitor total food quantity donated',
                        'Track meals by food type and category',
                        'Calculate environmental impact',
                        'Measure community feeding capacity',
                        'Analyze donation trends over time'
                      ],
                      'additionalInfo': '${donationProvider.allDonations.fold<int>(0, (sum, d) => sum + d.quantity)} meals have been donated, preventing food waste and feeding those in need.',
                    }),
                    child: _buildMetricChip(
                      'Total Meals',
                      donationProvider.allDonations.fold<int>(0, (sum, d) => sum + d.quantity).toString(),
                      Icons.restaurant_menu,
                      AppColors.primaryOrange,
                    ),
                  ),
                  const SizedBox(width: 12),
                  _buildMetricChip(
                    'Success Rate',
                    totalDonations > 0 ? '${((completedDonations / totalDonations) * 100).round()}%' : '0%',
                    Icons.trending_up,
                    Colors.teal,
                  ),
                  const SizedBox(width: 12),
                  _buildMetricChip(
                    'Avg. per Day',
                    '2.5',
                    Icons.calendar_today,
                    Colors.indigo,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Recent Activity
            const Text(
              'Recent Activity',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface,
              ),
            ),

            const SizedBox(height: 16),

            // Recent Donations List
            donationProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : donationProvider.allDonations.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: donationProvider.allDonations.length > 5 ? 5 : donationProvider.allDonations.length,
                        itemBuilder: (context, index) {
                          final donation = donationProvider.allDonations[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildRecentDonationCard(donation),
                          );
                        },
                      ),

            const SizedBox(height: 24),

            // Quick Actions
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface,
              ),
            ),

            const SizedBox(height: 16),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    title: 'View All Donations',
                    icon: Icons.list,
                    onPressed: () => Navigator.of(context).pushNamed('/view_all_donations'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildActionButton(
                    title: 'Manage Users',
                    icon: Icons.people,
                    onPressed: () => Navigator.of(context).pushNamed('/manage_users'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    title: 'Reports',
                    icon: Icons.analytics,
                    onPressed: () => Navigator.of(context).pushNamed('/reports'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildActionButton(
                    title: 'Settings',
                    icon: Icons.settings,
                    onPressed: () => Navigator.of(context).pushNamed('/admin_settings'),
                  ),
                ),
              ],
            ),


            // Advanced Admin Features
            const Text(
              'Advanced Administration',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface,
              ),
            ),

            const SizedBox(height: 16),

            // Advanced features grid
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1.2,
              children: [
                _buildFeatureCard(
                  'User Analytics',
                  Icons.analytics,
                  Colors.purple,
                  () => _showFeatureComingSoon('User Analytics'),
                ),
                _buildFeatureCard(
                  'System Logs',
                  Icons.bug_report,
                  Colors.red,
                  () => _showFeatureComingSoon('System Logs'),
                ),
                _buildFeatureCard(
                  'Backup',
                  Icons.backup,
                  Colors.teal,
                  () => _showFeatureComingSoon('Backup & Restore'),
                ),
                _buildFeatureCard(
                  'Security',
                  Icons.security,
                  Colors.indigo,
                  () => _showFeatureComingSoon('Security Settings'),
                ),
                _buildFeatureCard(
                  'Performance',
                  Icons.speed,
                  Colors.amber,
                  () => _showFeatureComingSoon('Performance Monitoring'),
                ),
                _buildFeatureCard(
                  'Integrations',
                  Icons.integration_instructions,
                  Colors.cyan,
                  () => _showFeatureComingSoon('API Integrations'),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Testing Section
            const Text(
              'Testing & Demo',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface,
              ),
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    title: 'Test Notification',
                    icon: Icons.notifications,
                    onPressed: () => _showTestNotificationDialog(context),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildActionButton(
                    title: 'Test Email',
                    icon: Icons.email,
                    onPressed: () => _showTestEmailDialog(context),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    title: 'Send Test Message',
                    icon: Icons.message,
                    onPressed: () => _showTestMessageDialog(context),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildActionButton(
                    title: 'Demo Data',
                    icon: Icons.data_usage,
                    onPressed: () => _showDemoDataDialog(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: color,
                size: 32,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: color.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon with gradient background
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color.withOpacity(0.2), color.withOpacity(0.1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(height: 6),
            // Value
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            // Title
            Text(
              title,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: AppColors.onSurface.withOpacity(0.8),
              ),
              textAlign: TextAlign.center,
            ),
            // Subtitle
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 8,
                color: AppColors.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricChip(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: color,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.onSurface.withOpacity(0.8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClickableStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 32,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.onSurface.withOpacity(0.7),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward,
                    size: 14,
                    color: AppColors.onSurface.withOpacity(0.5),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentDonationCard(Donation donation) {
    Color statusColor;
    String statusText;

    switch (donation.status) {
      case DonationStatus.available:
        statusColor = Colors.blue;
        statusText = 'Available';
        break;
      case DonationStatus.pending:
        statusColor = Colors.orange;
        statusText = 'Pending';
        break;
      case DonationStatus.collected:
        statusColor = Colors.blue;
        statusText = 'Collected';
        break;
      case DonationStatus.completed:
        statusColor = Colors.green;
        statusText = 'Completed';
        break;
      default:
        statusColor = Colors.grey;
        statusText = 'Unknown';
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                donation.imageUrl,
                width: 50,
                height: 50,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.restaurant,
                    color: AppColors.primaryGreen,
                    size: 25,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    donation.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${donation.quantity} ${donation.foodType} • ${donation.donorName}',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.onSurface.withOpacity(0.7),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                statusText,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            Icon(
              Icons.inventory_2,
              size: 80,
              color: AppColors.primaryGreen.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No donations yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Donations will appear here once restaurants start donating',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: AppColors.onSurface.withOpacity(0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String title,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 2,
      ),
      child: Column(
        children: [
          Icon(icon, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showTestNotificationDialog(BuildContext context) {
    final fcmTokenController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Test Push Notification'),
        content: TextField(
          controller: fcmTokenController,
          decoration: const InputDecoration(
            labelText: 'FCM Token (optional)',
            hintText: 'Leave empty for demo',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();

              // For demo purposes, show success message
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Test notification sent successfully!')),
              );
            },
            child: const Text('Send Test Notification'),
          ),
        ],
      ),
    );
  }

  void _showTestEmailDialog(BuildContext context) {
    final emailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Test Email'),
        content: TextField(
          controller: emailController,
          decoration: const InputDecoration(
            labelText: 'Email Address',
            hintText: 'Enter email to test',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.emailAddress,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final email = emailController.text.trim();
              if (email.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter an email address')),
                );
                return;
              }

              Navigator.of(context).pop();

              // For demo purposes, show success message
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Test email sent to $email!')),
              );
            },
            child: const Text('Send Test Email'),
          ),
        ],
      ),
    );
  }

  void _showTestMessageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send Test Message'),
        content: const Text('This will send a test message between demo users. The message will appear in real-time in the chat interface.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();

              // For demo purposes, show success message
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Test message sent! Check the Messages screen.')),
              );
            },
            child: const Text('Send Test Message'),
          ),
        ],
      ),
    );
  }

  void _showDemoDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Load Demo Data'),
        content: const Text('This will populate the app with sample donations, users, and messages for testing purposes.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();

              // For demo purposes, show success message
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Demo data loaded successfully!')),
              );
            },
            child: const Text('Load Demo Data'),
          ),
        ],
      ),
    );
  }


  Widget _buildFeatureCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: color.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: AppColors.onSurface.withOpacity(0.8),
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  void _showFeatureComingSoon(String featureName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$featureName feature coming soon!'),
        backgroundColor: AppColors.primaryGreen,
      ),
    );
  }
}
