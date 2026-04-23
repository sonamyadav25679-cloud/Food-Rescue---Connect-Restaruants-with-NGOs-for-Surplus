import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../../models/user.dart';
import '../../providers/user_provider.dart';
import '../../providers/location_provider.dart';
import '../../services/location_service.dart';
import '../../utils/constants.dart';

class LiveMapScreen extends StatefulWidget {
  const LiveMapScreen({super.key});

  @override
  State<LiveMapScreen> createState() => _LiveMapScreenState();
}

class _LiveMapScreenState extends State<LiveMapScreen> {
  final LocationService _locationService = LocationService();
  final MapController _mapController = MapController();

  // Map state
  Position? _currentPosition;
  bool _isLoading = true;
  bool _liveUpdatesEnabled = true;
  StreamSubscription<List<Map<String, dynamic>>>? _usersSubscription;

  // Demo markers for restaurants and NGOs
  final List<Marker> _demoMarkers = [
    // Restaurants
    Marker(
      point: LatLng(28.6139, 77.2090), // Delhi center
      child: const Icon(
        Icons.restaurant,
        color: Colors.green,
        size: 30,
      ),
    ),
    Marker(
      point: LatLng(28.6327, 77.2194), // Restaurant 1
      child: const Icon(
        Icons.restaurant,
        color: Colors.green,
        size: 30,
      ),
    ),
    Marker(
      point: LatLng(28.6517, 77.2311), // Restaurant 2
      child: const Icon(
        Icons.restaurant,
        color: Colors.green,
        size: 30,
      ),
    ),
    // NGOs
    Marker(
      point: LatLng(28.6476, 77.2167), // NGO 1
      child: const Icon(
        Icons.volunteer_activism,
        color: Colors.blue,
        size: 30,
      ),
    ),
    Marker(
      point: LatLng(28.5823, 77.1954), // NGO 2
      child: const Icon(
        Icons.volunteer_activism,
        color: Colors.blue,
        size: 30,
      ),
    ),
  ];

  // Default location (Delhi, India)
  static const LatLng _defaultLocation = LatLng(28.6139, 77.2090);

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  @override
  void dispose() {
    _usersSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initializeMap() async {
    setState(() => _isLoading = true);

    try {
      // Check if location services are enabled
      final isLocationEnabled = await _locationService.isLocationServiceEnabled();
      if (!isLocationEnabled) {
        if (mounted) {
          _showLocationServicesDialog();
        }
        return;
      }

      // Get current location
      _currentPosition = await _locationService.getCurrentPosition();

      if (_currentPosition != null) {
        print('✅ Got current GPS position: ${_currentPosition!.latitude}, ${_currentPosition!.longitude}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('📍 GPS location found: ${_currentPosition!.latitude.toStringAsFixed(4)}, ${_currentPosition!.longitude.toStringAsFixed(4)}'),
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        print('❌ Could not get GPS position');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⚠️ Could not get GPS location. Using default location. Please check permissions.'),
            duration: Duration(seconds: 4),
          ),
        );
      }

      // Start live updates for current user (will work even without Firebase)
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      if (userProvider.currentUser != null) {
        await _locationService.startLiveUpdates(userProvider.currentUser!.uid);
      }

      // Start listening to all users' locations (includes GPS + mock data)
      _startListeningToUsersLocations();

      // Center map on current position
      if (_currentPosition != null) {
        _mapController.move(
          LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          15.0,
        );
      }

    } catch (e) {
      print('❌ Error initializing map: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error initializing map: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _startListeningToUsersLocations() {
    _usersSubscription = _locationService.getAllUsersLocations().listen(
      (users) {
        // Update markers if needed
        setState(() {});
      },
      onError: (error) {
        print('Error listening to users locations: $error');
      },
    );
  }

  void _centerOnCurrentLocation() async {
    // Check if location services are enabled
    final isLocationEnabled = await _locationService.isLocationServiceEnabled();
    if (!isLocationEnabled) {
      _showLocationServicesDialog();
      return;
    }

    if (_currentPosition != null) {
      _mapController.move(
        LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
        15.0,
      );
    } else {
      // Try to get current location
      final position = await _locationService.getCurrentPosition();
      if (position != null) {
        setState(() => _currentPosition = position);
        _mapController.move(
          LatLng(position.latitude, position.longitude),
          15.0,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to get current location. Please check permissions.')),
        );
      }
    }
  }

  void _toggleLiveUpdates() {
    setState(() {
      _liveUpdatesEnabled = !_liveUpdatesEnabled;
    });

    if (_liveUpdatesEnabled) {
      // Restart listening to users locations
      _startListeningToUsersLocations();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Live updates enabled')),
      );
    } else {
      // Stop listening
      _usersSubscription?.cancel();
      _usersSubscription = null;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Live updates disabled')),
      );
    }
  }

  void _showLocationServicesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location Services Disabled'),
        content: const Text(
          'Location services are required to show your current location on the map. '
          'Please enable location services and try again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              // Try to open location settings
              await _initializeMap();
            },
            child: const Text('Enable Location'),
          ),
        ],
      ),
    );
  }

  List<Marker> _getAllMarkers() {
    final markers = <Marker>[];

    // Add demo markers
    markers.addAll(_demoMarkers);

    // Add current user marker
    if (_currentPosition != null) {
      markers.add(
        Marker(
          point: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.red, width: 2),
            ),
            child: const Icon(
              Icons.person_pin_circle,
              color: Colors.red,
              size: 30,
            ),
          ),
        ),
      );
    }

    return markers;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Map'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_liveUpdatesEnabled ? Icons.location_on : Icons.location_off),
            onPressed: _toggleLiveUpdates,
            tooltip: _liveUpdatesEnabled ? 'Disable live updates' : 'Enable live updates',
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              center: _currentPosition != null
                  ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
                  : _defaultLocation,
              zoom: 13.0,
              maxZoom: 18.0,
              minZoom: 3.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    userAgentPackageName: 'com.resqnet.app',
              ),
              MarkerLayer(
                markers: _getAllMarkers(),
              ),
            ],
          ),

          // Loading indicator
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),

          // Control buttons
          Positioned(
            bottom: 16,
            right: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Center on current location
                FloatingActionButton(
                  heroTag: 'center_location_btn',
                  onPressed: _centerOnCurrentLocation,
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white,
                  child: const Icon(Icons.my_location),
                  tooltip: 'Center on my location',
                ),
                const SizedBox(height: 8),

                // Zoom in
                FloatingActionButton(
                  heroTag: 'zoom_in_btn',
                  onPressed: () {
                    final currentZoom = _mapController.zoom;
                    if (currentZoom < 18.0) {
                      _mapController.move(_mapController.center, currentZoom + 1);
                    }
                  },
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primaryGreen,
                  child: const Icon(Icons.add),
                  tooltip: 'Zoom in',
                ),
                const SizedBox(height: 8),

                // Zoom out
                FloatingActionButton(
                  heroTag: 'zoom_out_btn',
                  onPressed: () {
                    final currentZoom = _mapController.zoom;
                    if (currentZoom > 3.0) {
                      _mapController.move(_mapController.center, currentZoom - 1);
                    }
                  },
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primaryGreen,
                  child: const Icon(Icons.remove),
                  tooltip: 'Zoom out',
                ),
              ],
            ),
          ),

          // Live updates indicator
          if (_liveUpdatesEnabled)
            Positioned(
              top: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.circle,
                      color: Colors.white,
                      size: 8,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Live',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Current location info card
          if (_currentPosition != null)
            Positioned(
              top: 16,
              left: 16,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Location',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_currentPosition!.latitude.toStringAsFixed(6)}, ${_currentPosition!.longitude.toStringAsFixed(6)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}