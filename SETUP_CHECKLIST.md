# 📋 Setup Checklist

Use this checklist to ensure you've completed all necessary setup steps for the Smart City application.

## ⚙️ Development Environment

- [ ] Flutter SDK installed (version 3.0.0+)
  ```bash
  flutter --version
  ```
- [ ] Flutter doctor shows no issues
  ```bash
  flutter doctor
  ```
- [ ] Git installed and configured
- [ ] VS Code or Android Studio installed
- [ ] Flutter/Dart extensions installed in IDE

## 📱 Platform Setup

### Android
- [ ] Android Studio installed
- [ ] Android SDK installed (API 21+)
- [ ] Android emulator created and working
- [ ] USB debugging enabled on physical device (if testing on device)

### iOS (macOS only)
- [ ] Xcode installed
- [ ] Command Line Tools installed
- [ ] iOS simulator working
- [ ] CocoaPods installed
  ```bash
  sudo gem install cocoapods
  ```

### Web
- [ ] Chrome installed (for web testing)
- [ ] Web server configured (optional)

## 🔥 Firebase Setup

### Project Creation
- [ ] Firebase project created
- [ ] Project name: `smart-city-app`
- [ ] Google Analytics enabled (optional)
- [ ] Billing account linked (for production)

### Android Configuration
- [ ] Android app added to Firebase project
- [ ] Package name: `com.smartcity.app`
- [ ] `google-services.json` downloaded
- [ ] `google-services.json` placed in `android/app/`
- [ ] Google Services plugin added to `android/app/build.gradle`
- [ ] Build succeeds without errors

### iOS Configuration
- [ ] iOS app added to Firebase project
- [ ] Bundle ID: `com.smartcity.app`
- [ ] `GoogleService-Info.plist` downloaded
- [ ] `GoogleService-Info.plist` added to Xcode project
- [ ] Pods installed successfully
  ```bash
  cd ios && pod install
  ```

### Web Configuration
- [ ] Web app added to Firebase project
- [ ] Firebase config copied
- [ ] Web configuration updated (if using web)

### Firebase Services
- [ ] **Authentication** enabled
  - [ ] Email/Password provider enabled
  - [ ] Test user created
- [ ] **Firestore Database** created
  - [ ] Started in production mode
  - [ ] Security rules configured
  - [ ] Indexes created (if needed)
- [ ] **Cloud Storage** enabled
  - [ ] Security rules configured
  - [ ] Bucket created
- [ ] **Cloud Messaging** configured
  - [ ] FCM token generation working
  - [ ] Notifications enabled

## ☁️ Google Cloud Setup

### Project Configuration
- [ ] Firebase project linked to Google Cloud
- [ ] Billing enabled (required for APIs)
- [ ] Project ID noted: `__________________`

### APIs Enabled
- [ ] Cloud Vision API enabled
- [ ] Generative Language API (Gemini) enabled
- [ ] Maps SDK for Android enabled
- [ ] Maps SDK for iOS enabled
- [ ] Maps JavaScript API enabled
- [ ] Geocoding API enabled
- [ ] Places API enabled (optional)

### API Keys Created
- [ ] Vision API key created
  - Key: `AIza________________________`
- [ ] Gemini API key created
  - Key: `AIza________________________`
- [ ] Maps API key created
  - Key: `AIza________________________`

### API Key Restrictions
- [ ] Application restrictions set
  - [ ] Android package name added
  - [ ] iOS bundle ID added
  - [ ] Web domain added (if using web)
- [ ] API restrictions set
  - [ ] Only necessary APIs enabled
- [ ] Keys tested and working

## 🔑 API Configuration

### Configuration File
- [ ] `api_config.dart` created from template
  ```bash
  cp lib/core/config/api_config.dart.template lib/core/config/api_config.dart
  ```
- [ ] Vision API key added
- [ ] Gemini API key added
- [ ] Maps API key added
- [ ] Cloud Run URL added (optional)
- [ ] File added to `.gitignore` (should already be there)
- [ ] File NOT committed to version control

### Platform Configuration
- [ ] **Android:** Maps API key added to `AndroidManifest.xml`
- [ ] **iOS:** Maps API key added to `AppDelegate.swift`

## 📍 Permissions Setup

### Android (`android/app/src/main/AndroidManifest.xml`)
- [ ] `ACCESS_FINE_LOCATION` permission added
- [ ] `ACCESS_COARSE_LOCATION` permission added
- [ ] `CAMERA` permission added
- [ ] `READ_EXTERNAL_STORAGE` permission added
- [ ] `INTERNET` permission added (should be default)

### iOS (`ios/Runner/Info.plist`)
- [ ] `NSLocationWhenInUseUsageDescription` added
- [ ] `NSCameraUsageDescription` added
- [ ] `NSPhotoLibraryUsageDescription` added
- [ ] Descriptions are user-friendly

## 📦 Dependencies

### Installation
- [ ] All dependencies installed
  ```bash
  flutter pub get
  ```
- [ ] No version conflicts
- [ ] `pubspec.lock` generated

### iOS Specific
- [ ] Pods installed
  ```bash
  cd ios && pod install && cd ..
  ```
- [ ] No pod errors
- [ ] Podfile.lock generated

## 🧪 Testing Setup

### Initial Tests
- [ ] App builds successfully
  ```bash
  flutter build apk --debug  # Android
  flutter build ios --debug --no-codesign  # iOS
  ```
- [ ] App runs on emulator/simulator
  ```bash
  flutter run
  ```
- [ ] No runtime errors on startup
- [ ] Hot reload working

### Feature Tests
- [ ] Sign up creates new user in Firebase
- [ ] Sign in works with created user
- [ ] Firebase connection confirmed (check console)
- [ ] Location services working (permission granted)
- [ ] Camera access working (permission granted)
- [ ] Image picker working
- [ ] Image upload to Firebase Storage working
- [ ] Firestore writes working (check console)
- [ ] Real-time updates working

### API Tests
- [ ] Vision API responding
- [ ] Gemini API responding
- [ ] Maps API working
- [ ] Geocoding working
- [ ] No API quota errors

## 🔒 Security Configuration

### Firebase Security Rules

#### Firestore Rules
- [ ] Security rules configured
- [ ] Rules tested with simulator
- [ ] Read permissions correct
- [ ] Write permissions correct

#### Storage Rules
- [ ] Security rules configured
- [ ] File size limits set
- [ ] File type restrictions set
- [ ] Rules tested

### API Security
- [ ] API keys restricted by application
- [ ] API keys restricted by API
- [ ] No API keys in source code
- [ ] API keys in environment variables/config files
- [ ] Config files in `.gitignore`

## 📊 Monitoring Setup

### Firebase
- [ ] **Analytics** configured (optional)
- [ ] **Crashlytics** enabled (optional)
- [ ] **Performance Monitoring** enabled (optional)

### Google Cloud
- [ ] **Cloud Monitoring** dashboard created (optional)
- [ ] **Billing alerts** set up
- [ ] **Quota alerts** configured

## 📝 Documentation

### Read Documentation
- [ ] README.md reviewed
- [ ] QUICKSTART.md followed
- [ ] ARCHITECTURE.md understood
- [ ] API_DOCUMENTATION.md reviewed
- [ ] FIREBASE_SETUP.md followed
- [ ] GOOGLE_CLOUD_SETUP.md followed

### Create Documentation
- [ ] Team setup guide created (if needed)
- [ ] Deployment checklist created (if needed)
- [ ] API key storage documented

## 🚀 Pre-Production Checklist

### Code Quality
- [ ] Code follows style guide
- [ ] No debug print statements
- [ ] Error handling implemented
- [ ] Logging configured
- [ ] Comments added where needed

### Testing
- [ ] Unit tests written
- [ ] Widget tests written
- [ ] Integration tests written
- [ ] All tests passing
  ```bash
  flutter test
  ```

### Performance
- [ ] App loads quickly
- [ ] Images optimized
- [ ] No memory leaks
- [ ] Smooth animations
- [ ] No jank or stuttering

### Security
- [ ] Security rules in production mode
- [ ] API keys properly restricted
- [ ] Sensitive data encrypted
- [ ] HTTPS only
- [ ] Input validation implemented

### Deployment
- [ ] Version number updated
- [ ] Build number incremented
- [ ] Changelog updated
- [ ] Release notes prepared
- [ ] App signing configured
- [ ] Store listings prepared

## 🎯 Project-Specific Tasks

### Customization
- [ ] App name customized (if needed)
- [ ] App icon created and added
- [ ] Splash screen designed
- [ ] Color scheme customized
- [ ] Font customized (if needed)
- [ ] Logo added

### Features
- [ ] All required features working
- [ ] User flows tested
- [ ] Edge cases handled
- [ ] Error messages user-friendly

### Content
- [ ] Default departments configured
- [ ] Issue categories defined
- [ ] SLA times configured
- [ ] Notification templates created

## ✅ Final Verification

### Build Verification
- [ ] Debug build successful
- [ ] Release build successful
- [ ] App runs on physical devices
- [ ] App runs on emulators/simulators
- [ ] No warnings in console

### Functionality Verification
- [ ] User registration works
- [ ] User login works
- [ ] Issue creation works
- [ ] Image upload works
- [ ] AI analysis works
- [ ] Real-time updates work
- [ ] Notifications work
- [ ] All screens accessible
- [ ] Navigation working

### Data Verification
- [ ] Data saved to Firestore
- [ ] Data retrieved correctly
- [ ] Images saved to Storage
- [ ] User profiles complete
- [ ] Issues displayed correctly

## 📞 Support Resources

If you encounter issues:

- [ ] Checked [Common Issues](QUICKSTART.md#-common-issues--solutions)
- [ ] Reviewed relevant documentation
- [ ] Searched existing GitHub issues
- [ ] Checked Firebase Console for errors
- [ ] Checked Google Cloud Console for errors
- [ ] Created new GitHub issue (if needed)

## 🎉 Setup Complete!

Once all items are checked:

1. **Commit your changes** (except API keys!)
   ```bash
   git add .
   git commit -m "Initial setup complete"
   git push
   ```

2. **Create a backup** of your configuration
   - Save API keys securely
   - Document custom configurations
   - Backup Firebase project settings

3. **Start developing!** 🚀

---

**Last Updated:** January 2026

**Setup Time:** Approximately 25-30 minutes for first-time setup

**Need Help?** Check [QUICKSTART.md](QUICKSTART.md) or create an issue.
