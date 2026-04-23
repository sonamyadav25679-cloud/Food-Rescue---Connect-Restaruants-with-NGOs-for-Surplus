# ResQNet: A Smart Donation & Resource Sharing System - Google & Facebook Sign-In Integration

This Flutter app implements Google Sign-In and Facebook Sign-In using Firebase Authentication.

## Prerequisites

- Flutter SDK (^3.9.2)
- Firebase project
- Android Studio (for Android development)
- Xcode (for iOS development)

## Dependencies

The following packages are already included in `pubspec.yaml`:

```yaml
firebase_core: ^3.0.0
firebase_auth: ^5.0.0
google_sign_in: ^6.2.1
flutter_facebook_auth: ^6.0.3
provider: ^6.0.5
```

## Firebase Console Setup

### 1. Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Create a project" or select existing project
3. Enable Authentication:
   - Go to Authentication > Sign-in method
   - Enable "Email/Password" (optional)
   - Enable "Google"
   - Enable "Facebook"

### 2. Google Sign-In Setup

1. In Firebase Console > Authentication > Sign-in method > Google
2. Click "Enable"
3. Add your project details
4. Note: OAuth redirect URI will be automatically configured

### 3. Facebook App Setup

1. Go to [Facebook Developers](https://developers.facebook.com/)
2. Create a new app or select existing
3. Add "Facebook Login" product
4. In Settings > Basic, copy:
   - App ID: `YOUR_FACEBOOK_APP_ID`
   - App Secret: `YOUR_FACEBOOK_APP_SECRET`
5. In Facebook Login Settings:
   - Valid OAuth Redirect URIs: `https://your-project.firebaseapp.com/__/auth/handler`
6. In Firebase Console > Authentication > Sign-in method > Facebook:
   - Paste App ID and App Secret
   - Save

## Android Setup

### 1. SHA Keys

Generate SHA-1 and SHA-256 fingerprints:

```bash
# Debug keys (automatically generated)
keytool -list -v -alias androiddebugkey -keystore ~/.android/debug.keystore

# Release keys (replace with your keystore)
keytool -list -v -alias your-key-alias -keystore path/to/your/keystore.jks
```

Add both SHA-1 and SHA-256 to Firebase Console > Project Settings > Your apps > Android app.

### 2. AndroidManifest.xml

Add to `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application>
        <!-- Add these inside application tag -->
        <meta-data
            android:name="com.facebook.sdk.ApplicationId"
            android:value="@string/facebook_app_id" />
        <meta-data
            android:name="com.facebook.sdk.ClientToken"
            android:value="@string/facebook_client_token" />

        <!-- Google Sign-In -->
        <meta-data
            android:name="com.google.android.gms.version"
            android:value="@integer/google_play_services_version" />
    </application>
</manifest>
```

### 3. google-services.json

1. Download from Firebase Console > Project Settings > Your apps > Android app
2. Place in `android/app/google-services.json`

### 4. strings.xml

Create `android/app/src/main/res/values/strings.xml`:

```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="facebook_app_id">YOUR_FACEBOOK_APP_ID</string>
    <string name="facebook_client_token">YOUR_FACEBOOK_CLIENT_TOKEN</string>
</resources>
```

## iOS Setup

### 1. Info.plist

Add to `ios/Runner/Info.plist`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <!-- Add these keys -->
    <key>CFBundleURLTypes</key>
    <array>
        <dict>
            <key>CFBundleURLSchemes</key>
            <array>
                <string>com.googleusercontent.apps.YOUR_GOOGLE_CLIENT_ID</string>
                <string>fbYOUR_FACEBOOK_APP_ID</string>
            </array>
        </dict>
    </array>

    <key>FacebookAppID</key>
    <string>YOUR_FACEBOOK_APP_ID</string>

    <key>FacebookClientToken</key>
    <string>YOUR_FACEBOOK_CLIENT_TOKEN</string>

    <key>FacebookDisplayName</key>
    <string>Your App Name</string>

    <key>LSApplicationQueriesSchemes</key>
    <array>
        <string>fbapi</string>
        <string>fb-messenger-share-api</string>
        <string>fbauth2</string>
        <string>fbshareextension</string>
    </array>
</dict>
</plist>
```

### 2. GoogleService-Info.plist

1. Download from Firebase Console > Project Settings > Your apps > iOS app
2. Place in `ios/Runner/GoogleService-Info.plist`

## Installation & Setup

1. Clone the repository
2. Run `flutter pub get`
3. Configure Firebase as described above
4. For Android: Add google-services.json and update strings.xml
5. For iOS: Add GoogleService-Info.plist and update Info.plist
6. Run `flutter run`

## Testing

### Manual Testing

1. **Successful Google Sign-In**:
   - Tap "Continue with Google"
   - Select account
   - Should navigate to home screen with user info

2. **Successful Facebook Sign-In**:
   - Tap "Continue with Facebook"
   - Login to Facebook
   - Should navigate to home screen with user info

3. **Cancel Flows**:
   - Tap sign-in button then cancel
   - Should show appropriate error message

4. **Network Failure**:
   - Disable internet
   - Try sign-in
   - Should show network error message

### Unit Testing

Run tests:

```bash
flutter test
```

## Troubleshooting

### 1. SHA Mismatch Error

**Error**: `The OAuth client was not found`

**Solution**:
- Generate correct SHA-1/SHA-256 from your keystore
- Add to Firebase Console
- For Play Store releases, use release keystore SHA keys

### 2. Invalid OAuth Redirect URI

**Error**: `Invalid OAuth access token`

**Solution**:
- Facebook: Ensure redirect URI matches: `https://your-project.firebaseapp.com/__/auth/handler`
- Google: Usually auto-configured, but verify in Google Cloud Console

### 3. Facebook App in Development Mode

**Error**: `App Not Setup`

**Solution**:
- Go to Facebook Developers > App Review
- Make app public or add test users
- For production, complete app review process

### 4. Key Hashes Mismatch (Facebook)

**Error**: `Invalid key hash`

**Solution**:
- Generate key hash: `keytool -exportcert -alias androiddebugkey -keystore ~/.android/debug.keystore | openssl sha1 -binary | openssl base64`
- Add to Facebook App Settings > Key Hashes

### 5. Platform-Specific Issues

**Android**:
- Ensure google-services.json is in correct location
- Check SHA keys are added to Firebase

**iOS**:
- Verify URL schemes in Info.plist
- Check GoogleService-Info.plist is added
- Run `pod install` in ios directory

### 6. Plugin Issues

**Error**: `MissingPluginException`

**Solution**:
- Run `flutter clean`
- Delete pubspec.lock
- Run `flutter pub get`
- Rebuild app

## Security Notes

- Never commit app secrets to version control
- Use environment variables for sensitive data in production
- Keep Facebook App Secret secure
- Register release SHA keys before publishing
- Enable app verification on Facebook for production

## Architecture

- **AuthProvider**: State management for authentication
- **AuthService**: Firebase operations
- **AuthExceptions**: Error handling and user-friendly messages
- **SocialButton**: Reusable UI component for social sign-in
- **LoginScreen**: Main authentication UI
- **HomeScreen**: Protected screen showing user data

## API Reference

### AuthProvider Methods

- `signInWithGoogle()`: Sign in with Google
- `signInWithFacebook()`: Sign in with Facebook
- `signInWithEmail(email, password)`: Sign in with email/password
- `signOut()`: Sign out from all providers
- `clearError()`: Clear error messages

### AuthProvider Properties

- `currentUser`: Current Firebase user
- `isLoading`: Loading state
- `isAuthenticated`: Authentication status
- `error`: Error message

## Contributing

1. Follow Flutter best practices
2. Add tests for new features
3. Update documentation
4. Test on both Android and iOS

## License

This project is licensed under the MIT License.
