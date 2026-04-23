import 'package:flutter/material.dart';
import '../models/user.dart' as user_model;
import '../services/api_service.dart';
import '../services/mock_service.dart';
import '../services/firebase_user_service.dart';
import '../models/firebase_user.dart' as firebase_model;
import 'firebase_notification_provider.dart';

class UserProvider with ChangeNotifier {
  user_model.User? _currentUser;
  final ApiService _apiService = ApiService();
  final MockService _mockService = MockService();
  FirebaseUserService? _firebaseService;

  bool _useFirebase = false;

  user_model.User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  // Set whether to use Firebase or mock data
  void setUseFirebase(bool useFirebase) {
    _useFirebase = useFirebase;
    // Create Firebase service only when Firebase is available
    if (useFirebase && _firebaseService == null) {
      try {
        _firebaseService = FirebaseUserService();
      } catch (e) {
        print('Failed to create FirebaseUserService: $e');
        _firebaseService = null;
      }
    }
  }

  Future<bool> login(String email, String password, user_model.UserRole role) async {
    _currentUser = _mockService.login(email, password, role);
    if (_currentUser != null) {
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> register(String name, String email, String password, user_model.UserRole role) async {
    _currentUser = _mockService.register(name, email, password, role);
    if (_currentUser != null) {
      // Initialize notifications for new users
      try {
        final notificationProvider = FirebaseNotificationProvider();
        await notificationProvider.initializeForUser(_currentUser!.uid);
      } catch (e) {
        print('Error initializing notifications for new user: $e');
      }
      notifyListeners();
      return true;
    }
    return false;
  }

  void logout() {
    if (_useFirebase && _firebaseService != null) {
      _firebaseService!.signOut();
    }
    _currentUser = null;
    notifyListeners();
  }

  void updateProfile(user_model.User updatedUser) {
    _currentUser = updatedUser;
    notifyListeners();
  }
}
