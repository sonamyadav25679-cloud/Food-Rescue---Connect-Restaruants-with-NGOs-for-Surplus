# FoodRescue App - Complete Setup Guide

## 🎯 **Overview**
This guide will help you set up the **FoodRescue** mobile app with **100% FREE services** including Firebase, Google Maps, EmailJS, and Facebook Login.

## 📋 **Prerequisites**
- Flutter SDK (3.0+)
- Node.js (16+)
- Git
- Android Studio / VS Code
- Free Firebase account
- Free EmailJS account
- Free Google Maps API key

---

## 🚀 **Step 1: Firebase Setup (FREE)**

### 1.1 Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Create a project" → Enter "foodrescue-app"
3. Enable Google Analytics (optional)
4. Choose default account → Create project

### 1.2 Enable Authentication
1. Go to **Authentication** → **Sign-in method**
2. Enable:
   - ✅ **Email/Password**
   - ✅ **Google**
   - ✅ **Facebook**
3. For Google: Copy "Web client ID" (save for later)
4. For Facebook: Copy "App ID" and "App secret" (save for later)

### 1.3 Enable Firestore Database
1. Go to **Firestore Database** → **Create database**
2. Choose "Start in test mode" → Next
3. Select location (asia-south1 recommended for India)

### 1.4 Enable Storage
1. Go to **Storage** → **Get started**
2. Choose "Start in test mode"

### 1.5 Enable Cloud Messaging (FCM)
1. Go to **Cloud Messaging** → **Get started**
2. No additional setup needed for free tier

### 1.6 Get Firebase Config
1. Go to **Project settings** → **General** → **Your apps**
2. Click "Add app" → Flutter icon
3. Register app with package name: `com.foodrescue.app`
4. Download `google-services.json` → Place in `android/app/`
5. Copy the Firebase config values

### 1.7 Update Firebase Config in Code
Edit `lib/firebase_config.dart`:

```dart
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return const FirebaseOptions(
      apiKey: 'YOUR_API_KEY',
      appId: 'YOUR_APP_ID',
      messagingSenderId: 'YOUR_SENDER_ID',
      projectId: 'YOUR_PROJECT_ID',
      storageBucket: 'YOUR_STORAGE_BUCKET',
    );
  }
}
```

---

## 🌐 **Step 2: Google Maps Setup (FREE)**

### 2.1 Get Google Maps API Key
1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create new project or select existing
3. Enable **Maps SDK for Android** and **Maps SDK for iOS**
4. Create credentials → **API Key**
5. Restrict key to Android/iOS apps (optional but recommended)

### 2.2 Add API Key to Android
Edit `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest>
    <application>
        <meta-data
            android:name="com.google.android.geo.API_KEY"
            android:value="YOUR_GOOGLE_MAPS_API_KEY"/>
    </application>
</manifest>
```

### 2.3 Add API Key to iOS
Edit `ios/Runner/AppDelegate.swift`:

```swift
import GoogleMaps
GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_API_KEY")
```

---

## ✉️ **Step 3: EmailJS Setup (FREE)**

### 3.1 Create EmailJS Account
1. Go to [EmailJS](https://www.emailjs.com/)
2. Sign up for free account
3. Verify email

### 3.2 Connect Email Service
1. Go to **Email Services** → **Add New Service**
2. Choose **Gmail** → Connect your Gmail account
3. Grant permissions → Save service

### 3.3 Create Email Templates
Create these templates in EmailJS:

#### Template 1: `template_donation_request`
```
Subject: New Donation Request - FoodRescue

Dear {{to_name}},

{{from_name}} has requested your "{{donation_title}}" donation.

Details:
- Quantity: {{donation_quantity}}
- Pickup Time: {{pickup_time}}
- Address: {{pickup_address}}

Contact: {{ngo_email}} | {{ngo_phone}}

Please check your FoodRescue app for details.

Best regards,
FoodRescue Team
```

#### Template 2: `template_welcome`
```
Subject: Welcome to FoodRescue!

Dear {{to_name}},

Welcome to FoodRescue! Your {{user_role}} account is now active.

Start exploring available donations and making a difference!

Best regards,
FoodRescue Team
```

#### Template 3: `template_test`
```
Subject: {{subject}}

{{message}}

Sent from FoodRescue App
```

### 3.4 Get EmailJS Keys
1. Go to **Account** → **General**
2. Copy:
   - **Service ID**
   - **Template IDs**
   - **Public Key**
   - **Private Key**

### 3.5 Update Email Config
Edit `lib/services/email_service.dart`:

```dart
// EmailJS configuration
static const String _serviceId = 'your_service_id';
static const String _templateId = 'template_foodrescue';
static const String _publicKey = 'your_public_key';
static const String _privateKey = 'your_private_key';
```

---

## 📘 **Step 4: Facebook Login Setup (FREE)**

### 4.1 Create Facebook App
1. Go to [Facebook Developers](https://developers.facebook.com/)
2. Create new app → **Consumer** → Enter app name
3. Add **Facebook Login** product

### 4.2 Configure Facebook Login
1. Go to **Facebook Login** → **Settings**
2. Add valid OAuth redirect URIs:
   ```
   https://foodrescue-app.firebaseapp.com/__/auth/handler
   https://foodrescue-app.web.app/__/auth/handler
   ```
3. Add platform: **Web** → Site URL: `https://foodrescue-app.web.app`

### 4.3 Get Facebook App Credentials
1. Go to **Settings** → **Basic**
2. Copy **App ID** and **App Secret**

### 4.4 Connect Facebook to Firebase
1. Back in Firebase Console → **Authentication** → **Sign-in method**
2. Edit Facebook provider
3. Paste **App ID** and **App Secret**
4. Save

---

## 🔧 **Step 5: Backend Setup**

### 5.1 Install Dependencies
```bash
cd backend
npm install
```

### 5.2 Firebase Admin Setup
1. In Firebase Console → **Project settings** → **Service accounts**
2. Generate new private key → Download JSON
3. Rename to `firebase-service-account.json`
4. Place in `backend/` folder

### 5.3 Environment Variables
Create `backend/.env` file:

```env
PORT=5000
FIREBASE_PROJECT_ID=your_project_id
EMAILJS_SERVICE_ID=your_service_id
EMAILJS_PRIVATE_KEY=your_private_key
GMAIL_USER=your_gmail@gmail.com
GMAIL_APP_PASSWORD=your_app_password
```

### 5.4 Start Backend
```bash
cd backend
npm start
```

---

## 📱 **Step 6: Flutter App Setup**

### 6.1 Install Dependencies
```bash
flutter pub get
```

### 6.2 Configure Android
1. Ensure `android/app/build.gradle` has:
```gradle
minSdkVersion 21
targetSdkVersion 33
```

### 6.3 Configure iOS
1. Update `ios/Podfile` with platform version
2. Run `cd ios && pod install`

### 6.4 Run App
```bash
flutter run
```

---

## 🧪 **Step 7: Testing All Features**

### 7.1 Test Authentication
1. **Email/Password**: Register → Login → Logout
2. **Google Login**: Click button → Select account → Login
3. **Facebook Login**: Click button → Login with Facebook
4. **Forgot Password**: Enter email → Check inbox

### 7.2 Test Messaging
1. Login as Restaurant user
2. Login as NGO user on another device/browser
3. Send messages between users
4. Test real-time message delivery

### 7.3 Test Notifications
1. Go to Settings → Testing section
2. Click "Test Push Notification"
3. Verify notification appears in-app and system tray

### 7.4 Test Email
1. Go to Settings → Testing section
2. Click "Test Email"
3. Check your email inbox

### 7.5 Test Location & Maps
1. Go to Map screen
2. Enable location permissions
3. See nearby users and donations
4. Click "Get Directions" → Opens Google Maps

### 7.6 Test Donations
1. As Restaurant: Add donation → Set location
2. As NGO: Browse donations → Request donation
3. Check email notifications

---

## 🔧 **Troubleshooting**

### Firebase Issues
- ✅ Check Firebase config in `lib/firebase_config.dart`
- ✅ Verify `google-services.json` is in `android/app/`
- ✅ Ensure Firestore security rules allow read/write

### Google Maps Issues
- ✅ Verify API key is correct and unrestricted
- ✅ Check API key is added to AndroidManifest.xml
- ✅ Enable Maps SDK in Google Cloud Console

### EmailJS Issues
- ✅ Verify service ID and template IDs
- ✅ Check EmailJS dashboard for delivery status
- ✅ Ensure Gmail account allows less secure apps

### Facebook Login Issues
- ✅ Verify App ID and App Secret in Firebase
- ✅ Check OAuth redirect URIs in Facebook app
- ✅ Ensure Facebook app is in "Live" mode

---

## 🚀 **Deployment**

### Web Deployment
```bash
flutter build web
firebase deploy
```

### Mobile App Store
1. **Android**: Build APK → Upload to Play Store
2. **iOS**: Build IPA → Upload to App Store

---

## 📞 **Support**

- 📧 **Email**: support@foodrescue.com
- 💬 **Issues**: GitHub Issues
- 📖 **Docs**: This setup guide

---

## ✅ **Feature Checklist**

### Authentication ✅
- [x] Email/Password login/register
- [x] Google Sign-In
- [x] Facebook Login
- [x] Forgot Password

### Messaging ✅
- [x] Real-time chat (Firestore)
- [x] Message status (sent/delivered/read)
- [x] Image messages
- [x] Chat history

### Notifications ✅
- [x] Push notifications (FCM)
- [x] In-app notifications
- [x] Email notifications (EmailJS)
- [x] Notification settings

### Location & Maps ✅
- [x] Google Maps integration
- [x] Real-time location sharing
- [x] Get directions
- [x] Nearby users/donations

### Settings ✅
- [x] Profile management
- [x] Notification toggles
- [x] Theme selection
- [x] Location sharing toggle
- [x] Change password

### Testing ✅
- [x] Test notification button
- [x] Test email button
- [x] Test location button
- [x] Demo users available

---

## 🎉 **Success!**

Your **FoodRescue** app is now fully configured with **100% FREE services** and all features working live!

- ✅ **Firebase**: Authentication, Firestore, Storage, FCM
- ✅ **Google Maps**: Free API with directions
- ✅ **EmailJS**: Free transactional emails
- ✅ **Facebook Login**: Social authentication
- ✅ **Real-time features**: Messaging, notifications, location

**Start helping reduce food waste and fight hunger!** 🌱🍽️