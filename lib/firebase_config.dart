import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class FirebaseConfig {
  static Future<bool> initialize() async {
    try {
      // Initialize Firebase
      // For mobile platforms, Firebase will auto-detect configuration from:
      // - Android: google-services.json
      // - iOS: GoogleService-Info.plist
      // For web/development, we'll try with default options
      await Firebase.initializeApp();

      // Initialize Firebase Messaging
      await FirebaseMessagingService.initialize();

      print('Firebase initialized successfully');
      return true;
    } catch (e) {
      print('Firebase initialization failed: $e');
      print('App will run with mock data only');
      return false;
    }
  }
}

class FirebaseMessagingService {
  static final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  static Future<void> initialize() async {
    // Request permission
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    print('Firebase Messaging permission: ${settings.authorizationStatus}');

    // Get FCM token
    String? token = await _firebaseMessaging.getToken();
    print('FCM Token: $token');

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Received foreground message: ${message.notification?.title}');
      // Handle foreground message (show local notification, etc.)
    });

    // Handle message opened app
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('Message opened app: ${message.notification?.title}');
      // Navigate to appropriate screen based on message data
    });
  }

  static Future<String?> getFcmToken() async {
    return await _firebaseMessaging.getToken();
  }

  static Future<void> subscribeToTopic(String topic) async {
    await _firebaseMessaging.subscribeToTopic(topic);
  }

  static Future<void> unsubscribeFromTopic(String topic) async {
    await _firebaseMessaging.unsubscribeFromTopic(topic);
  }
}

// Background message handler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Initialize Firebase if needed
  await Firebase.initializeApp();

  print('Handling background message: ${message.messageId}');
  // Handle background message (show notification, etc.)
}

// Firebase options - Replace with your actual Firebase project config
// You can get this from your Firebase project settings > General > Your apps
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    // IMPORTANT: Replace these with your actual Firebase project configuration
    // Get these values from Firebase Console > Project Settings > General > Your apps
    return const FirebaseOptions(
      apiKey: 'YOUR_ACTUAL_API_KEY',
      appId: 'YOUR_ACTUAL_APP_ID',
      messagingSenderId: 'YOUR_ACTUAL_SENDER_ID',
      projectId: 'YOUR_ACTUAL_PROJECT_ID',
      storageBucket: 'YOUR_ACTUAL_STORAGE_BUCKET',
    );
  }
}

// Firestore Security Rules Template
/*
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own profile
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }

    // Admins can read all users
    match /users/{userId} {
      allow read: if request.auth != null &&
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }

    // Restaurants can read/write their own donations
    match /donations/{donationId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null &&
        request.auth.uid == resource.data.restaurantId;
      allow update, delete: if request.auth != null &&
        request.auth.uid == get(/databases/$(database)/documents/donations/$(donationId)).data.restaurantId;
    }

    // NGOs can create requests
    match /requests/{requestId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null &&
        request.auth.uid == resource.data.ngoId;
      allow update: if request.auth != null &&
        (request.auth.uid == get(/databases/$(database)/documents/requests/$(requestId)).data.ngoId ||
         request.auth.uid == get(/databases/$(database)/documents/requests/$(requestId)).data.restaurantId);
    }

    // Users can read/write their own notifications
    match /notifications/{notificationId} {
      allow read, write: if request.auth != null &&
        request.auth.uid == resource.data.userId;
    }

    // Admins can read everything
    match /{document=**} {
      allow read, write: if request.auth != null &&
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
  }
}
*/

// Storage Security Rules Template
/*
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Profile images
    match /profile_images/{userId}/{allPaths=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }

    // Donation images
    match /donation_images/{restaurantId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == restaurantId;
    }

    // Admin can access everything
    match /{allPaths=**} {
      allow read, write: if request.auth != null &&
        firestore.exists(/databases/(default)/documents/users/$(request.auth.uid)) &&
        firestore.get(/databases/(default)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
  }
}
*/