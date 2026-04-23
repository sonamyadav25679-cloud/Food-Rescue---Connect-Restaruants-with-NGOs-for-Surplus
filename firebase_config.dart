import 'package:firebase_core/firebase_core.dart';

class FirebaseConfig {
  static Future<bool> initialize() async {
    try {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: "your-api-key",
          authDomain: "your-project.firebaseapp.com",
          projectId: "your-project-id",
          storageBucket: "your-project.appspot.com",
          messagingSenderId: "123456789",
          appId: "1:123456789:web:abcdef123456",
        ),
      );
      return true;
    } catch (e) {
      print('Firebase initialization failed: $e');
      return false;
    }
  }
}