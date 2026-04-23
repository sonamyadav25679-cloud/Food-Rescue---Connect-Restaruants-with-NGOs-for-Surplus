import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:math';
import '../models/firebase_donation.dart';
import '../models/firebase_user.dart';

class FirebaseDonationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _imagePicker = ImagePicker();

  // Add donation (alias for createDonation for compatibility)
  Future<FirebaseDonation> addDonation({
    required String restaurantId,
    required String title,
    required String description,
    required int quantity,
    required String foodType,
    required DateTime pickupTimeStart,
    required DateTime pickupTimeEnd,
    required String address,
    double? latitude,
    double? longitude,
    List<XFile>? images,
  }) async {
    return createDonation(
      restaurantId: restaurantId,
      title: title,
      description: description,
      quantity: quantity,
      foodType: foodType,
      pickupTimeStart: pickupTimeStart,
      pickupTimeEnd: pickupTimeEnd,
      address: address,
      latitude: latitude,
      longitude: longitude,
      images: images,
    );
  }

  // Update donation location
  Future<void> updateDonationLocation({
    required String donationId,
    required double latitude,
    required double longitude,
  }) async {
    try {
      await _firestore.collection('donations').doc(donationId).update({
        'latitude': latitude,
        'longitude': longitude,
        'location': GeoPoint(latitude, longitude),
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      print('Error updating donation location: $e');
      rethrow;
    }
  }

  // Create new donation
  Future<FirebaseDonation> createDonation({
    required String restaurantId,
    required String title,
    required String description,
    required int quantity,
    required String foodType,
    required DateTime pickupTimeStart,
    required DateTime pickupTimeEnd,
    required String address,
    double? latitude,
    double? longitude,
    List<XFile>? images,
  }) async {
    try {
      // Upload images if provided
      List<String> imageUrls = [];
      if (images != null && images.isNotEmpty) {
        imageUrls = await _uploadDonationImages(restaurantId, images);
      }

      // Create donation document
      final donationId = _firestore.collection('donations').doc().id;

      final donation = FirebaseDonation(
        id: donationId,
        restaurantId: restaurantId,
        title: title,
        description: description,
        quantity: quantity,
        foodType: foodType,
        status: DonationStatus.available,
        imageUrls: imageUrls,
        pickupTimeStart: pickupTimeStart,
        pickupTimeEnd: pickupTimeEnd,
        address: address,
        latitude: latitude,
        longitude: longitude,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('donations').doc(donationId).set(donation.toFirestore());

      return donation;
    } catch (e) {
      print('Error creating donation: $e');
      rethrow;
    }
  }

  // Update donation
  Future<void> updateDonation({
    required String donationId,
    String? title,
    String? description,
    int? quantity,
    String? foodType,
    DateTime? pickupTimeStart,
    DateTime? pickupTimeEnd,
    String? address,
    double? latitude,
    double? longitude,
    List<XFile>? newImages,
  }) async {
    try {
      final updates = <String, dynamic>{};

      if (title != null) updates['title'] = title;
      if (description != null) updates['description'] = description;
      if (quantity != null) updates['quantity'] = quantity;
      if (foodType != null) updates['foodType'] = foodType;
      if (pickupTimeStart != null) updates['pickupTimeStart'] = Timestamp.fromDate(pickupTimeStart);
      if (pickupTimeEnd != null) updates['pickupTimeEnd'] = Timestamp.fromDate(pickupTimeEnd);
      if (address != null) updates['address'] = address;
      if (latitude != null) updates['latitude'] = latitude;
      if (longitude != null) updates['longitude'] = longitude;

      // Upload new images if provided
      if (newImages != null && newImages.isNotEmpty) {
        final donation = await getDonationById(donationId);
        if (donation != null) {
          final newImageUrls = await _uploadDonationImages(donation.restaurantId, newImages);
          updates['imageUrls'] = [...donation.imageUrls, ...newImageUrls];
        }
      }

      updates['updatedAt'] = Timestamp.now();

      await _firestore.collection('donations').doc(donationId).update(updates);
    } catch (e) {
      print('Error updating donation: $e');
      rethrow;
    }
  }

  // Update donation status
  Future<void> updateDonationStatus({
    required String donationId,
    required DonationStatus status,
  }) async {
    try {
      await _firestore.collection('donations').doc(donationId).update({
        'status': status.name,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      print('Error updating donation status: $e');
      rethrow;
    }
  }

  // Get donation by ID
  Future<FirebaseDonation?> getDonationById(String donationId) async {
    try {
      final doc = await _firestore.collection('donations').doc(donationId).get();
      if (doc.exists) {
        return FirebaseDonation.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting donation: $e');
      return null;
    }
  }

  // Get donations by restaurant
  Stream<List<FirebaseDonation>> getDonationsByRestaurant(String restaurantId) {
    return _firestore
        .collection('donations')
        .where('restaurantId', isEqualTo: restaurantId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => FirebaseDonation.fromFirestore(doc)).toList();
    });
  }

  // Get available donations
  Stream<List<FirebaseDonation>> getAvailableDonations() {
    return _firestore
        .collection('donations')
        .where('status', isEqualTo: DonationStatus.available.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => FirebaseDonation.fromFirestore(doc)).toList();
    });
  }

  // Get all donations (admin)
  Stream<List<FirebaseDonation>> getAllDonations() {
    return _firestore
        .collection('donations')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => FirebaseDonation.fromFirestore(doc)).toList();
    });
  }

  // Get nearby donations
  Future<List<FirebaseDonation>> getNearbyDonations({
    required double latitude,
    required double longitude,
    required double radiusKm,
    int limit = 50,
  }) async {
    try {
      // Get all available donations (simplified - in production use geospatial queries)
      final snapshot = await _firestore
          .collection('donations')
          .where('status', isEqualTo: DonationStatus.available.name)
          .get();

      final donations = snapshot.docs.map((doc) => FirebaseDonation.fromFirestore(doc)).toList();

      // Filter by distance and limit
      final nearbyDonations = donations.where((donation) {
        if (!donation.hasLocation) return false;
        final distance = _calculateDistance(
          latitude,
          longitude,
          donation.lat,
          donation.lng,
        );
        return distance <= radiusKm;
      }).toList();

      // Sort by distance
      nearbyDonations.sort((a, b) {
        final distA = _calculateDistance(latitude, longitude, a.lat, a.lng);
        final distB = _calculateDistance(latitude, longitude, b.lat, b.lng);
        return distA.compareTo(distB);
      });

      return nearbyDonations.take(limit).toList();
    } catch (e) {
      print('Error getting nearby donations: $e');
      return [];
    }
  }

  // Search donations
  Future<List<FirebaseDonation>> searchDonations({
    String? query,
    String? foodType,
    double? maxDistance,
    double? userLat,
    double? userLng,
    int limit = 50,
  }) async {
    try {
      Query queryRef = _firestore.collection('donations');

      // Filter by status
      queryRef = queryRef.where('status', isEqualTo: DonationStatus.available.name);

      // Filter by food type if specified
      if (foodType != null && foodType != 'All') {
        queryRef = queryRef.where('foodType', isEqualTo: foodType);
      }

      final snapshot = await queryRef.get();
      var donations = snapshot.docs.map((doc) => FirebaseDonation.fromFirestore(doc)).toList();

      // Filter by search query
      if (query != null && query.isNotEmpty) {
        final lowerQuery = query.toLowerCase();
        donations = donations.where((donation) {
          return donation.title.toLowerCase().contains(lowerQuery) ||
                 donation.description.toLowerCase().contains(lowerQuery) ||
                 donation.address.toLowerCase().contains(lowerQuery);
        }).toList();
      }

      // Filter by distance if specified
      if (maxDistance != null && userLat != null && userLng != null) {
        donations = donations.where((donation) {
          if (!donation.hasLocation) return false;
          final distance = _calculateDistance(userLat, userLng, donation.lat, donation.lng);
          return distance <= maxDistance;
        }).toList();
      }

      return donations.take(limit).toList();
    } catch (e) {
      print('Error searching donations: $e');
      return [];
    }
  }

  // Delete donation
  Future<void> deleteDonation(String donationId) async {
    try {
      // Get donation to delete images
      final donation = await getDonationById(donationId);
      if (donation != null) {
        // Delete images from storage
        for (final imageUrl in donation.imageUrls) {
          try {
            final ref = _storage.refFromURL(imageUrl);
            await ref.delete();
          } catch (e) {
            print('Error deleting image: $e');
          }
        }
      }

      // Delete document
      await _firestore.collection('donations').doc(donationId).delete();
    } catch (e) {
      print('Error deleting donation: $e');
      rethrow;
    }
  }

  // Upload donation images
  Future<List<String>> _uploadDonationImages(String restaurantId, List<XFile> images) async {
    final List<String> imageUrls = [];

    for (int i = 0; i < images.length; i++) {
      try {
        final imageFile = images[i];
        final fileName = '${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
        final ref = _storage.ref().child('donation_images/$restaurantId/$fileName');

        final uploadTask = await ref.putFile(File(imageFile.path));
        final downloadUrl = await uploadTask.ref.getDownloadURL();

        imageUrls.add(downloadUrl);
      } catch (e) {
        print('Error uploading image $i: $e');
      }
    }

    return imageUrls;
  }

  // Get donation statistics
  Future<Map<String, dynamic>> getDonationStatistics() async {
    try {
      final snapshot = await _firestore.collection('donations').get();

      int total = snapshot.docs.length;
      int available = 0;
      int pending = 0;
      int collected = 0;
      int completed = 0;

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final status = data['status'] as String?;

        switch (status) {
          case 'available':
            available++;
            break;
          case 'pending':
            pending++;
            break;
          case 'collected':
            collected++;
            break;
          case 'completed':
            completed++;
            break;
        }
      }

      return {
        'total': total,
        'available': available,
        'pending': pending,
        'collected': collected,
        'completed': completed,
      };
    } catch (e) {
      print('Error getting donation statistics: $e');
      return {
        'total': 0,
        'available': 0,
        'pending': 0,
        'collected': 0,
        'completed': 0,
      };
    }
  }

  // Listen to donation changes in real-time
  Stream<FirebaseDonation?> getDonationStream(String donationId) {
    return _firestore.collection('donations').doc(donationId).snapshots().map((doc) {
      if (doc.exists) {
        return FirebaseDonation.fromFirestore(doc);
      }
      return null;
    });
  }

  // Calculate distance between two points (Haversine formula)
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // Earth's radius in kilometers

    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLon = _degreesToRadians(lon2 - lon1);

    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) * cos(_degreesToRadians(lat2)) *
        sin(dLon / 2) * sin(dLon / 2);

    final double c = 2 * atan2(sqrt(1 - a), sqrt(a));

    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }
}