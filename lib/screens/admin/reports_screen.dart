import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/donation.dart';
import '../../models/user.dart';
import '../../providers/donation_provider.dart';
import '../../services/mock_service.dart';
import '../../utils/constants.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final MockService _mockService = MockService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final donationProvider = Provider.of<DonationProvider>(context, listen: false);
      donationProvider.loadAllDonations();
    });
  }

  @override
  Widget build(BuildContext context) {
    final donationProvider = Provider.of<DonationProvider>(context);
    final users = _mockService.getUsers();
    final donations = donationProvider.allDonations;

    // Calculate statistics
    final totalDonations = donations.length;
    final availableDonations = donations.where((d) => d.status == DonationStatus.available).length;
    final pendingDonations = donations.where((d) => d.status == DonationStatus.pending).length;
    final collectedDonations = donations.where((d) => d.status == DonationStatus.collected).length;
    final completedDonations = donations.where((d) => d.status == DonationStatus.completed).length;

    final totalUsers = users.length;
    final restaurantUsers = users.where((u) => u.role == UserRole.restaurant).length;
    final ngoUsers = users.where((u) => u.role == UserRole.ngo).length;
    final adminUsers = users.where((u) => u.role == UserRole.admin).length;

    final totalMeals = donations.fold<int>(0, (sum, d) => sum + d.quantity);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Analytics'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Overview Section
            const Text(
              'Platform Overview',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 16),

            // Key Metrics
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _buildMetricCard(
                  'Total Donations',
                  totalDonations.toString(),
                  Icons.inventory,
                  AppColors.primaryGreen,
                ),
                _buildMetricCard(
                  'Total Meals',
                  totalMeals.toString(),
                  Icons.restaurant,
                  AppColors.primaryOrange,
                ),
                _buildMetricCard(
                  'Active Users',
                  totalUsers.toString(),
                  Icons.people,
                  Colors.blue,
                ),
                _buildMetricCard(
                  'Completed',
                  completedDonations.toString(),
                  Icons.check_circle,
                  Colors.green,
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Donation Status Breakdown
            const Text(
              'Donation Status Breakdown',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 16),

            _buildStatusBreakdown(
              'Available',
              availableDonations,
              totalDonations,
              Colors.blue,
            ),
            const SizedBox(height: 12),
            _buildStatusBreakdown(
              'Pending',
              pendingDonations,
              totalDonations,
              Colors.orange,
            ),
            const SizedBox(height: 12),
            _buildStatusBreakdown(
              'Collected',
              collectedDonations,
              totalDonations,
              Colors.purple,
            ),
            const SizedBox(height: 12),
            _buildStatusBreakdown(
              'Completed',
              completedDonations,
              totalDonations,
              Colors.green,
            ),

            const SizedBox(height: 32),

            // User Distribution
            const Text(
              'User Distribution',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 16),

            _buildUserBreakdown(
              'Restaurants',
              restaurantUsers,
              totalUsers,
              AppColors.primaryOrange,
              Icons.restaurant,
            ),
            const SizedBox(height: 12),
            _buildUserBreakdown(
              'NGOs',
              ngoUsers,
              totalUsers,
              Colors.blue,
              Icons.volunteer_activism,
            ),
            const SizedBox(height: 12),
            _buildUserBreakdown(
              'Admins',
              adminUsers,
              totalUsers,
              Colors.purple,
              Icons.admin_panel_settings,
            ),

            const SizedBox(height: 32),

            // Recent Activity
            const Text(
              'Recent Activity Summary',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 16),

            _buildActivityCard(
              'New Donations This Week',
              '12 donations added',
              Icons.add_circle,
              Colors.green,
            ),
            const SizedBox(height: 12),
            _buildActivityCard(
              'Meals Distributed',
              '$completedDonations successful distributions',
              Icons.local_shipping,
              Colors.blue,
            ),
            const SizedBox(height: 12),
            _buildActivityCard(
              'Active Partnerships',
              '${restaurantUsers + ngoUsers} organizations engaged',
              Icons.handshake,
              AppColors.primaryOrange,
            ),

            const SizedBox(height: 32),

            // Export Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _exportReport,
                icon: const Icon(Icons.download),
                label: const Text('Export Report'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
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
    );
  }

  Widget _buildStatusBreakdown(String status, int count, int total, Color color) {
    final percentage = total > 0 ? (count / total * 100).round() : 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              status,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            '$count ($percentage%)',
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

  Widget _buildUserBreakdown(String role, int count, int total, Color color, IconData icon) {
    final percentage = total > 0 ? (count / total * 100).round() : 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  role,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '$count users',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$percentage%',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityCard(String title, String subtitle, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _exportReport() async {
    // Generate comprehensive report data
    final reportData = _generateReportData();

    // Show export options dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export Report'),
        content: const Text('Choose export format:'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              _exportAsText(reportData);
            },
            icon: const Icon(Icons.text_snippet),
            label: const Text('Text'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              _exportAsCSV(reportData);
            },
            icon: const Icon(Icons.table_chart),
            label: const Text('CSV'),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _generateReportData() {
    final users = _mockService.getUsers();
    final donations = Provider.of<DonationProvider>(context, listen: false).allDonations;

    return {
      'generatedAt': DateTime.now().toString(),
      'summary': {
        'totalDonations': donations.length,
        'totalMeals': donations.fold<int>(0, (sum, d) => sum + d.quantity),
        'totalUsers': users.length,
        'availableDonations': donations.where((d) => d.status == DonationStatus.available).length,
        'pendingDonations': donations.where((d) => d.status == DonationStatus.pending).length,
        'completedDonations': donations.where((d) => d.status == DonationStatus.completed).length,
        'collectedDonations': donations.where((d) => d.status == DonationStatus.collected).length,
        'restaurantUsers': users.where((u) => u.role == UserRole.restaurant).length,
        'ngoUsers': users.where((u) => u.role == UserRole.ngo).length,
        'adminUsers': users.where((u) => u.role == UserRole.admin).length,
      },
      'donations': donations.map((d) => {
        'id': d.id,
        'title': d.title,
        'donorName': d.donorName,
        'quantity': d.quantity,
        'foodType': d.foodType,
        'status': d.status.name,
        'pickupTime': d.pickupTime,
        'address': d.address,
        'description': d.description,
      }).toList(),
      'users': users.map((u) => {
        'id': u.uid,
        'name': u.name,
        'email': u.email,
        'role': u.role.name,
      }).toList(),
    };
  }

  void _exportAsText(Map<String, dynamic> data) {
    final summary = data['summary'] as Map<String, dynamic>;
    final donations = data['donations'] as List<dynamic>;
    final users = data['users'] as List<dynamic>;

    final buffer = StringBuffer();
    buffer.writeln('FoodRescue Platform Report');
    buffer.writeln('Generated: ${data['generatedAt']}');
    buffer.writeln('=' * 50);
    buffer.writeln();

    buffer.writeln('PLATFORM SUMMARY');
    buffer.writeln('-' * 20);
    buffer.writeln('Total Donations: ${summary['totalDonations']}');
    buffer.writeln('Total Meals Served: ${summary['totalMeals']}');
    buffer.writeln('Total Users: ${summary['totalUsers']}');
    buffer.writeln('Available Donations: ${summary['availableDonations']}');
    buffer.writeln('Pending Donations: ${summary['pendingDonations']}');
    buffer.writeln('Completed Donations: ${summary['completedDonations']}');
    buffer.writeln('Collected Donations: ${summary['collectedDonations']}');
    buffer.writeln();

    buffer.writeln('USER DISTRIBUTION');
    buffer.writeln('-' * 20);
    buffer.writeln('Restaurants: ${summary['restaurantUsers']}');
    buffer.writeln('NGOs: ${summary['ngoUsers']}');
    buffer.writeln('Admins: ${summary['adminUsers']}');
    buffer.writeln();

    buffer.writeln('RECENT DONATIONS');
    buffer.writeln('-' * 20);
    for (var i = 0; i < donations.length && i < 10; i++) {
      final donation = donations[i];
      buffer.writeln('${i + 1}. ${donation['title']} - ${donation['quantity']} ${donation['foodType']} (${donation['status']})');
    }

    // For demo purposes, just show success message
    // In a real app, this would save to file or share
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Report generated successfully! (Text format)'),
        action: SnackBarAction(
          label: 'View',
          onPressed: () => _showReportPreview(buffer.toString()),
        ),
      ),
    );
  }

  void _exportAsCSV(Map<String, dynamic> data) {
    final donations = data['donations'] as List<dynamic>;
    final users = data['users'] as List<dynamic>;

    final buffer = StringBuffer();

    // Donations CSV
    buffer.writeln('DONATIONS');
    buffer.writeln('ID,Title,Donor,Quantity,Food Type,Status,Pickup Time,Address,Description');
    for (final donation in donations) {
      buffer.writeln('"${donation['id']}","${donation['title']}","${donation['donorName']}","${donation['quantity']}","${donation['foodType']}","${donation['status']}","${donation['pickupTime']}","${donation['address']}","${donation['description']}"');
    }
    buffer.writeln();

    // Users CSV
    buffer.writeln('USERS');
    buffer.writeln('ID,Name,Email,Role');
    for (final user in users) {
      buffer.writeln('"${user['id']}","${user['name']}","${user['email']}","${user['role']}"');
    }

    // For demo purposes, just show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Report generated successfully! (CSV format)'),
        action: SnackBarAction(
          label: 'View',
          onPressed: () => _showReportPreview(buffer.toString()),
        ),
      ),
    );
  }

  void _showReportPreview(String reportContent) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report Preview'),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: SingleChildScrollView(
            child: Text(
              reportContent,
              style: const TextStyle(
                fontSize: 12,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              // In a real app, this would share or save the file
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Report sharing feature coming soon!')),
              );
              Navigator.of(context).pop();
            },
            child: const Text('Share'),
          ),
        ],
      ),
    );
  }
}