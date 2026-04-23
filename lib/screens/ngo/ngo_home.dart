import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/donation.dart';
import '../../models/user.dart';
import '../../providers/donation_provider.dart';
import '../../providers/user_provider.dart';
import '../../screens/common/drawer.dart';
import '../../screens/common/donation_card.dart';
import '../../utils/constants.dart';
import '../../utils/image_helper.dart';
import '../../widgets/custom_button.dart';

class NgoHomeScreen extends StatefulWidget {
  const NgoHomeScreen({super.key});

  @override
  State<NgoHomeScreen> createState() => _NgoHomeScreenState();
}

class _NgoHomeScreenState extends State<NgoHomeScreen> with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  DonationCategory? _selectedFilter;  // Changed from String to DonationCategory?
  String _sortBy = 'Newest';
  bool _showFilters = false;
  late AnimationController _filterAnimationController;
  late Animation<double> _filterAnimation;

  // Filter options - all categories for NGO
  List<DonationCategory> get _filterOptions => [ 
    DonationCategory.food, 
    DonationCategory.clothes, 
    DonationCategory.otherMaterials 
  ];
  final List<String> _sortOptions = ['Newest', 'Oldest', 'Quantity: High to Low', 'Quantity: Low to High'];

  @override
  void initState() {
    super.initState();

    _filterAnimationController = AnimationController(
      duration: AppConstants.animationNormal,
      vsync: this,
    );
    _filterAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _filterAnimationController, curve: Curves.easeInOut),
    );

    // Load all donations when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final donationProvider = Provider.of<DonationProvider>(context, listen: false);
      donationProvider.loadAvailableDonations();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _filterAnimationController.dispose();
    super.dispose();
  }

  List<Donation> _getFilteredAndSortedDonations(List<Donation> donations) {
    // First filter
    final filtered = donations.where((donation) {
      // Filter by status (only available donations)
      if (donation.status != DonationStatus.available) return false;

      // Filter by category (new logic for RescueNet)
      if (_selectedFilter != null && donation.category != _selectedFilter) return false;

      // Filter by search query
      final query = _searchController.text.toLowerCase();
      if (query.isNotEmpty) {
        return donation.title.toLowerCase().contains(query) ||
               donation.description.toLowerCase().contains(query) ||
               donation.address.toLowerCase().contains(query) ||
               donation.donorName.toLowerCase().contains(query);
      }

      return true;
    }).toList();

    // Then sort
    filtered.sort((a, b) {
      switch (_sortBy) {
        case 'Newest':
          // Assuming newer donations have higher IDs (for demo)
          return b.id.compareTo(a.id);
        case 'Oldest':
          return a.id.compareTo(b.id);
        case 'Quantity: High to Low':
          return b.quantity.compareTo(a.quantity);
        case 'Quantity: Low to High':
          return a.quantity.compareTo(b.quantity);
        default:
          return 0;
      }
    });

    return filtered;
  }

  Widget _buildCategoryCard({
    required BuildContext context,
    required DonationCategory category,
    required IconData icon,
    required String label,
    required Color color,
    required int count,
  }) {
    final isSelected = _selectedFilter == category;
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: InkWell(
        onTap: () {
          setState(() {
            if (_selectedFilter == category) {
              _selectedFilter = null; // Deselect if already selected
            } else {
              _selectedFilter = category;
            }
          });
        },
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: AppConstants.animationFast,
          width: 90,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.15) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? color : Colors.grey.shade200,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? color : AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count available',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _requestDonation(Donation donation) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final donationProvider = Provider.of<DonationProvider>(context, listen: false);

    if (userProvider.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to request donations')),
      );
      return;
    }

    try {
      await donationProvider.requestDonation(donation.id, userProvider.currentUser!.uid, context);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Request for "${donation.title}" sent successfully!')),
        );
        // Close the bottom sheet
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send request: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final donationProvider = Provider.of<DonationProvider>(context);
    final user = userProvider.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('RescueNet - NGO Dashboard'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.warning, color: Colors.red),
            onPressed: () => Navigator.of(context).pushNamed('/emergency-alert'),
            tooltip: 'Emergency Alert',
          ),
          IconButton(
            icon: const Icon(Icons.map),
            onPressed: () => Navigator.of(context).pushNamed('/live-map'),
            tooltip: 'View on Map',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => donationProvider.loadAvailableDonations(),
          ),
        ],
      ),
      drawer: AppDrawer(userRole: UserRole.ngo),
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
                        'title': 'NGO Dashboard',
                        'description': 'Connect with donors to receive surplus donations of food, clothes, medicine, and other essential materials for your community.',
                        'icon': Icons.volunteer_activism,
                        'iconColor': AppColors.primaryGreen,
                        'features': [
                          'Browse available donations (Food, Clothes, Medicine, Others)',
                          'Request donations from donors',
                          'Track donation pickup and delivery',
                          'Real-time communication with donors',
                          'View donation history and impact'
                        ],
                        'additionalInfo': 'NGOs play a vital role in distributing essential materials to those in need. Your work helps reduce waste and help those in need simultaneously.',
                      }),
                      borderRadius: BorderRadius.circular(25),
                      child: CircleAvatar(
                        radius: 25,
                        backgroundColor: Colors.white.withOpacity(0.2),
                        child: const Icon(
                          Icons.volunteer_activism,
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
                            'Welcome back, ${user?.name ?? 'NGO'}!',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'Find donations to help your community',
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

          // Category Quick Access - RescueNet Feature
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: AppColors.surface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.category, color: AppColors.primaryGreen, size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      'Browse by Category',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildCategoryCard(
                        context: context,
                        category: DonationCategory.food,
                        icon: Icons.restaurant,
                        label: 'Food',
                        color: Colors.green,
                        count: donationProvider.availableDonations.where((d) => d.category == DonationCategory.food && d.status == DonationStatus.available).length,
                      ),
                      _buildCategoryCard(
                        context: context,
                        category: DonationCategory.otherMaterials,
                        icon: Icons.inventory_2,
                        label: 'Others',
                        color: Colors.purple,
                        count: donationProvider.availableDonations.where((d) => d.category == DonationCategory.otherMaterials && d.status == DonationStatus.available).length,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Enhanced Search and Filter
          Container(
            color: AppColors.surface,
            child: Column(
              children: [
                // Search Bar with Filter Toggle
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [AppShadows.soft],
                          ),
                          child: TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'Search donations, restaurants, locations...',
                              hintStyle: TextStyle(color: AppColors.onSurface.withOpacity(0.5)),
                              prefixIcon: Icon(Icons.search, color: AppColors.primaryGreen),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            ),
                            onChanged: (value) => setState(() {}),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: _showFilters ? AppColors.primaryGreen : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [AppShadows.soft],
                        ),
                        child: IconButton(
                          icon: Icon(
                            _showFilters ? Icons.filter_list_off : Icons.filter_list,
                            color: _showFilters ? Colors.white : AppColors.primaryGreen,
                          ),
                          onPressed: () {
                            setState(() {
                              _showFilters = !_showFilters;
                              if (_showFilters) {
                                _filterAnimationController.forward();
                              } else {
                                _filterAnimationController.reverse();
                              }
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Animated Filter Panel
                SizeTransition(
                  sizeFactor: _filterAnimation,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Filter Chips
                        Text(
                          'Filter by Category',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: AppColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            // All option
                            AnimatedContainer(
                              duration: AppConstants.animationFast,
                              child: FilterChip(
                                label: const Text('All'),
                                selected: _selectedFilter == null,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedFilter = null;
                                  });
                                },
                                backgroundColor: Colors.white,
                                selectedColor: AppColors.primaryGreen.withOpacity(0.1),
                                checkmarkColor: AppColors.primaryGreen,
                                labelStyle: TextStyle(
                                  color: _selectedFilter == null ? AppColors.primaryGreen : AppColors.onSurface,
                                  fontWeight: _selectedFilter == null ? FontWeight.bold : FontWeight.normal,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: BorderSide(
                                    color: _selectedFilter == null ? AppColors.primaryGreen : AppColors.onSurface.withOpacity(0.3),
                                    width: _selectedFilter == null ? 2 : 1,
                                  ),
                                ),
                              ),
                            ),
                            // Category options
                            ..._filterOptions.map((category) {
                              final isSelected = _selectedFilter == category;
                              return AnimatedContainer(
                                duration: AppConstants.animationFast,
                                child: FilterChip(
                                  label: Text(category.displayName),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    setState(() {
                                      _selectedFilter = selected ? category : null;
                                    });
                                  },
                                  backgroundColor: Colors.white,
                                  selectedColor: AppColors.primaryGreen.withOpacity(0.1),
                                  checkmarkColor: AppColors.primaryGreen,
                                  labelStyle: TextStyle(
                                    color: isSelected ? AppColors.primaryGreen : AppColors.onSurface,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                    side: BorderSide(
                                      color: isSelected ? AppColors.primaryGreen : AppColors.onSurface.withOpacity(0.3),
                                      width: isSelected ? 2 : 1,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Sort Options
                        const Text(
                          'Sort by',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: AppColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [AppShadows.soft],
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _sortBy,
                              isExpanded: true,
                              icon: Icon(Icons.sort, color: AppColors.primaryGreen),
                              items: _sortOptions.map((sort) {
                                return DropdownMenuItem(
                                  value: sort,
                                  child: Text(
                                    sort,
                                    style: const TextStyle(
                                      color: AppColors.onSurface,
                                      fontSize: 14,
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _sortBy = value!;
                                });
                              },
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Results Header & Donations List
          Expanded(
            child: donationProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : Consumer<DonationProvider>(
                    builder: (context, provider, child) {
                      final filteredDonations = _getFilteredAndSortedDonations(provider.availableDonations);

                      return Column(
                        children: [
                          // Results Count & Map Info
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            color: AppColors.surface,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    InkWell(
                                      onTap: () => Navigator.of(context).pushNamed('/info', arguments: {
                                        'title': 'Donations',
                                        'description': 'Browse and request donations from local restaurants, shops, and individuals. Each donation represents items that would otherwise go to waste.',
                                        'icon': Icons.volunteer_activism,
                                        'iconColor': AppColors.primaryGreen,
                                        'features': [
                                          'View donations by category (Food, Clothes, Medicine, Other)',
                                          'Search donations by location and donor',
                                          'Real-time availability updates',
                                          'Detailed donation information',
                                          'Direct communication with donors',
                                          'Filter by donation type'
                                        ],
                                        'additionalInfo': 'RescueNet accepts Food, Clothes, Medicines, and Other Materials from restaurants, shops, individuals, and pharmacies.',
                                      }),
                                      child: Icon(
                                        Icons.restaurant_menu,
                                        color: AppColors.primaryGreen,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${filteredDonations.length} donation${filteredDonations.length != 1 ? 's' : ''} found',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.onSurfaceSecondary,
                                      ),
                                    ),
                                    const Spacer(),
                                    if (_selectedFilter != null || _searchController.text.isNotEmpty || _sortBy != 'Newest')
                                      TextButton.icon(
                                        onPressed: () {
                                          setState(() {
                                            _selectedFilter = null;
                                            _searchController.clear();
                                            _sortBy = 'Newest';
                                          });
                                        },
                                        icon: Icon(
                                          Icons.clear_all,
                                          size: 16,
                                          color: AppColors.primaryGreen,
                                        ),
                                        label: Text(
                                          'Clear filters',
                                          style: TextStyle(
                                            color: AppColors.primaryGreen,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),

                                const SizedBox(height: 8),

                                // Map Info Banner
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.blue.withOpacity(0.3)),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.map,
                                        color: Colors.blue,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          '📍 View real-time locations on the map! See your GPS position and nearby restaurants/NGOs.',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.blue[700],
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.of(context).pushNamed('/live-map'),
                                        child: const Text(
                                          'View Map',
                                          style: TextStyle(
                                            color: Colors.blue,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Donations List
                          Expanded(
                            child: filteredDonations.isEmpty
                                ? _buildEmptyState()
                                : RefreshIndicator(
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
                                            showActions: true,
                                            onRequest: () => _requestDonation(donation),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                          ),
                        ],
                      );
                    },
                  ),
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
            color: AppColors.primaryGreen.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No donations found',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.onSurface.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your search or filter criteria',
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
                            color: AppColors.primaryGreen.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            donation.status.name.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryGreen,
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
              _buildDetailRow('Donor', donation.donorName),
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
                      text: 'Request Donation',
                      onPressed: () => _requestDonation(donation),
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
}
