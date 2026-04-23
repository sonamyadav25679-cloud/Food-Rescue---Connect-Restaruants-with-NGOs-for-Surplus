# FoodRescue Auth - Flutter + Firebase Authentication App

A complete Flutter application demonstrating Firebase Authentication with Google and Facebook sign-in, built for connecting restaurants with NGOs for surplus food donation.

## 🚀 Features

- **Email/Password Authentication**: Sign up and sign in with email and password
- **Google Sign-In**: Authenticate using Google accounts
- **Facebook Sign-In**: Authenticate using Facebook accounts
- **Password Reset**: Forgot password functionality
- **Persistent Login**: Auto-navigate based on authentication state
- **Material 3 UI**: Modern, responsive design
- **Error Handling**: Comprehensive error messages and user feedback
- **Cross-platform**: Android (primary), iOS support

## 📱 Screenshots

*(Add screenshots of your app here)*

## 🛠️ Setup Instructions

### 1. Prerequisites

- Flutter SDK (3.0.0 or higher)
- Firebase account
- Android Studio / VS Code
- For Android: Android SDK with API level 21+
- For iOS: Xcode 12.0 or higher (macOS only)

### 2. Firebase Configuration

#### Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Create a project" or select existing project
3. Enable Authentication:
   - Go to Authentication → Sign-in method
   - Enable "Email/Password"
   - Enable "Google"
   - Enable "Facebook"

#### Google Sign-In Setup
1. In Firebase Console → Authentication → Sign-in method → Google
2. Enable Google provider
3. Add your Android package name: `com.example.foodrescue_auth`
4. Download `google-services.json` and replace the placeholder file

#### Facebook Sign-In Setup
1. Go to [Facebook Developers](https://developers.facebook.com/)
2. Create a new app or use existing
3. Add Facebook Login product
4. Get App ID and App Secret
5. In Firebase Console → Authentication → Sign-in method → Facebook
6. Add App ID and App Secret from Facebook
7. Configure OAuth redirect URI in Facebook app settings

### 3. Android Configuration

1. **Package Name**: Update `android/app/build.gradle.kts`:
   ```kotlin
   android {
       namespace = "com.yourcompany.foodrescue"  // Change this
       defaultConfig {
           applicationId = "com.yourcompany.foodrescue"  // Change this
       }
   }
   ```

2. **Google Services**: Replace `android/app/google-services.json` with your Firebase config

3. **SHA Keys**: For Google Sign-In, add SHA-1 and SHA-256 fingerprints:
   - Debug: `flutter doctor -v` (look for SHA keys)
   - Release: Generate from your keystore

### 4. iOS Configuration (Optional)

1. Add iOS bundle identifier in Firebase Console
2. Configure URL schemes in `ios/Runner/Info.plist`
3. Add Facebook App ID configuration

### 5. Install Dependencies

```bash
flutter pub get
```

### 6. Run the App

```bash
# Android
flutter run -d android

# iOS (macOS only)
flutter run -d ios

# Web
flutter run -d chrome
```

## 🔧 Troubleshooting

### Common Issues

#### 1. "Firebase not properly configured"
- **Solution**: Ensure `google-services.json` is correctly placed and matches your package name

#### 2. "Google sign-in fails"
- **Solution**:
  - Check SHA fingerprints in Firebase Console
  - Verify package name matches
  - Ensure Google Play Services are available

#### 3. "Facebook sign-in fails"
- **Solution**:
  - Verify App ID and App Secret in Firebase
  - Check Facebook app configuration
  - Ensure OAuth redirect URI is correct

#### 4. "PlatformException: sign_in_failed"
- **Solution**: Check device/emulator Google Play Services

#### 5. "Email login not implemented"
- **Solution**: This app includes email/password authentication - check your Firebase Auth settings

### Debug Commands

```bash
# Check Flutter setup
flutter doctor

# Clean and rebuild
flutter clean
flutter pub get

# Check connected devices
flutter devices

# Run with verbose logging
flutter run -v
```

## 📁 Project Structure

```
lib/
├── main.dart                 # App entry point with Firebase init
├── screens/
│   ├── login_screen.dart     # Email/password + social login
│   ├── register_screen.dart  # User registration
│   ├── forgot_password_screen.dart  # Password reset
│   └── home_screen.dart      # Main app screen
├── services/
│   └── auth_service.dart     # Firebase authentication service
└── widgets/
    ├── custom_button.dart    # Reusable button component
    └── social_button.dart    # Social login buttons
```

## 🔐 Authentication Flow

1. **Splash Screen** → Check auth state
2. **Login Screen** → If not authenticated
3. **Home Screen** → If authenticated
4. **Persistent Session** → Auto-login on app restart

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter

  # Firebase
  firebase_core: ^3.0.0
  firebase_auth: ^5.0.0
  google_sign_in: ^6.2.1
  flutter_facebook_auth: ^6.0.3

  # State Management
  provider: ^6.1.2
```

## 🚀 Deployment

### Android APK
```bash
flutter build apk --release
```

### iOS (macOS only)
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 📞 Support

For support, email your-email@example.com or create an issue in the repository.

---

**Made with ❤️ for reducing food waste and fighting hunger**
