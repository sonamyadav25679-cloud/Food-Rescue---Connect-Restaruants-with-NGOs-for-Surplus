import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/donation.dart';
import '../../models/user.dart';
import '../../providers/donation_provider.dart';
import '../../providers/user_provider.dart';
import '../../screens/common/drawer.dart';
import '../../screens/common/donation_card.dart';
import '../../screens/restaurant/add_donation.dart';
import '../../screens/restaurant/restaurant_settings_screen.dart';
import '../../utils/constants.dart';
import '../../utils/image_helper.dart';
import '../../widgets/custom_button.dart';

class RestaurantHomeScreen extends StatefulWidget {
  const RestaurantHomeScreen({super.key});

  @override
  State<RestaurantHomeScreen> createState() => _RestaurantHomeScreenState();
}

class _RestaurantHomeScreenState extends State<RestaurantHomeScreen> {
  int _currentIndex = 0; // Start at Home tab

  @override
  void initState() {
    super.initState();
    // Load donations when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final donationProvider = Provider.of<DonationProvider>(context, listen: false);
      if (userProvider.currentUser != null) {
        donationProvider.loadMyDonations(userProvider.currentUser!.uid);
      }
    });
  }

  void _onTabTapped(int index) {
    if (index == _currentIndex) return;
    
    switch (index) {
      case 0:
        // Already on home
        break;
      case 1:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const AddDonationScreen()),
        );
        break;
      case 2:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const RestaurantSettingsScreen()),
        );
        break;
    }
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final donationProvider = Provider.of<DonationProvider>(context);
    final user = userProvider.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Donations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              if (userProvider.currentUser != null) {
                donationProvider.loadMyDonations(userProvider.currentUser!.uid);
              }
            },
          ),
        ],
      ),
      drawer: AppDrawer(userRole: UserRole.restaurant),
      body: Column(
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
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.of(context).pushNamed('/info', arguments: {
                        'title': 'Restaurant Dashboard',
                        'description': 'Manage your food donations and help reduce food waste by connecting with local NGOs and communities in need.',
                        'icon': Icons.restaurant,
                        'iconColor': AppColors.primaryGreen,
                        'features': [
                          'Add and manage food donations',
                          'Track donation status (Available, Pending, Collected, Completed)',
                          'Real-time communication with NGOs',
                          'View donation statistics and impact',
                          'Receive requests from NGOs for your donations'
                        ],
                        'additionalInfo': 'As a restaurant partner, you play a crucial role in the fight against food waste. Your surplus food can provide meals for those in need.',
                      }),
                      borderRadius: BorderRadius.circular(25),
                      child: CircleAvatar(
                        radius: 25,
                        backgroundColor: Colors.white.withOpacity(0.2),
                        child: const Icon(
                          Icons.restaurant,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome back, ${user?.name ?? 'Restaurant'}!',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'Manage your food donations',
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
                const SizedBox(height: 20),
                // Stats Row
                Row(
                  children: [
                    _buildStatCard(
                      'Active',
                      donationProvider.myDonations
                          .where((d) => d.status == DonationStatus.available)
                          .length
                          .toString(),
                      Icons.inventory,
                    ),
                    const SizedBox(width: 12),
                    _buildStatCard(
                      'Collected',
                      donationProvider.myDonations
                          .where((d) => d.status == DonationStatus.collected)
                          .length
                          .toString(),
                      Icons.check_circle,
                    ),
                    const SizedBox(width: 12),
                    _buildStatCard(
                      'Completed',
                      donationProvider.myDonations
                          .where((d) => d.status == DonationStatus.completed)
                          .length
                          .toString(),
                      Icons.done_all,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Donations List
          Expanded(
            child: donationProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : donationProvider.myDonations.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: () async {
                          if (userProvider.currentUser != null) {
                            donationProvider.loadMyDonations(userProvider.currentUser!.uid);
                          }
                        },
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: donationProvider.myDonations.length,
                          itemBuilder: (context, index) {
                            final donation = donationProvider.myDonations[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: DonationCard(
                                donation: donation,
                                onTap: () => _showDonationDetails(donation),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNewDonation,
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Donation'),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primaryGreen,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle),
            label: 'Add',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Expanded(
      child: InkWell(
        onTap: () => Navigator.of(context).pushNamed('/info', arguments: {
          'title': '$label Donations',
          'description': 'Track and manage your $label.toLowerCase() donations. Monitor the lifecycle of your food contributions from creation to completion.',
          'icon': icon,
          'iconColor': Colors.white,
          'features': [
            'View all $label.toLowerCase() donations',
            'Track donation progress',
            'Monitor pickup and delivery status',
            'View detailed donation information',
            'Contact NGOs for coordination'
          ],
          'additionalInfo': '$value donations are currently in $label status. Each donation helps feed families in need.',
        }),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 12,
                ),
              ),
            ],
          ),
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
            Icons.restaurant_menu,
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
            'Start sharing your surplus food with the community',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: AppColors.onSurface.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 24),
          CustomButton(
            text: 'Add Your First Donation',
            onPressed: _addNewDonation,
            width: 200,
          ),
        ],
      ),
    );
  }

  void _addNewDonation() {
    Navigator.of(context).pushNamed('/add-donation');
  }

  void _showDonationDetails(Donation donation) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: buildImage(
                      donation.imageUrl,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          donation.title,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getStatusColor(donation.status).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            donation.status.name.toUpperCase(),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: _getStatusColor(donation.status),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Details
              _buildDetailRow('Quantity', '${donation.quantity} ${donation.foodType}'),
              _buildDetailRow('Pickup Time', donation.pickupTime),
              _buildDetailRow('Address', donation.address),
              _buildDetailRow('Description', donation.description),

              const SizedBox(height: 20),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'Edit Donation',
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).pushNamed('/edit-donation', arguments: donation);
                      },
                      isOutlined: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      text: 'Delete',
                      onPressed: () => _showDeleteConfirmation(donation),
                      isOutlined: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: AppColors.onSurface.withOpacity(0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(DonationStatus status) {
    switch (status) {
      case DonationStatus.available:
        return AppColors.primaryGreen;
      case DonationStatus.pending:
        return AppColors.primaryOrange;
      case DonationStatus.collected:
        return Colors.blue;
      case DonationStatus.completed:
        return Colors.purple;
      default:
        return AppColors.onSurface;
    }
  }

  void _showDeleteConfirmation(Donation donation) {
    final donationProvider = Provider.of<DonationProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Donation'),
        content: const Text('Are you sure you want to delete this donation?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop(); // Close dialog
              Navigator.of(context).pop(); // Close bottom sheet

              try {
                await donationProvider.deleteDonation(donation.id);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Donation deleted successfully!')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error deleting donation: $e')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
