import 'package:firebase_auth/firebase_auth.dart';

/// Utility class to handle Firebase Auth exceptions and convert them to user-friendly messages
class AuthExceptions {
  /// Map Firebase Auth exceptions to user-friendly error messages
  static String getErrorMessage(dynamic error) {
    // Handle FirebaseAuthException
    if (error is FirebaseAuthException) {
      final String code = error.code;
      final String? message = error.message;
      
      switch (code) {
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
          return 'This sign-in method is not enabled. Please check Firebase configuration.';
        case 'weak-password':
          return 'Password is too weak. Please choose a stronger password.';
        case 'account-exists-with-different-credential':
          return 'An account already exists with the same email but different sign-in credentials. Try signing in with the provider you used to create the account.';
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
          return 'Authentication failed: ${message ?? 'Unknown error'}';
      }
    }

    // Handle MissingPluginException (Firebase plugins not configured)
    if (error.toString().contains('MissingPluginException') ||
        error.toString().contains('No implementation found')) {
      return 'Firebase is not properly configured. Please check your setup and try again.';
    }

    // Handle other types of errors
    if (error is String) {
      return error;
    }

    // Handle specific error types
    if (error.toString().contains('network') || error.toString().contains('Network')) {
      return 'Network connection failed. Please check your internet and try again.';
    }

    if (error.toString().contains('cancelled') || error.toString().contains('cancel')) {
      return 'Sign-in was cancelled.';
    }

    return 'Authentication failed. Please try again or check your configuration.';
  }

  /// Get specific message for account exists with different credential
  static String getAccountExistsMessage(String email, String provider) {
    return 'An account already exists with $email using a different sign-in method. '
        'Please sign in with $provider first, then link your accounts in settings.';
  }

  /// Get message for cancelled sign-in
  static String getCancelledMessage(String provider) {
    return '$provider sign-in was cancelled.';
  }

  /// Get message for network failure
  static String getNetworkErrorMessage() {
    return 'Network connection failed. Please check your internet connection and try again.';
  }
}
