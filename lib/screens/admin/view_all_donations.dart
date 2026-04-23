import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/donation.dart';
import '../../providers/donation_provider.dart';
import '../../utils/constants.dart';
import '../common/donation_card.dart';

class ViewAllDonationsScreen extends StatefulWidget {
  const ViewAllDonationsScreen({super.key});

  @override
  State<ViewAllDonationsScreen> createState() => _ViewAllDonationsScreenState();
}

class _ViewAllDonationsScreenState extends State<ViewAllDonationsScreen> {
  String _selectedFilter = 'All';
  final List<String> _filterOptions = ['All', 'Available', 'Pending', 'Collected', 'Completed'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final donationProvider = Provider.of<DonationProvider>(context, listen: false);
      donationProvider.loadAllDonations();
    });
  }

  List<Donation> _getFilteredDonations(List<Donation> donations) {
    if (_selectedFilter == 'All') return donations;

    return donations.where((donation) {
      switch (_selectedFilter) {
        case 'Available':
          return donation.status == DonationStatus.available;
        case 'Pending':
          return donation.status == DonationStatus.pending;
        case 'Collected':
          return donation.status == DonationStatus.collected;
        case 'Completed':
          return donation.status == DonationStatus.completed;
        default:
          return true;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final donationProvider = Provider.of<DonationProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Donations'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => donationProvider.loadAllDonations(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Section
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.surface,
            child: Row(
              children: [
                const Text(
                  'Filter by status:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedFilter,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: _filterOptions.map((filter) {
                      return DropdownMenuItem(
                        value: filter,
                        child: Text(filter),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedFilter = value!;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),

          // Donations List
          Expanded(
            child: donationProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : Consumer<DonationProvider>(
                    builder: (context, provider, child) {
                      final filteredDonations = _getFilteredDonations(provider.allDonations);
                      if (filteredDonations.isEmpty) {
                        return _buildEmptyState();
                      }
                      return RefreshIndicator(
                        onRefresh: () async => provider.loadAllDonations(),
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
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2,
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
            'Try adjusting your filter criteria',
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
                    child: Image.network(
                      donation.imageUrl,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.restaurant,
                          color: AppColors.primaryGreen,
                          size: 40,
                        ),
                      ),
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
              _buildDetailRow('Donor', donation.donorName),
              _buildDetailRow('Quantity', '${donation.quantity} ${donation.foodType}'),
              _buildDetailRow('Pickup Time', donation.pickupTime),
              _buildDetailRow('Address', donation.address),
              _buildDetailRow('Description', donation.description),

              const SizedBox(height: 20),

              // Admin Actions
              const Text(
                'Admin Actions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _updateDonationStatus(donation, DonationStatus.available),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Mark Available'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _updateDonationStatus(donation, DonationStatus.pending),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Mark Pending'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _updateDonationStatus(donation, DonationStatus.collected),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Mark Collected'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _updateDonationStatus(donation, DonationStatus.completed),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Mark Completed'),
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
        return Colors.blue;
      case DonationStatus.pending:
        return Colors.orange;
      case DonationStatus.collected:
        return Colors.purple;
      case DonationStatus.completed:
        return Colors.green;
      default:
        return AppColors.onSurface;
    }
  }

  void _updateDonationStatus(Donation donation, DonationStatus newStatus) {
    final donationProvider = Provider.of<DonationProvider>(context, listen: false);
    donationProvider.updateDonationStatus(donation.id, newStatus);
    Navigator.of(context).pop(); // Close bottom sheet
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Donation status updated to ${newStatus.name}')),
    );
  }
}