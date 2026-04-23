import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/donation_provider.dart';
import '../../models/donation.dart';
import '../../utils/constants.dart';

class ImpactDashboard extends StatelessWidget {
  const ImpactDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Impact Dashboard'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: Consumer<DonationProvider>(
        builder: (context, donationProvider, child) {
          final allDonations = donationProvider.allDonations;
          final availableDonations = donationProvider.availableDonations;
          final requestedDonations = donationProvider.requestedDonations;

          // Calculate impact metrics with null safety
          final totalMeals = allDonations.where((d) => d != null).fold<int>(0, (sum, donation) => sum + (donation.quantity ?? 0));
          final mealsDistributed = requestedDonations.where((d) => d != null).fold<int>(0, (sum, donation) => sum + (donation.quantity ?? 0));
          final mealsAvailable = availableDonations.where((d) => d != null).fold<int>(0, (sum, donation) => sum + (donation.quantity ?? 0));
          final wastePrevented = mealsDistributed; // Assuming each meal saved prevents waste

          final restaurantsHelped = allDonations.where((d) => d != null && d.donorId != null).map((d) => d.donorId).toSet().length;
          final ngosServed = requestedDonations.where((d) => d != null).map((d) => d.id).toSet().length; // Simplified

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primaryGreen, AppColors.primaryOrange],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.analytics,
                            color: Colors.white,
                            size: 32,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'ResQNet Impact',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Together we\'re making a difference!',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.9),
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

                // Key Metrics
                const Text(
                  'Key Metrics',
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
                      child: _buildMetricCard(
                        'Meals Saved',
                        totalMeals.toString(),
                        Icons.restaurant,
                        Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMetricCard(
                        'Meals Distributed',
                        mealsDistributed.toString(),
                        Icons.volunteer_activism,
                        Colors.blue,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        'Waste Prevented',
                        '${wastePrevented}kg',
                        Icons.recycling,
                        Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMetricCard(
                        'Available Now',
                        mealsAvailable.toString(),
                        Icons.inventory,
                        Colors.purple,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Community Impact
                const Text(
                  'Community Impact',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 16),

                _buildImpactCard(
                  'Restaurants Supported',
                  '$restaurantsHelped restaurants connected',
                  'Helping local businesses reduce food waste',
                  Icons.business,
                  Colors.teal,
                ),

                const SizedBox(height: 12),

                _buildImpactCard(
                  'NGOs Served',
                  '$ngosServed organizations assisted',
                  'Supporting community feeding programs',
                  Icons.groups,
                  Colors.indigo,
                ),

                const SizedBox(height: 12),

                _buildImpactCard(
                  'Environmental Impact',
                  '${wastePrevented * 2.5}kg CO₂ saved',
                  'Reducing greenhouse gas emissions',
                  Icons.eco,
                  Colors.green,
                ),

                const SizedBox(height: 24),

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

                ...allDonations.take(5).where((donation) => donation != null).map((donation) => _buildActivityItem(donation)),

                const SizedBox(height: 24),

                // Call to Action
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.primaryGreen.withOpacity(0.3),
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.celebration,
                        color: AppColors.primaryGreen,
                        size: 48,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Every meal counts!',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Together, we\'re creating a sustainable future by connecting surplus food with those who need it most.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.onSurfaceSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [AppShadows.soft],
        border: Border.all(
          color: color.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 32,
          ),
          const SizedBox(height: 8),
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
              fontSize: 12,
              color: AppColors.onSurfaceSecondary,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildImpactCard(String title, String value, String description, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [AppShadows.soft],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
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
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    color: color,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.onSurfaceSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem(dynamic donation) {
    if (donation == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [AppShadows.soft],
      ),
      child: Row(
        children: [
          Icon(
            Icons.restaurant,
            color: AppColors.primaryGreen,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  donation.title ?? 'Unknown Donation',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  '${donation.quantity ?? 0} ${donation.foodType ?? 'Food'} from ${donation.donorName ?? 'Unknown'}',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.onSurfaceSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getStatusColor(donation.status).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              donation.status?.toString().split('.').last.toUpperCase() ?? 'UNKNOWN',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: _getStatusColor(donation.status),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(dynamic status) {
    if (status == null) return Colors.grey;
    switch (status) {
      case DonationStatus.available:
        return Colors.green;
      case DonationStatus.pending:
        return Colors.orange;
      case DonationStatus.collected:
        return Colors.blue;
      case DonationStatus.completed:
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}