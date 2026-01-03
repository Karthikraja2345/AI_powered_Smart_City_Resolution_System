# Firebase Setup Guide

## Prerequisites
- Firebase account
- Firebase CLI installed
- Flutter project initialized

## Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Click "Add project"
3. Enter project name: `smart-city-app`
4. Enable Google Analytics (optional)
5. Create project

## Step 2: Add Android App

1. In Firebase Console, click "Add app" → Android
2. Enter package name: `com.smartcity.app`
3. Download `google-services.json`
4. Place it in `android/app/google-services.json`

### Modify android/build.gradle:
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.4.0'
    }
}
```

### Modify android/app/build.gradle:
```gradle
apply plugin: 'com.google.gms.google-services'

android {
    defaultConfig {
        minSdkVersion 21
    }
}
```

## Step 3: Add iOS App

1. In Firebase Console, click "Add app" → iOS
2. Enter bundle ID: `com.smartcity.app`
3. Download `GoogleService-Info.plist`
4. Add it to `ios/Runner/` using Xcode

### Modify ios/Podfile:
```ruby
platform :ios, '12.0'
```

## Step 4: Enable Firebase Services

### Authentication
1. Go to Authentication → Sign-in method
2. Enable Email/Password
3. Save

### Firestore Database
1. Go to Firestore Database
2. Create database
3. Start in production mode
4. Choose location closest to your users

### Storage
1. Go to Storage
2. Get started
3. Use default security rules (update later)

### Cloud Messaging (FCM)
1. Go to Cloud Messaging
2. No additional setup needed

## Step 5: Set Security Rules

### Firestore Security Rules:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Issues collection
    match /issues/{issueId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update: if request.auth != null && 
        (resource.data.userId == request.auth.uid || 
         get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin', 'authority']);
    }
    
    // Departments collection
    match /departments/{deptId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
  }
}
```

### Storage Security Rules:
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /issues/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null 
        && request.resource.size < 50 * 1024 * 1024
        && request.resource.contentType.matches('image/.*|video/.*');
    }
  }
}
```

## Step 6: Update Configuration Files

### lib/core/config/firebase_config.dart
Update with your Firebase project configuration values.

### lib/core/config/api_config.dart
Copy from template and add your API keys:
```bash
cp lib/core/config/api_config.dart.template lib/core/config/api_config.dart
```

## Step 7: Test Firebase Connection

Run the app:
```bash
flutter run
```

Check Firebase Console to verify:
- User authentication working
- Firestore writes happening
- Storage uploads working

## Troubleshooting

### Android Build Issues
- Ensure `minSdkVersion` is at least 21
- Run `flutter clean` and rebuild

### iOS Build Issues
- Run `cd ios && pod install`
- Open `ios/Runner.xcworkspace` in Xcode

### Firebase Connection Issues
- Verify `google-services.json` and `GoogleService-Info.plist` are in correct locations
- Check internet connection
- Review Firebase Console for errors

## Next Steps
- Set up Cloud Functions for backend logic
- Configure BigQuery for analytics
- Set up Looker Studio dashboards
