import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:math';
import '../models/firebase_user.dart';

class FirebaseUserService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _imagePicker = ImagePicker();

  // Expose Firebase Auth instance
  FirebaseAuth get auth => _auth;

  // Get current user stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get current Firebase user
  User? get currentUser => _auth.currentUser;

  // Sign up with email and password
  Future<FirebaseUser?> signUp({
    required String email,
    required String password,
    required String name,
    required UserRole role,
    String? phone,
    String? address,
  }) async {
    try {
      // Create Firebase Auth user
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = userCredential.user!.uid;

      // Create user document in Firestore
      final firebaseUser = FirebaseUser(
        uid: uid,
        name: name,
        email: email,
        role: role,
        phone: phone,
        address: address,
        createdAt: DateTime.now(),
        verified: false,
      );

      await _firestore.collection('users').doc(uid).set(firebaseUser.toFirestore());

      return firebaseUser;
    } catch (e) {
      print('Error signing up: $e');
      rethrow;
    }
  }

  // Sign in with email and password
  Future<FirebaseUser?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = userCredential.user!.uid;

      // Get user data from Firestore
      final userDoc = await _firestore.collection('users').doc(uid).get();
      if (userDoc.exists) {
        return FirebaseUser.fromFirestore(userDoc);
      } else {
        // User exists in Auth but not in Firestore - create basic profile
        final firebaseUser = FirebaseUser.fromAuth(
          uid: uid,
          name: userCredential.user!.displayName ?? 'User',
          email: email,
        );
        await _firestore.collection('users').doc(uid).set(firebaseUser.toFirestore());
        return firebaseUser;
      }
    } catch (e) {
      print('Error signing in: $e');
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Create user profile in Firestore
  Future<void> createUserProfile(FirebaseUser user) async {
    try {
      await _firestore.collection('users').doc(user.uid).set(user.toFirestore());
    } catch (e) {
      print('Error creating user profile: $e');
      rethrow;
    }
  }

  // Get user by ID
  Future<FirebaseUser?> getUserById(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return FirebaseUser.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting user: $e');
      return null;
    }
  }

  // Get all users (admin only)
  Stream<List<FirebaseUser>> getAllUsers() {
    return _firestore.collection('users').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => FirebaseUser.fromFirestore(doc)).toList();
    });
  }

  // Get users by role
  Stream<List<FirebaseUser>> getUsersByRole(UserRole role) {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: role.name)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => FirebaseUser.fromFirestore(doc)).toList();
    });
  }

  // Update user profile
  Future<void> updateProfile({
    required String uid,
    String? name,
    String? phone,
    String? address,
    bool? verified,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name;
      if (phone != null) updates['phone'] = phone;
      if (address != null) updates['address'] = address;
      if (verified != null) updates['verified'] = verified;
      updates['updatedAt'] = Timestamp.now();

      await _firestore.collection('users').doc(uid).update(updates);
    } catch (e) {
      print('Error updating profile: $e');
      rethrow;
    }
  }

  // Update user location
  Future<void> updateLocation({
    required String uid,
    required double latitude,
    required double longitude,
  }) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'latitude': latitude,
        'longitude': longitude,
        'currentLocation': GeoPoint(latitude, longitude),
        'locationUpdatedAt': Timestamp.now(),
      });
    } catch (e) {
      print('Error updating location: $e');
      rethrow;
    }
  }

  // Upload profile image
  Future<String?> uploadProfileImage({
    required String uid,
    required XFile imageFile,
  }) async {
    try {
      // Create reference to Firebase Storage
      final ref = _storage.ref().child('profile_images/$uid.jpg');

      // Upload file
      final uploadTask = await ref.putFile(File(imageFile.path));
      final downloadUrl = await uploadTask.ref.getDownloadURL();

      // Update user document with image URL
      await _firestore.collection('users').doc(uid).update({
        'profileImageUrl': downloadUrl,
        'updatedAt': Timestamp.now(),
      });

      return downloadUrl;
    } catch (e) {
      print('Error uploading profile image: $e');
      return null;
    }
  }

  // Update FCM token
  Future<void> updateFcmToken({
    required String uid,
    required String fcmToken,
  }) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'fcmToken': fcmToken,
        'fcmTokenUpdatedAt': Timestamp.now(),
      });
    } catch (e) {
      print('Error updating FCM token: $e');
      rethrow;
    }
  }

  // Delete user account
  Future<void> deleteAccount(String uid) async {
    try {
      // Delete user document
      await _firestore.collection('users').doc(uid).delete();

      // Delete profile image if exists
      try {
        await _storage.ref().child('profile_images/$uid.jpg').delete();
      } catch (e) {
        // Image might not exist, continue
      }

      // Delete Firebase Auth user
      if (currentUser != null) {
        await currentUser!.delete();
      }
    } catch (e) {
      print('Error deleting account: $e');
      rethrow;
    }
  }

  // Get user statistics (for admin)
  Future<Map<String, int>> getUserStatistics() async {
    try {
      final snapshot = await _firestore.collection('users').get();

      int restaurants = 0;
      int ngos = 0;
      int admins = 0;

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final role = data['role'] as String?;

        switch (role) {
          case 'restaurant':
            restaurants++;
            break;
          case 'ngo':
            ngos++;
            break;
          case 'admin':
            admins++;
            break;
        }
      }

      return {
        'totalUsers': snapshot.docs.length,
        'restaurants': restaurants,
        'ngos': ngos,
        'admins': admins,
      };
    } catch (e) {
      print('Error getting user statistics: $e');
      return {
        'totalUsers': 0,
        'restaurants': 0,
        'ngos': 0,
        'admins': 0,
      };
    }
  }

  // Listen to user changes in real-time
  Stream<FirebaseUser?> getUserStream(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists) {
        return FirebaseUser.fromFirestore(doc);
      }
      return null;
    });
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      print('Error resetting password: $e');
      rethrow;
    }
  }

  // Send email verification
  Future<void> sendEmailVerification() async {
    try {
      await currentUser?.sendEmailVerification();
    } catch (e) {
      print('Error sending email verification: $e');
      rethrow;
    }
  }

  // Get nearby users (for location-based features)
  Future<List<FirebaseUser>> getNearbyUsers({
    required double latitude,
    required double longitude,
    required double radiusKm,
    UserRole? role,
  }) async {
    try {
      // Note: This is a simplified implementation
      // For production, consider using GeoFlutterFire or similar
      Query query = _firestore.collection('users');

      if (role != null) {
        query = query.where('role', isEqualTo: role.name);
      }

      final snapshot = await query.get();
      final users = snapshot.docs.map((doc) => FirebaseUser.fromFirestore(doc)).toList();

      // Filter by distance (simplified - in production use proper geospatial queries)
      return users.where((user) {
        if (user.latitude == null || user.longitude == null) return false;
        final distance = _calculateDistance(
          latitude,
          longitude,
          user.latitude!,
          user.longitude!,
        );
        return distance <= radiusKm;
      }).toList();
    } catch (e) {
      print('Error getting nearby users: $e');
      return [];
    }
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