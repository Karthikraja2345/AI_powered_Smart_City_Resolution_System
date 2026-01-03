# 🚀 Quick Start Guide

Welcome to the Smart City Issue Reporting System! This guide will help you get the app running in under 30 minutes.

## 📋 Prerequisites Checklist

Before starting, ensure you have:

- [ ] Flutter SDK (version 3.0.0 or higher) - [Install Flutter](https://flutter.dev/docs/get-started/install)
- [ ] Git - [Install Git](https://git-scm.com/downloads)
- [ ] Android Studio or Xcode (for mobile development)
- [ ] VS Code with Flutter extension (recommended)
- [ ] A Firebase account - [Create Firebase Account](https://console.firebase.google.com)
- [ ] A Google Cloud account - [Create Google Cloud Account](https://console.cloud.google.com)

## ⚡ Quick Setup (5 Steps)

### Step 1: Clone and Setup Project (2 min)

```bash
# Clone the repository
git clone <repository-url>
cd smart_city

# Install dependencies
flutter pub get

# Verify Flutter installation
flutter doctor
```

### Step 2: Firebase Configuration (10 min)

#### 2.1 Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Click "Add project"
3. Name it: `smart-city-app`
4. Follow the wizard to create the project

#### 2.2 Add Android App
1. In Firebase Console, click the Android icon
2. Package name: `com.smartcity.app`
3. Download `google-services.json`
4. Place it in: `android/app/google-services.json` 

#### 2.3 Add iOS App
1. Click the iOS icon
2. Bundle ID: `com.smartcity.app`
3. Download `GoogleService-Info.plist`
4. Place it in: `ios/Runner/GoogleService-Info.plist`

#### 2.4 Enable Firebase Services
In Firebase Console:
1. **Authentication** → Sign-in method → Enable "Email/Password"
2. **Firestore Database** → Create database → Start in test mode
3. **Storage** → Get started → Start in test mode
4. **Cloud Messaging** → No action needed (auto-enabled)

### Step 3: Google Cloud APIs (8 min)

#### 3.1 Enable Required APIs
1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Select your Firebase project
3. Navigate to "APIs & Services" → "Library"
4. Enable the following APIs:
   - Cloud Vision API
   - Generative Language API (Gemini)
   - Maps SDK for Android
   - Maps SDK for iOS
   - Geocoding API

#### 3.2 Create API Keys
1. Go to "APIs & Services" → "Credentials"
2. Click "Create Credentials" → "API Key"
3. Copy the key immediately
4. Click "Restrict Key":
   - Application restrictions: Android/iOS apps
   - API restrictions: Select enabled APIs
5. Save

Create separate keys for:
- Vision API
- Gemini API
- Maps API

### Step 4: Configure API Keys (3 min)

```bash
# Copy the template
cp lib/core/config/api_config.dart.template lib/core/config/api_config.dart
```

Edit `lib/core/config/api_config.dart`:

```dart
class ApiConfig {
  // Replace with your actual API keys
  static const String visionApiKey = 'AIza...YOUR_VISION_KEY';
  static const String geminiApiKey = 'AIza...YOUR_GEMINI_KEY';
  static const String mapsApiKey = 'AIza...YOUR_MAPS_KEY';
  
  static const String cloudRunBaseUrl = 'YOUR_BACKEND_URL'; // Optional for now
  
  // ... rest of the file
}
```

**Important:** Never commit this file! It's already in `.gitignore`.

### Step 5: Run the App (2 min)

```bash
# Run on Android emulator/device
flutter run

# Or run on iOS simulator/device
flutter run -d ios

# Or run on Chrome (web)
flutter run -d chrome
```

## 🎯 First Time Setup

### Create Test User

When the app opens:
1. Click "Sign Up"
2. Fill in the form:
   - Name: Test User
   - Email: test@smartcity.com
   - Phone: 1234567890
   - Password: test123456
3. Click "Sign Up"

### Test Issue Reporting

1. Navigate to "Report Issue" tab
2. Click "Take Photo" or "Choose from Gallery"
3. Select an image (any image works for testing)
4. Fill in the form:
   - Title: "Test Issue"
   - Description: "This is a test issue"
5. Click "Use Current Location" (grant location permission)
6. Click "Submit"

The app will:
- Upload the image
- Analyze it with Vision AI
- Predict urgency with Gemini AI
- Save to Firestore

## 🔧 Common Issues & Solutions

### Issue: Firebase not initialized

**Solution:**
```bash
# Check if firebase config files are in place
ls android/app/google-services.json
ls ios/Runner/GoogleService-Info.plist
```

### Issue: API calls failing

**Solution:**
1. Verify API keys are correct
2. Check if APIs are enabled in Google Cloud Console
3. Ensure billing is enabled (required for API usage)
4. Check API key restrictions

### Issue: Location not working

**Solution:**

**Android** (`android/app/src/main/AndroidManifest.xml`):
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

**iOS** (`ios/Runner/Info.plist`):
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>We need your location to tag issue reports</string>
```

### Issue: Image picker not working

**Solution:**

**Android** (`android/app/src/main/AndroidManifest.xml`):
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
```

**iOS** (`ios/Runner/Info.plist`):
```xml
<key>NSCameraUsageDescription</key>
<string>We need camera access to capture issues</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>We need photo library access to select images</string>
```

### Issue: Build fails on Android

**Solution:**
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### Issue: Build fails on iOS

**Solution:**
```bash
cd ios
rm -rf Pods Podfile.lock
pod install
cd ..
flutter clean
flutter run
```

## 📱 Platform-Specific Setup

### Android Additional Setup

1. **Minimum SDK Version:**
   
   Edit `android/app/build.gradle`:
   ```gradle
   defaultConfig {
       minSdkVersion 21
       targetSdkVersion 33
   }
   ```

2. **Google Services Plugin:**
   
   Edit `android/build.gradle`:
   ```gradle
   buildscript {
       dependencies {
           classpath 'com.google.gms:google-services:4.4.0'
       }
   }
   ```
   
   Edit `android/app/build.gradle`:
   ```gradle
   apply plugin: 'com.google.gms.google-services'
   ```

### iOS Additional Setup

1. **Minimum iOS Version:**
   
   Edit `ios/Podfile`:
   ```ruby
   platform :ios, '12.0'
   ```

2. **Install Pods:**
   ```bash
   cd ios
   pod install
   cd ..
   ```

## 🧪 Testing Your Setup

### Run Tests

```bash
# Run all tests
flutter test

# Run specific test
flutter test test/domain/entities/issue_test.dart
```

### Test Firebase Connection

1. Open the app
2. Sign up with a test account
3. Check Firebase Console:
   - **Authentication** → Users → You should see your test user
   - **Firestore** → Data → `users` collection should have your user

### Test AI Integration

1. Report an issue with an image
2. Check logs for AI analysis results
3. Verify the issue appears in "My Issues"

## 📚 Next Steps

Now that your app is running:

1. **Read the Documentation:**
   - [Architecture Guide](docs/ARCHITECTURE.md)
   - [API Documentation](docs/API_DOCUMENTATION.md)
   - [Firebase Setup](docs/FIREBASE_SETUP.md)
   - [Deployment Guide](docs/DEPLOYMENT.md)

2. **Customize the App:**
   - Update theme colors in `lib/core/theme/app_theme.dart`
   - Modify constants in `lib/core/constants/app_constants.dart`
   - Add your logo to `assets/images/`

3. **Set Up Production:**
   - Configure security rules (see Firebase Setup guide)
   - Set up proper API key restrictions
   - Enable analytics and crash reporting
   - Set up CI/CD pipeline

4. **Explore Features:**
   - Test issue reporting with different image types
   - Try the upvote feature
   - Check real-time updates
   - Test on multiple devices

## 🔐 Security Checklist

Before deploying to production:

- [ ] Update Firebase Security Rules
- [ ] Restrict API keys properly
- [ ] Enable Firebase App Check
- [ ] Set up rate limiting
- [ ] Review data privacy settings
- [ ] Enable billing alerts
- [ ] Set up monitoring and alerts

## 💡 Pro Tips

1. **Use Firebase Emulator Suite for local development:**
   ```bash
   firebase emulators:start
   ```

2. **Enable hot reload for faster development:**
   ```bash
   # Already enabled in debug mode
   flutter run --hot
   ```

3. **Use Flutter DevTools for debugging:**
   ```bash
   flutter run
   # Press 'w' to open DevTools in browser
   ```

4. **Set up IDE extensions:**
   - VS Code: Flutter, Dart
   - Android Studio: Flutter, Dart plugins

## 🆘 Getting Help

If you're stuck:

1. Check [Common Issues](#-common-issues--solutions) above
2. Review the logs: `flutter run --verbose`
3. Check Firebase Console for errors
4. Review Google Cloud Console quotas
5. Create an issue on GitHub
6. Check [Contributing Guidelines](CONTRIBUTING.md)

## 📞 Support

- **Documentation:** [docs/](docs/)
- **Issues:** GitHub Issues
- **Email:** support@smartcity.com

## 🎉 You're All Set!

Your Smart City app is now ready for development. Happy coding! 🚀

---

**Estimated Total Setup Time:** 25-30 minutes

**Next:** Start exploring the codebase and building new features!
