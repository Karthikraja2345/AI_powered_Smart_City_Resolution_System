# Deployment Guide

## Prerequisites
- Flutter SDK installed
- Firebase project configured
- Google Cloud APIs enabled
- Code signing certificates (iOS)

## Android Deployment

### 1. Generate Signing Key

```bash
keytool -genkey -v -keystore ~/smart-city-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias smart-city
```

### 2. Create Key Properties File

Create `android/key.properties`:
```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=smart-city
storeFile=/path/to/smart-city-key.jks
```

### 3. Configure Gradle

Update `android/app/build.gradle`:
```gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
            minifyEnabled true
            shrinkResources true
            proguardFiles getDefaultProguardFile('proguard-android.txt'), 'proguard-rules.pro'
        }
    }
}
```

### 4. Build Release APK

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

### 5. Build App Bundle (Recommended for Play Store)

```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

### 6. Upload to Google Play Store

1. Go to [Google Play Console](https://play.google.com/console)
2. Create new app
3. Fill in app details
4. Upload app bundle
5. Complete content rating
6. Set pricing and distribution
7. Submit for review

## iOS Deployment

### 1. Configure Xcode Project

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select Runner → Signing & Capabilities
3. Select your Team
4. Choose Bundle Identifier: `com.smartcity.app`

### 2. Update Version and Build Number

In `pubspec.yaml`:
```yaml
version: 1.0.0+1
```

### 3. Build Release IPA

```bash
flutter build ios --release
```

### 4. Archive in Xcode

1. Open `ios/Runner.xcworkspace`
2. Select "Any iOS Device (arm64)" as target
3. Product → Archive
4. Once archived, click "Distribute App"
5. Choose "App Store Connect"
6. Upload

### 5. Submit to App Store

1. Go to [App Store Connect](https://appstoreconnect.apple.com)
2. Create new app
3. Fill in app information
4. Add screenshots
5. Select build
6. Submit for review

## Web Deployment

### 1. Build Web Release

```bash
flutter build web --release
```

Output: `build/web/`

### 2. Deploy to Firebase Hosting

#### Initialize Firebase Hosting:
```bash
firebase init hosting
```

#### Configure `firebase.json`:
```json
{
  "hosting": {
    "public": "build/web",
    "ignore": [
      "firebase.json",
      "**/.*",
      "**/node_modules/**"
    ],
    "rewrites": [
      {
        "source": "**",
        "destination": "/index.html"
      }
    ]
  }
}
```

#### Deploy:
```bash
firebase deploy --only hosting
```

### 3. Alternative: Deploy to Cloud Run

#### Create Dockerfile:
```dockerfile
FROM nginx:alpine
COPY build/web /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
```

#### Build and Deploy:
```bash
docker build -t gcr.io/PROJECT_ID/smart-city-web .
docker push gcr.io/PROJECT_ID/smart-city-web
gcloud run deploy smart-city-web --image gcr.io/PROJECT_ID/smart-city-web --platform managed
```

## Backend Deployment

### Cloud Functions

Create `functions/index.js`:
```javascript
const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

exports.onIssueCreated = functions.firestore
  .document('issues/{issueId}')
  .onCreate(async (snap, context) => {
    const issue = snap.data();
    
    // Send notification to department
    const department = await admin.firestore()
      .collection('departments')
      .doc(issue.assignedDepartment)
      .get();
    
    // ... notification logic
  });
```

Deploy:
```bash
cd functions
npm install
firebase deploy --only functions
```

### Cloud Run (Node.js Backend)

#### Create `backend/server.js`:
```javascript
const express = require('express');
const app = express();

app.post('/api/analyze-issue', async (req, res) => {
  // AI analysis logic
  res.json({ success: true });
});

const PORT = process.env.PORT || 8080;
app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
```

#### Deploy:
```bash
gcloud run deploy smart-city-backend \
  --source . \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated
```

## CI/CD Setup

### GitHub Actions

Create `.github/workflows/deploy.yml`:
```yaml
name: Deploy

on:
  push:
    branches: [ main ]

jobs:
  build-android:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.16.0'
      - run: flutter pub get
      - run: flutter build apk --release
      - uses: actions/upload-artifact@v3
        with:
          name: android-release
          path: build/app/outputs/flutter-apk/app-release.apk

  build-ios:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: flutter build ios --release --no-codesign
```

## Post-Deployment

### 1. Configure Backend URLs

Update `lib/core/config/api_config.dart`:
```dart
static const String cloudRunBaseUrl = 'https://your-actual-url.run.app';
```

### 2. Update Firebase Security Rules

Deploy production security rules:
```bash
firebase deploy --only firestore:rules
firebase deploy --only storage:rules
```

### 3. Set Up Monitoring

1. Enable Firebase Crashlytics
2. Configure Google Analytics
3. Set up Cloud Monitoring alerts
4. Create performance dashboards

### 4. Configure Domain (Optional)

For web deployment:
```bash
firebase hosting:channel:deploy production --expires 7d
```

Add custom domain in Firebase Console.

## Testing Production Build

### Android
```bash
flutter run --release
```

### iOS
```bash
flutter run --release
```

### Web
```bash
flutter run -d chrome --release
```

## Troubleshooting

### Android Release Issues
- Verify signing configuration
- Check ProGuard rules
- Test on multiple devices

### iOS Release Issues
- Verify provisioning profiles
- Check code signing
- Test on TestFlight first

### Web Performance
- Enable tree shaking
- Compress assets
- Use CDN for static files

## Maintenance

### Regular Updates
- Keep dependencies updated
- Monitor crash reports
- Review analytics
- Update API keys quarterly

### Version Management
- Follow semantic versioning
- Maintain changelog
- Tag releases in Git

### Backup Strategy
- Regular Firestore backups
- Cloud Storage versioning
- Code repository backups

## Support and Monitoring

### Set Up Alerts
1. Billing alerts
2. Error rate alerts
3. Performance degradation
4. API quota warnings

### Monitoring Dashboards
1. User analytics
2. Issue resolution metrics
3. API usage
4. Performance metrics

## Rollback Strategy

### Android
- Keep previous APK/AAB versions
- Use staged rollout
- Monitor crash rates

### iOS
- Submit previous version if needed
- Use TestFlight for testing
- Phased release recommended

### Web
- Firebase Hosting supports rollback
- Keep previous builds
- Test in preview channel first
