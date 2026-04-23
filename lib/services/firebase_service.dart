import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Service class for Firebase initialization and basic operations
class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Initialize Firebase
  static Future<void> initializeFirebase() async {
    await Firebase.initializeApp();
  }

  /// Get Firebase Auth instance
  static FirebaseAuth get auth => _auth;

  /// Get Firestore instance
  static FirebaseFirestore get firestore => _firestore;

  /// Get current user
  static User? get currentUser => _auth.currentUser;

  /// Check if user is authenticated
  static bool get isAuthenticated => _auth.currentUser != null;

  /// Sign out from Firebase Auth
  static Future<void> signOut() async {
    await _auth.signOut();
  }
}