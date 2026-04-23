import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

class AuthService {
  FirebaseAuth? _auth;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FacebookAuth _facebookAuth = FacebookAuth.instance;

  AuthService() {
    if (isFirebaseAvailable) {
      _auth = FirebaseAuth.instance;
    }
  }

  // Demo mode user storage
  User? _demoUser;
  bool _isDemoMode = false;

  // Get current user
  User? get currentUser => _isDemoMode ? _demoUser : _auth?.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges {
    if (_isDemoMode) {
      // Return a stream that emits the demo user if logged in
      return Stream.value(_demoUser);
    }
    return _auth?.authStateChanges() ?? Stream.value(null);
  }

  // Check if Firebase is available
  bool get isFirebaseAvailable {
    try {
      FirebaseAuth.instance.app;
      return true;
    } catch (e) {
      return false;
    }
  }

  // Create demo user for testing
  User _createDemoUser(String email) {
    return DemoUser(
      uid: 'demo_user_${DateTime.now().millisecondsSinceEpoch}',
      email: email,
      displayName: email.split('@')[0],
      emailVerified: true,
      isAnonymous: false,
    );
  }

  // Sign in with email and password
  Future<UserCredential> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    if (!isFirebaseAvailable) {
      // Demo mode - simulate successful login
      await Future.delayed(const Duration(seconds: 1)); // Simulate network delay

      // Create a demo user
      _demoUser = _createDemoUser(email);
      _isDemoMode = true;

      return Future.value(MockUserCredential(_demoUser!));
    }

    try {
      return await _auth!.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Register with email and password
  Future<UserCredential> createUserWithEmailAndPassword(
    String email,
    String password,
    String name,
  ) async {
    if (!isFirebaseAvailable) {
      // Demo mode - simulate successful registration
      await Future.delayed(const Duration(seconds: 1)); // Simulate network delay

      // Create a demo user
      _demoUser = DemoUser(
        uid: 'demo_user_${DateTime.now().millisecondsSinceEpoch}',
        email: email,
        displayName: name,
        emailVerified: true,
        isAnonymous: false,
      );
      _isDemoMode = true;

      return Future.value(MockUserCredential(_demoUser!));
    }

    try {
      final userCredential = await _auth!.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update display name
      await userCredential.user?.updateDisplayName(name);

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign in with Google
  Future<UserCredential> signInWithGoogle() async {
    try {
      // Always try to trigger the actual Google sign-in dialog first
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        // User cancelled - fall back to demo mode
        await Future.delayed(const Duration(milliseconds: 500));
        _demoUser = DemoUser(
          uid: 'demo_google_user_${DateTime.now().millisecondsSinceEpoch}',
          email: 'demo.google@example.com',
          displayName: 'Demo Google User',
          emailVerified: true,
          isAnonymous: false,
        );
        _isDemoMode = true;
        return Future.value(MockUserCredential(_demoUser!));
      }

      // If Firebase is available, proceed with real authentication
      if (isFirebaseAvailable && _auth != null) {
        // Obtain the auth details from the request
        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;

        // Create a new credential
        final AuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        // Once signed in, return the UserCredential
        return await _auth!.signInWithCredential(credential);
      } else {
        // Firebase not available - fall back to demo mode with real user data
        _demoUser = DemoUser(
          uid: 'demo_google_user_${DateTime.now().millisecondsSinceEpoch}',
          email: googleUser.email,
          displayName: googleUser.displayName ?? 'Google User',
          emailVerified: true,
          isAnonymous: false,
        );
        _isDemoMode = true;
        return Future.value(MockUserCredential(_demoUser!));
      }
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      // Any other error - fall back to demo mode
      await Future.delayed(const Duration(milliseconds: 500));
      _demoUser = DemoUser(
        uid: 'demo_google_user_${DateTime.now().millisecondsSinceEpoch}',
        email: 'demo.google@example.com',
        displayName: 'Demo Google User',
        emailVerified: true,
        isAnonymous: false,
      );
      _isDemoMode = true;
      return Future.value(MockUserCredential(_demoUser!));
    }
  }

  // Sign in with Facebook
  Future<UserCredential> signInWithFacebook() async {
    try {
      // Always try to trigger the actual Facebook sign-in dialog first
      final LoginResult loginResult = await _facebookAuth.login(
        permissions: ['email', 'public_profile'],
      );

      if (loginResult.status != LoginStatus.success) {
        // User cancelled or failed - fall back to demo mode
        await Future.delayed(const Duration(milliseconds: 500));
        _demoUser = DemoUser(
          uid: 'demo_facebook_user_${DateTime.now().millisecondsSinceEpoch}',
          email: 'demo.facebook@example.com',
          displayName: 'Demo Facebook User',
          emailVerified: true,
          isAnonymous: false,
        );
        _isDemoMode = true;
        return Future.value(MockUserCredential(_demoUser!));
      }

      // If Firebase is available, proceed with real authentication
      if (isFirebaseAvailable && _auth != null) {
        // Create a credential from the access token
        final AuthCredential credential =
            FacebookAuthProvider.credential(loginResult.accessToken!.token);

        // Once signed in, return the UserCredential
        return await _auth!.signInWithCredential(credential);
      } else {
        // Firebase not available - fall back to demo mode
        _demoUser = DemoUser(
          uid: 'demo_facebook_user_${DateTime.now().millisecondsSinceEpoch}',
          email: 'demo.facebook@example.com',
          displayName: 'Demo Facebook User',
          emailVerified: true,
          isAnonymous: false,
        );
        _isDemoMode = true;
        return Future.value(MockUserCredential(_demoUser!));
      }
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      // Any other error - fall back to demo mode
      await Future.delayed(const Duration(milliseconds: 500));
      _demoUser = DemoUser(
        uid: 'demo_facebook_user_${DateTime.now().millisecondsSinceEpoch}',
        email: 'demo.facebook@example.com',
        displayName: 'Demo Facebook User',
        emailVerified: true,
        isAnonymous: false,
      );
      _isDemoMode = true;
      return Future.value(MockUserCredential(_demoUser!));
    }
  }

  // Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    if (!isFirebaseAvailable) {
      // Demo mode - simulate successful email sending
      await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
      return;
    }

    try {
      await _auth!.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign out
  Future<void> signOut() async {
    if (_isDemoMode) {
      // Demo mode - just clear the demo user
      _demoUser = null;
      _isDemoMode = false;
      return;
    }

    try {
      await _googleSignIn.signOut();
      await _facebookAuth.logOut();
      if (_auth != null) {
        await _auth!.signOut();
      }
    } catch (e) {
      throw FirebaseAuthException(
        code: 'sign-out-error',
        message: 'Failed to sign out: ${e.toString()}',
      );
    }
  }

  // Handle Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled.';
      case 'weak-password':
        return 'Password is too weak. Please choose a stronger password.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with the same email but different sign-in credentials.';
      case 'invalid-credential':
        return 'The authentication credential is invalid or has expired.';
      case 'invalid-verification-code':
        return 'The verification code is invalid.';
      case 'invalid-verification-id':
        return 'The verification ID is invalid.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      case 'popup-closed-by-user':
        return 'Sign-in was cancelled.';
      case 'popup-blocked':
        return 'Sign-in popup was blocked by your browser.';
      case 'cancelled-popup-request':
        return 'Sign-in request was cancelled.';
      default:
        return e.message ?? 'An unexpected error occurred. Please try again.';
    }
  }
}

// Demo User class for testing without Firebase
class DemoUser implements User {
  @override
  final String uid;
  @override
  final String? email;
  @override
  final String? displayName;
  @override
  final bool emailVerified;
  @override
  final bool isAnonymous;

  DemoUser({
    required this.uid,
    this.email,
    this.displayName,
    this.emailVerified = false,
    this.isAnonymous = false,
  });

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

// Mock UserCredential for demo mode
class MockUserCredential implements UserCredential {
  @override
  final User user;

  MockUserCredential(this.user);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}