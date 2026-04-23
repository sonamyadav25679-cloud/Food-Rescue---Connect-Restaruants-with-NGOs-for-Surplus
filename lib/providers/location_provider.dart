import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../services/location_service.dart';

class LocationProvider with ChangeNotifier {
  final LocationService _locationService = LocationService();

  Position? _currentPosition;
  String? _currentAddress;
  bool _isLoadingLocation = false;
  bool _isTrackingLocation = false;
  String? _errorMessage;

  Position? get currentPosition => _currentPosition;
  String? get currentAddress => _currentAddress;
  bool get isLoadingLocation => _isLoadingLocation;
  bool get isTrackingLocation => _isTrackingLocation;
  String? get errorMessage => _errorMessage;

  // Get current location
  Future<void> getCurrentLocation() async {
    _isLoadingLocation = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final position = await _locationService.getCurrentPosition();
      if (position != null) {
        _currentPosition = position;
        // Get address from coordinates
        _currentAddress = await _locationService.getAddressFromCoordinates(
          position.latitude,
          position.longitude,
        );
      } else {
        _errorMessage = 'Unable to get location. Please check permissions.';
      }
    } catch (e) {
      _errorMessage = 'Error getting location: $e';
      print('Location error: $e');
    } finally {
      _isLoadingLocation = false;
      notifyListeners();
    }
  }

  // Start location tracking
  Future<void> startLocationTracking() async {
    if (_isTrackingLocation) return;

    _isTrackingLocation = true;
    notifyListeners();

    try {
      await _locationService.startLocationUpdates(
        onPositionUpdate: (Position position) {
          _currentPosition = position;
          // Update address in background
          _locationService.getAddressFromCoordinates(
            position.latitude,
            position.longitude,
          ).then((address) {
            _currentAddress = address;
            notifyListeners();
          });
          notifyListeners();
        },
      );
    } catch (e) {
      _errorMessage = 'Error starting location tracking: $e';
      _isTrackingLocation = false;
      notifyListeners();
    }
  }

  // Stop location tracking
  Future<void> stopLocationTracking() async {
    if (!_isTrackingLocation) return;

    await _locationService.stopLocationUpdates();
    _isTrackingLocation = false;
    notifyListeners();
  }

  // Calculate distance to a point
  double? calculateDistanceTo(double latitude, double longitude) {
    if (_currentPosition == null) return null;

    return _locationService.calculateDistance(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      latitude,
      longitude,
    );
  }

  // Format distance for display
  String formatDistance(double distanceInMeters) {
    return _locationService.formatDistance(distanceInMeters);
  }

  // Check if location permission is granted
  Future<bool> checkLocationPermission() async {
    return await _locationService.checkLocationPermission();
  }

  // Get address from coordinates
  Future<String?> getAddressFromCoordinates(double latitude, double longitude) async {
    return await _locationService.getAddressFromCoordinates(latitude, longitude);
  }

  // Get coordinates from address
  Future<List<Location>?> getCoordinatesFromAddress(String address) async {
    return await _locationService.getCoordinatesFromAddress(address);
  }

  // Check if user is within range of a location
  bool isWithinRange(double targetLat, double targetLng, double maxDistanceInMeters) {
    if (_currentPosition == null) return false;

    return _locationService.isWithinRange(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      targetLat,
      targetLng,
      maxDistanceInMeters,
    );
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    stopLocationTracking();
    super.dispose();
  }
}