import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/donation.dart';
import '../../models/user.dart';
import '../../providers/donation_provider.dart';
import '../../providers/user_provider.dart';
import '../../screens/common/drawer.dart';
import '../../screens/common/donation_card.dart';
import '../../screens/ngo/ngo_dashboard.dart';
import '../../screens/ngo/ngo_profile.dart';
import '../../screens/restaurant/restaurant_home.dart';
import '../../utils/constants.dart';

class BrowseDonationsScreen extends StatefulWidget {
  const BrowseDonationsScreen({super.key});

  @override
  State<BrowseDonationsScreen> createState() => _BrowseDonationsScreenState();
}

class _BrowseDonationsScreenState extends State<BrowseDonationsScreen> {
  final TextEditingController _searchController = TextEditingController();
  DonationCategory? _selectedFilter;
  int _currentIndex = 1;
  String _selectedDonorType = 'All';

  List<DonationCategory> get _filterOptions => [
    DonationCategory.food,
    DonationCategory.clothes,
    DonationCategory.otherMaterials
  ];

  // All donor types - restaurants, individuals, donors, etc.
  List<String> get _donorTypeOptions => ['All', 'Restaurant', 'Individual', 'Donor', 'Hotel', 'Catering', 'Supermarket', 'Bakery'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final donationProvider = Provider.of<DonationProvider>(context, listen: false);
      donationProvider.loadAvailableDonations();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (index == _currentIndex) return;

    switch (index) {
      case 0:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const NgoDashboardScreen()),
        );
        break;
      case 1:
        break;
      case 2:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const RestaurantHomeScreen()),
        );
        break;
      case 3:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const NgoProfileScreen()),
        );
        break;
    }
    setState(() {
      _currentIndex = index;
    });
  }

  List<Donation> _getFilteredDonations(List<Donation> donations) {
    return donations.where((donation) {
      // Filter by status
      if (donation.status != DonationStatus.available) return false;

      // Filter by category
      if (_selectedFilter != null && donation.category != _selectedFilter) return false;

      // Filter by donor type (restaurants, individuals, hotels, catering, etc.)
      if (_selectedDonorType != 'All') {
        final donorName = donation.donorName?.toLowerCase() ?? '';
        final donorType = _selectedDonorType.toLowerCase();
        
        bool matches = false;
        switch (_selectedDonorType) {
          case 'Restaurant':
            matches = donorName.contains('restaurant') || donorName.contains('cafe') || donorName.contains('hotel');
            break;
          case 'Individual':
            matches = !donorName.contains('restaurant') && !donorName.contains('cafe') && !donorName.contains('hotel') && !donorName.contains('catering') && !donorName.contains('supermarket') && !donorName.contains('bakery');
            break;
          case 'Hotel':
            matches = donorName.contains('hotel') || donorName.contains('resort');
            break;
          case 'Catering':
            matches = donorName.contains('catering') || donorName.contains('tiffin') || donorName.contains('food');
            break;
          case 'Supermarket':
            matches = donorName.contains('supermarket') || donorName.contains('grocery') || donorName.contains('mart');
            break;
          case 'Bakery':
            matches = donorName.contains('bakery') || donorName.contains('bake') || donorName.contains('cake');
            break;
          case 'Donor':
            matches = donorName.contains('donor') || donorName.contains('charity') || donorName.contains('ngo');
            break;
          default:
            matches = true;
        }
        if (!matches) return false;
      }

      // Filter by search
      final query = _searchController.text.toLowerCase();
      if (query.isNotEmpty) {
        return donation.title.toLowerCase().contains(query) ||
            donation.description.toLowerCase().contains(query) ||
            donation.address.toLowerCase().contains(query);
      }

      return true;
    }).toList();
  }

  Widget _buildDonorTypeChip(String donorType, IconData icon, Color color) {
    final isSelected = _selectedDonorType == donorType;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: isSelected,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: isSelected ? Colors.white : color),
            const SizedBox(width: 6),
            Text(donorType),
          ],
        ),
        onSelected: (selected) {
          setState(() {
            _selectedDonorType = selected ? donorType : 'All';
          });
        },
        backgroundColor: Colors.white,
        selectedColor: color,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppColors.onSurface,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        checkmarkColor: Colors.white,
        side: BorderSide(
          color: isSelected ? color : Colors.grey.shade300,
        ),
      ),
    );
  }

  Widget _buildQuickFilterChip(DonationCategory? category, String label, IconData icon, Color color) {
    final isSelected = _selectedFilter == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: isSelected,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: isSelected ? Colors.white : color),
            const SizedBox(width: 6),
            Text(label),
          ],
        ),
        onSelected: (selected) {
          setState(() {
            _selectedFilter = selected ? category : null;
          });
        },
        backgroundColor: Colors.white,
        selectedColor: color,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppColors.onSurface,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        checkmarkColor: Colors.white,
        side: BorderSide(
          color: isSelected ? color : Colors.grey.shade300,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final donationProvider = Provider.of<DonationProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ResQNet - Browse Donations'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => donationProvider.loadAvailableDonations(),
          ),
        ],
      ),
      drawer: AppDrawer(userRole: UserRole.ngo),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.surface,
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search donations...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  onChanged: (value) => setState(() {}),
                ),
                const SizedBox(height: 12),
                // Donor Type Filter
                Row(
                  children: [
                    const Text(
                      'Donor Type:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildDonorTypeChip('All', Icons.list, Colors.grey),
                            _buildDonorTypeChip('Restaurant', Icons.restaurant, Colors.green),
                            _buildDonorTypeChip('Individual', Icons.person, Colors.blue),
                            _buildDonorTypeChip('Hotel', Icons.hotel, Colors.orange),
                            _buildDonorTypeChip('Catering', Icons.fastfood, Colors.purple),
                            _buildDonorTypeChip('Supermarket', Icons.shopping_cart, Colors.teal),
                            _buildDonorTypeChip('Bakery', Icons.bakery_dining, Colors.brown),
                            _buildDonorTypeChip('Donor', Icons.volunteer_activism, Colors.red),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Category Filter
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _buildQuickFilterChip(null, 'All', Icons.list, Colors.grey),
                      _buildQuickFilterChip(DonationCategory.food, 'Food', Icons.restaurant, Colors.green),
                      _buildQuickFilterChip(DonationCategory.clothes, 'Clothes', Icons.checkroom, Colors.blue),
                      _buildQuickFilterChip(DonationCategory.otherMaterials, 'Others', Icons.inventory_2, Colors.purple),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: donationProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : Consumer<DonationProvider>(
                    builder: (context, provider, child) {
                      final filteredDonations = _getFilteredDonations(provider.availableDonations);
                      if (filteredDonations.isEmpty) {
                        return _buildEmptyState();
                      }
                      return RefreshIndicator(
                        onRefresh: () async => provider.loadAvailableDonations(),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredDonations.length,
                          itemBuilder: (context, index) {
                            final donation = filteredDonations[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: DonationCard(
                                donation: donation,
                                onTap: () => _showDonationDetails(donation),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primaryGreen,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Browse',
          ),
        BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Individuals',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 80,
            color: AppColors.primaryGreen.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'No donations found',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Try adjusting your search or filter criteria',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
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
              Row(
                children: [
                  Expanded(
                    child: Text(
                      donation.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildDetailRow('Quantity', '${donation.quantity} ${donation.foodType}'),
              _buildDetailRow('Pickup Time', donation.pickupTime),
              _buildDetailRow('Address', donation.address),
              _buildDetailRow('Description', donation.description),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _requestDonation(donation),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Request Donation'),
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
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  void _requestDonation(Donation donation) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final donationProvider = Provider.of<DonationProvider>(context, listen: false);

    try {
      await donationProvider.requestDonation(
        donation.id,
        userProvider.currentUser!.uid,
        context,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Donation request sent successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error requesting donation: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
