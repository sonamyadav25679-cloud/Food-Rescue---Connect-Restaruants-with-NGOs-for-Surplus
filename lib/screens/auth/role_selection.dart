import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../services/location_service.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> with TickerProviderStateMixin {
  UserRole? _selectedRole;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  // Location variables for Individual users
  final LocationService _locationService = LocationService();
  double? _individualLatitude;
  double? _individualLongitude;
  String? _individualAddress;
  bool _isLoadingLocation = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _getIndividualLocation() async {
    setState(() => _isLoadingLocation = true);
    
    try {
      // Request location permission
      final hasPermission = await _locationService.requestPermission();
      if (!hasPermission) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Location permission denied. Please enable location services.'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Get current position
      final position = await _locationService.getCurrentPosition();
      if (position != null) {
        setState(() {
          _individualLatitude = position.latitude;
          _individualLongitude = position.longitude;
        });

        // Get address from coordinates
        final address = await _locationService.getAddressFromCoordinates(
          position.latitude,
          position.longitude,
        );
        
        if (mounted) {
          setState(() {
            _individualAddress = address;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('📍 Location set: ${address ?? "Coordinates saved"}'),
              backgroundColor: AppColors.primaryGreen,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Unable to get location. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error getting location: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingLocation = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primaryGreen, AppColors.primaryOrange],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Header
                  const SizedBox(height: 40),
                  const Icon(
                    Icons.volunteer_activism,
                    size: 80,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 24),
                  const Text(
'Food Rescue - Connect Restaruants with NGOs for Surplus',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Choose your role to get started',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.9),
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 48),

                  // Role Selection Cards
                  Expanded(
                    child: ListView(
                      children: [
                        // Restaurant - Food only
                        _buildRoleCard(
                          role: UserRole.restaurant,
                          icon: Icons.restaurant_menu,
                          title: 'Restaurant',
                          description: 'Share your surplus food with NGOs and communities',
                          features: [
                            'Donate Food items only',
                            'Manage your listings',
                            'Connect with NGOs',
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Individual User - Clothes, Medicines, Other Materials
                        _buildRoleCard(
                          role: UserRole.individual,
                          icon: Icons.person,
                          title: 'Individual User',
                          description: 'Donate clothes, medicines, and other materials',
                          features: [
                            'Donate Clothes',
                            'Donate Medicines',
                            'Donate Other Materials',
                          ],
                          showLocation: true,
                        ),

                        const SizedBox(height: 20),

                        // NGO - Receives all donations
                        _buildRoleCard(
                          role: UserRole.ngo,
                          icon: Icons.volunteer_activism,
                          title: 'NGO',
                          description: 'Receive all types of donations to support your community',
                          features: [
                            'Receive Food donations',
                            'Receive Clothes',
                            'Receive Other Materials',
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Admin
                        _buildRoleCard(
                          role: UserRole.admin,
                          icon: Icons.admin_panel_settings,
                          title: 'Admin',
                          description: 'Monitor and manage the platform',
                          features: [
                            'View platform statistics',
                            'Manage users',
                            'Oversee operations',
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Continue Button
                  CustomButton(
                    text: 'Continue',
                    onPressed: _selectedRole != null ? _continueToLogin : null,
                    isLoading: false,
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard({
    required UserRole role,
    required IconData icon,
    required String title,
    required String description,
    required List<String> features,
    bool showLocation = false,
  }) {
    final isSelected = _selectedRole == role;
    final isIndividualWithLocation = role == UserRole.individual && 
                                     _individualLatitude != null && 
                                     _individualLongitude != null;

    return GestureDetector(
      onTap: () => _selectRoleAndContinue(role),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          border: Border.all(
            color: isSelected ? AppColors.primaryGreen : Colors.white.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primaryGreen.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon and Title
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryGreen.withOpacity(0.1)
                        : Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    size: 32,
                    color: isSelected ? AppColors.primaryGreen : Colors.white,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? AppColors.onSurface : Colors.white,
                        ),
                      ),
                      if (isSelected)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          width: 24,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.primaryGreen,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check_circle,
                    color: AppColors.primaryGreen,
                    size: 28,
                  ),
              ],
            ),

            const SizedBox(height: 12),

            // Description
            Text(
              description,
              style: TextStyle(
                fontSize: 14,
                color: isSelected
                    ? AppColors.onSurface.withOpacity(0.8)
                    : Colors.white.withOpacity(0.8),
                height: 1.4,
              ),
            ),

            const SizedBox(height: 16),

            // Features
            ...features.map((feature) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Icon(
                    Icons.check,
                    size: 16,
                    color: isSelected ? AppColors.primaryGreen : Colors.white.withOpacity(0.7),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    feature,
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected
                          ? AppColors.onSurface.withOpacity(0.7)
                          : Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            )),

            // Location option for Individual users
            if (showLocation) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isIndividualWithLocation 
                      ? AppColors.primaryGreen.withOpacity(0.1)
                      : Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isIndividualWithLocation 
                        ? AppColors.primaryGreen 
                        : Colors.white.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isIndividualWithLocation ? Icons.location_on : Icons.location_off,
                      size: 24,
                      color: isIndividualWithLocation 
                          ? AppColors.primaryGreen 
                          : Colors.white.withOpacity(0.7),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isIndividualWithLocation 
                                ? '📍 Location Set' 
                                : '📍 Add Your Location',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isIndividualWithLocation 
                                  ? AppColors.primaryGreen 
                                  : Colors.white,
                            ),
                          ),
                          if (isIndividualWithLocation && _individualAddress != null)
                            Text(
                              _individualAddress!,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withOpacity(0.8),
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            )
                          else if (isIndividualWithLocation)
                            Text(
                              'Lat: ${_individualLatitude?.toStringAsFixed(4)}, Lng: ${_individualLongitude?.toStringAsFixed(4)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withOpacity(0.8),
                              ),
                            )
                          else
                            Text(
                              'Set your location to find nearby donations',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withOpacity(0.6),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (_isLoadingLocation)
                      const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    else
                      TextButton(
                        onPressed: _getIndividualLocation,
                        style: TextButton.styleFrom(
                          foregroundColor: isIndividualWithLocation 
                              ? AppColors.primaryGreen 
                              : Colors.white,
                          backgroundColor: isIndividualWithLocation 
                              ? Colors.transparent 
                              : AppColors.primaryGreen.withOpacity(0.2),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        ),
                        child: Text(
                          isIndividualWithLocation ? 'Update' : 'Set Location',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _continueToLogin() {
    if (_selectedRole == null) return;

    // Pass location data for Individual users
    final arguments = _selectedRole == UserRole.individual && 
                      _individualLatitude != null && 
                      _individualLongitude != null
        ? {
            'role': _selectedRole,
            'latitude': _individualLatitude,
            'longitude': _individualLongitude,
            'address': _individualAddress,
          }
        : _selectedRole;

    Navigator.of(context).pushNamed(
      '/login',
      arguments: arguments,
    );
  }

  void _selectRoleAndContinue(UserRole role) {
    setState(() => _selectedRole = role);
    // Small delay to show the selection animation
    Future.delayed(const Duration(milliseconds: 300), () {
      // Pass location data for Individual users
      final arguments = role == UserRole.individual && 
                        _individualLatitude != null && 
                        _individualLongitude != null
          ? {
              'role': role,
              'latitude': _individualLatitude,
              'longitude': _individualLongitude,
              'address': _individualAddress,
            }
          : role;

      Navigator.of(context).pushNamed(
        '/login',
        arguments: arguments,
      );
    });
  }
}

