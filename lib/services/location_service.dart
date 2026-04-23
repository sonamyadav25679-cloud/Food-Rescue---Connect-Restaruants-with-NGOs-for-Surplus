import 'dart:async';
import 'dart:math';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

class LocationService {
  FirebaseFirestore? _firestore;
  StreamSubscription<Position>? _positionStream;
  bool _isTracking = false;

  LocationService() {
    // Try to initialize Firestore, but don't fail if it's not available
    try {
      _firestore = FirebaseFirestore.instance;
    } catch (e) {
      print('Firebase not available in LocationService: $e');
      _firestore = null;
    }
  }

  // Request location permissions
  Future<bool> requestPermission() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return false;
      }

      return true;
    } catch (e) {
      print('Error requesting location permission: $e');
      return false;
    }
  }

  // Get current position
  Future<Position?> getCurrentPosition() async {
    try {
      final hasPermission = await requestPermission();
      if (!hasPermission) return null;

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      print('Error getting current position: $e');
      return null;
    }
  }

  // Start live location updates
  Future<void> startLiveUpdates(String userId) async {
    if (_isTracking) return;

    try {
      final hasPermission = await requestPermission();
      if (!hasPermission) return;

      _isTracking = true;

      // Start listening to position changes
      _positionStream = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10, // Update every 10 meters
        ),
      ).listen((Position position) async {
        await _updateLocationInFirestore(userId, position);
      });

      // Also update immediately with current position
      final currentPosition = await getCurrentPosition();
      if (currentPosition != null) {
        await _updateLocationInFirestore(userId, currentPosition);
      }

    } catch (e) {
      print('Error starting live updates: $e');
      _isTracking = false;
    }
  }

  // Stop live location updates
  void stopLiveUpdates() {
    _positionStream?.cancel();
    _positionStream = null;
    _isTracking = false;
  }

  // Update location in Firestore
  Future<void> _updateLocationInFirestore(String userId, Position position) async {
    if (_firestore == null) {
      print('Firebase not available, skipping location update');
      return;
    }

    try {
      await _firestore!.collection('users').doc(userId).update({
        'location': {
          'latitude': position.latitude,
          'longitude': position.longitude,
          'timestamp': FieldValue.serverTimestamp(),
        },
        'lastLocationUpdate': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating location in Firestore: $e');
    }
  }

  // Get user location from Firestore
  Future<Map<String, dynamic>?> getUserLocation(String userId) async {
    if (_firestore == null) {
      print('Firebase not available, cannot get user location');
      return null;
    }

    try {
      final doc = await _firestore!.collection('users').doc(userId).get();
      if (doc.exists && doc.data() != null) {
        return doc.data()!['location'] as Map<String, dynamic>?;
      }
      return null;
    } catch (e) {
      print('Error getting user location: $e');
      return null;
    }
  }

  // Stream of all users' locations (for map markers)
  Stream<List<Map<String, dynamic>>> getAllUsersLocations() {
    // Always try to get real current location first, then add mock data
    return Stream.fromFuture(_getCurrentLocationWithMockData());
  }

  Future<List<Map<String, dynamic>>> _getCurrentLocationWithMockData() async {
    final locations = <Map<String, dynamic>>[];

    // First, try to get current user's real location
    try {
      final currentPosition = await getCurrentPosition();
      if (currentPosition != null) {
        // Add current user location
        locations.add({
          'userId': 'current_user',
          'name': 'You (Current Location)',
          'role': 'current_user',
          'contactInfo': 'Your current location',
          'latitude': currentPosition.latitude,
          'longitude': currentPosition.longitude,
          'timestamp': DateTime.now(),
          'isRealLocation': true,
        });
        print('✅ Added real current location: ${currentPosition.latitude}, ${currentPosition.longitude}');
      } else {
        print('❌ Could not get current GPS position');
      }
    } catch (e) {
      print('❌ Error getting current location: $e');
    }

    // Try Firebase data if available
    if (_firestore != null) {
      try {
        final snapshot = await _firestore!.collection('users').get();
        final firebaseLocations = snapshot.docs
            .map((doc) {
              try {
                final data = doc.data();
                if (data == null) return null;

                final location = data['location'];
                if (location == null ||
                    location['latitude'] == null ||
                    location['longitude'] == null) {
                  return null;
                }

                // Ensure latitude and longitude are numbers
                final latitude = location['latitude'];
                final longitude = location['longitude'];

                if (latitude is! num || longitude is! num) {
                  return null;
                }

                return {
                  'userId': doc.id,
                  'name': data['name'] is String ? data['name'] : 'Unknown',
                  'role': data['role'] is String ? data['role'] : 'user',
                  'contactInfo': data['contactInfo'] is String ? data['contactInfo'] : '',
                  'latitude': latitude.toDouble(),
                  'longitude': longitude.toDouble(),
                  'timestamp': location['timestamp'],
                  'isRealLocation': true,
                };
              } catch (e) {
                print('Error parsing user location data for ${doc.id}: $e');
                return null;
              }
            })
            .where((location) => location != null)
            .cast<Map<String, dynamic>>()
            .toList();

        locations.addAll(firebaseLocations);
        print('✅ Added ${firebaseLocations.length} Firebase locations');
      } catch (e) {
        print('❌ Error getting Firebase locations: $e');
      }
    } else {
      print('ℹ️ Firebase not available, using GPS + mock data only');
    }

    // Always add mock data for demonstration
    final mockLocations = _getMockUserLocations().map((location) => {
      ...location,
      'isRealLocation': false,
      'name': '${location['name']} (Demo)',
    }).toList();
    locations.addAll(mockLocations);
    print('✅ Added ${mockLocations.length} mock locations');

    print('📍 Total locations for map: ${locations.length}');
    return locations;
  }

  // Get mock user locations for demo
  List<Map<String, dynamic>> _getMockUserLocations() {
    return [
      {
        'userId': 'rest001',
        'name': 'Green Spoon Restaurant',
        'role': 'restaurant',
        'contactInfo': '+91 9876543210',
        'latitude': 28.6327,
        'longitude': 77.2195,
        'timestamp': DateTime.now(),
      },
      {
        'userId': 'ngo001',
        'name': 'Helping Hands NGO',
        'role': 'ngo',
        'contactInfo': '+91 9876543211',
        'latitude': 28.6517,
        'longitude': 77.1921,
        'timestamp': DateTime.now(),
      },
      {
        'userId': 'rest002',
        'name': 'Spicy Bites',
        'role': 'restaurant',
        'contactInfo': '+91 9876543213',
        'latitude': 28.6476,
        'longitude': 77.1235,
        'timestamp': DateTime.now(),
      },
      {
        'userId': 'rest003',
        'name': 'Fresh Foods',
        'role': 'restaurant',
        'contactInfo': '+91 9876543214',
        'latitude': 28.5700,
        'longitude': 77.2432,
        'timestamp': DateTime.now(),
      },
      {
        'userId': 'ngo002',
        'name': 'Food for All',
        'role': 'ngo',
        'contactInfo': '+91 9876543217',
        'latitude': 28.7325,
        'longitude': 77.1198,
        'timestamp': DateTime.now(),
      },
    ];
  }

  // Calculate distance between two points (in kilometers)
  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // Earth's radius in kilometers

    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLon = _degreesToRadians(lon2 - lon1);

    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) * cos(_degreesToRadians(lat2)) *
        sin(dLon / 2) * sin(dLon / 2);

    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }

  // Open Google Maps for directions
  Future<void> openDirections(double destinationLat, double destinationLng, {double? currentLat, double? currentLng}) async {
    try {
      String url;

      if (currentLat != null && currentLng != null) {
        // Use current location as origin
        url = 'https://www.google.com/maps/dir/$currentLat,$currentLng/$destinationLat,$destinationLng';
      } else {
        // Just show destination
        url = 'https://www.google.com/maps/search/?api=1&query=$destinationLat,$destinationLng';
      }

      final Uri uri = Uri.parse(url);

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        // Fallback to geo URI
        final geoUrl = 'geo:$destinationLat,$destinationLng';
        final geoUri = Uri.parse(geoUrl);
        if (await canLaunchUrl(geoUri)) {
          await launchUrl(geoUri);
        } else {
          throw 'Could not launch maps';
        }
      }
    } catch (e) {
      print('Error opening directions: $e');
      throw e;
    }
  }

  // Check if location services are enabled
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  // Get location settings status
  bool get isTracking => _isTracking;

  // Legacy methods for backward compatibility

  // Start location updates with callback (legacy method)
  Future<void> startLocationUpdates({required Function(Position) onPositionUpdate}) async {
    if (_isTracking) return;

    try {
      final hasPermission = await requestPermission();
      if (!hasPermission) return;

      _isTracking = true;

      // Start listening to position changes
      _positionStream = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      ).listen(onPositionUpdate);

      // Also call immediately with current position
      final currentPosition = await getCurrentPosition();
      if (currentPosition != null) {
        onPositionUpdate(currentPosition);
      }

    } catch (e) {
      print('Error starting location updates: $e');
      _isTracking = false;
    }
  }

  // Stop location updates (legacy method)
  Future<void> stopLocationUpdates() async {
    stopLiveUpdates();
  }

  // Get address from coordinates
  Future<String?> getAddressFromCoordinates(double latitude, double longitude) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final addressParts = <String>[];

        if (place.street != null && place.street!.isNotEmpty) {
          addressParts.add(place.street!);
        }
        if (place.locality != null && place.locality!.isNotEmpty) {
          addressParts.add(place.locality!);
        }
        if (place.administrativeArea != null && place.administrativeArea!.isNotEmpty) {
          addressParts.add(place.administrativeArea!);
        }
        if (place.country != null && place.country!.isNotEmpty) {
          addressParts.add(place.country!);
        }

        return addressParts.isNotEmpty ? addressParts.join(', ') : 'Unknown location';
      }
      return 'Unknown location';
    } catch (e) {
      print('Error getting address from coordinates: $e');
      return 'Unable to get address';
    }
  }

  // Get coordinates from address
  Future<List<Location>?> getCoordinatesFromAddress(String address) async {
    try {
      return await locationFromAddress(address);
    } catch (e) {
      print('Error getting coordinates from address: $e');
      return null;
    }
  }

  // Format distance for display
  String formatDistance(double distanceInMeters) {
    if (distanceInMeters < 1000) {
      return '${distanceInMeters.round()} m';
    } else {
      final distanceInKm = distanceInMeters / 1000;
      return '${distanceInKm.toStringAsFixed(1)} km';
    }
  }

  // Check location permission (legacy method)
  Future<bool> checkLocationPermission() async {
    return await requestPermission();
  }

  // Check if within range
  bool isWithinRange(double lat1, double lon1, double lat2, double lon2, double maxDistanceInMeters) {
    final distance = calculateDistance(lat1, lon1, lat2, lon2) * 1000; // Convert to meters
    return distance <= maxDistanceInMeters;
  }

  // Clean up
  void dispose() {
    stopLiveUpdates();
  }
}