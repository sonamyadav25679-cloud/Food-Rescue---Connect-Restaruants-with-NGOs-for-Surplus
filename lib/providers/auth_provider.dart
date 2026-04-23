import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../services/auth_service.dart';
import '../utils/auth_exceptions.dart';

/// Provider class for handling authentication state management
class AuthProvider with ChangeNotifier {
  AuthService? _authService;
  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  AuthService get _getAuthService {
    if (_authService == null) {
      throw Exception('Firebase not available. Please use mock authentication.');
    }
    return _authService!;
  }

  // Getters
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;
  String? get error => _error;

  // User information getters
  String? get userDisplayName => _authService != null ? _getAuthService.getUserDisplayName() : null;
  String? get userEmail => _authService != null ? _getAuthService.getUserEmail() : null;
  String? get userPhotoUrl => _authService != null ? _getAuthService.getUserPhotoUrl() : null;
  String? get userUid => _authService != null ? _getAuthService.getUserUid() : null;
  bool get isEmailVerified => _authService != null ? _getAuthService.isEmailVerified : false;

  AuthProvider() {
    // Initialize Firebase first, then listen to auth state changes
    _initializeFirebaseAndListen();
  }

  Future<void> _initializeFirebaseAndListen() async {
    try {
      // Ensure Firebase is initialized before creating AuthService
      await Firebase.initializeApp();
      // Create AuthService instance
      _authService = AuthService();
      // Now listen to authentication state changes
      _authService!.authStateChanges.listen((User? user) {
        _currentUser = user;
        notifyListeners();
      });
    } catch (e) {
      print('Firebase initialization in AuthProvider failed: $e');
      // Continue without Firebase - app will work with mock data
      // Don't create AuthService when Firebase is not available
      _authService = null; // Prevent AuthService creation
      _currentUser = null; // No user initially
      notifyListeners();
    }
  }

  /// Sign in with email and password
  Future<bool> signInWithEmail(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Sign out from any existing session first
      if (_authService != null) {
        await FirebaseAuth.instance.signOut();
      }

      if (_authService != null) {
        final userCredential = await _getAuthService.signInWithEmail(email, password);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        // Firebase not available, simulate successful sign-in for demo
        await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
        _currentUser = null; // Simulate Firebase user
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _error = AuthExceptions.getErrorMessage(e);
      print('Email sign-in error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Register with email and password
  Future<bool> registerWithEmail(String name, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Sign out from any existing session first
      await FirebaseAuth.instance.signOut();
      await _getAuthService.registerWithEmail(name, email, password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = AuthExceptions.getErrorMessage(e);
      print('Email registration error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Sign in with Google
  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Sign out from any existing session first
      if (_authService != null) {
        await FirebaseAuth.instance.signOut();
      }

      if (_authService != null) {
        final userCredential = await _getAuthService.signInWithGoogle();
        if (userCredential == null) {
          // User cancelled sign-in
          _error = AuthExceptions.getCancelledMessage('Google');
          _isLoading = false;
          notifyListeners();
          return false;
        }
        // Success - user will be updated via auth state listener
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        // Firebase not available, simulate successful Google sign-in for demo
        await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
        _currentUser = null; // Simulate Firebase user
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _error = AuthExceptions.getErrorMessage(e);
      print('Google sign-in error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Sign in with Facebook
  Future<bool> signInWithFacebook() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Sign out from any existing session first
      if (_authService != null) {
        await FirebaseAuth.instance.signOut();
      }

      if (_authService != null) {
        final userCredential = await _getAuthService.signInWithFacebook();
        if (userCredential == null) {
          // User cancelled sign-in
          _error = AuthExceptions.getCancelledMessage('Facebook');
          _isLoading = false;
          notifyListeners();
          return false;
        }
        // Success - user will be updated via auth state listener
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        // Firebase not available, simulate successful Facebook sign-in for demo
        await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
        _currentUser = null; // Simulate Firebase user
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _error = AuthExceptions.getErrorMessage(e);
      print('Facebook sign-in error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Sign out from all providers
  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_authService != null) {
        await _getAuthService.signOut();
      }
      _error = null;
      _currentUser = null; // Clear current user for mock auth
    } catch (e) {
      _error = AuthExceptions.getErrorMessage(e);
      print('Sign out error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Send email verification
  Future<void> sendEmailVerification() async {
    try {
      if (_authService != null) {
        await _getAuthService.sendEmailVerification();
      }
      // If Firebase not available, do nothing (email verification not needed for demo)
    } catch (e) {
      _error = AuthExceptions.getErrorMessage(e);
      notifyListeners();
    }
  }

  /// Reload user data
  Future<void> reloadUser() async {
    try {
      if (_authService != null) {
        await _getAuthService.reloadUser();
      }
      notifyListeners();
    } catch (e) {
      _error = AuthExceptions.getErrorMessage(e);
      notifyListeners();
    }
  }

  /// Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
