# Google Cloud APIs Setup Guide

## Prerequisites
- Google Cloud account
- Billing enabled
- Firebase project created

## Step 1: Create Google Cloud Project

1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Your Firebase project should already be linked
3. Enable billing for the project

## Step 2: Enable APIs

### Enable Google Vision API

1. Go to APIs & Services → Library
2. Search for "Cloud Vision API"
3. Click Enable

### Enable Gemini API

1. Go to APIs & Services → Library
2. Search for "Generative Language API"
3. Click Enable

### Enable Google Maps API

1. Search for "Maps SDK for Android"
2. Click Enable
3. Search for "Maps SDK for iOS"
4. Click Enable
5. Search for "Maps JavaScript API"
6. Click Enable
7. Search for "Geocoding API"
8. Click Enable

## Step 3: Create API Keys

### Create Restricted API Key

1. Go to APIs & Services → Credentials
2. Click "+ CREATE CREDENTIALS" → API key
3. Copy the API key immediately

### Restrict the API Key

1. Click on the newly created key
2. Under "Application restrictions":
   - For Mobile: Select "Android apps" or "iOS apps"
   - Add your package name/bundle ID
3. Under "API restrictions":
   - Select "Restrict key"
   - Choose:
     - Cloud Vision API
     - Generative Language API
     - Maps SDK for Android/iOS
     - Geocoding API
4. Click Save

### Create Separate Keys (Recommended)

Create separate keys for different purposes:
- Vision API Key
- Gemini API Key  
- Maps API Key (for each platform)

## Step 4: Configure API Keys in App

### Create api_config.dart

```bash
cp lib/core/config/api_config.dart.template lib/core/config/api_config.dart
```

### Update with your keys:

```dart
class ApiConfig {
  static const String visionApiKey = 'YOUR_VISION_API_KEY';
  static const String geminiApiKey = 'YOUR_GEMINI_API_KEY';
  static const String mapsApiKey = 'YOUR_MAPS_API_KEY';
}
```

### Add Maps API Key to Platform Files

#### Android (android/app/src/main/AndroidManifest.xml):
```xml
<manifest>
    <application>
        <meta-data
            android:name="com.google.android.geo.API_KEY"
            android:value="YOUR_MAPS_API_KEY"/>
    </application>
</manifest>
```

#### iOS (ios/Runner/AppDelegate.swift):
```swift
import GoogleMaps

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey("YOUR_MAPS_API_KEY")
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

## Step 5: Set Up Cloud Run (Backend)

### Create Cloud Run Service

1. Go to Cloud Run in Google Cloud Console
2. Click "CREATE SERVICE"
3. Configure:
   - Container image: Your backend image
   - Service name: `smart-city-backend`
   - Region: Choose closest region
   - Authentication: Require authentication
4. Create

### Update API Config

```dart
static const String cloudRunBaseUrl = 'https://your-service-url.run.app';
```

## Step 6: Test API Integration

### Test Vision API

```bash
curl -X POST \
  'https://vision.googleapis.com/v1/images:annotate?key=YOUR_API_KEY' \
  -H 'Content-Type: application/json' \
  -d '{
    "requests": [{
      "image": {"content": "BASE64_IMAGE"},
      "features": [{"type": "LABEL_DETECTION"}]
    }]
  }'
```

### Test Gemini API

```bash
curl -X POST \
  'https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent?key=YOUR_API_KEY' \
  -H 'Content-Type: application/json' \
  -d '{
    "contents": [{
      "parts": [{"text": "Hello"}]
    }]
  }'
```

## Step 7: Set Up Quotas and Monitoring

### Configure Quotas

1. Go to APIs & Services → Quotas
2. Set appropriate quotas for:
   - Vision API: 1000 requests/day (adjust as needed)
   - Gemini API: 60 requests/minute
   - Maps API: As per usage

### Enable Monitoring

1. Go to Monitoring
2. Create dashboards for:
   - API usage
   - Error rates
   - Latency
3. Set up alerts for quota limits

## Security Best Practices

1. **Never commit API keys to version control**
   - Add `api_config.dart` to `.gitignore`
   - Use environment variables for CI/CD

2. **Use API key restrictions**
   - Restrict by IP address (web)
   - Restrict by package name (mobile)
   - Restrict by API

3. **Rotate keys regularly**
   - Create new keys every 90 days
   - Delete old keys after migration

4. **Monitor usage**
   - Set up billing alerts
   - Review API usage regularly
   - Investigate unusual patterns

## Cost Optimization

### Vision API
- Free tier: 1000 units/month
- After: $1.50 per 1000 units

### Gemini API
- Free tier: 60 requests/minute
- Check latest pricing

### Maps API
- $200 monthly credit
- Dynamic Maps: $7 per 1000 loads
- Geocoding: $5 per 1000 requests

### Tips
- Cache API responses where possible
- Implement request throttling
- Use appropriate image sizes
- Batch requests when possible

## Troubleshooting

### API Key Not Working
- Verify key restrictions match your setup
- Check if API is enabled
- Wait a few minutes for changes to propagate

### Vision API Errors
- Verify image format (JPEG, PNG)
- Check image size (< 4MB recommended)
- Ensure base64 encoding is correct

### Gemini API Errors
- Check request format
- Verify model name: `gemini-pro`
- Review rate limits

### Maps API Not Loading
- Verify platform-specific configuration
- Check API key restrictions
- Ensure billing is enabled

## Next Steps
- Set up BigQuery for data analytics
- Configure Cloud Functions for serverless logic
- Implement Cloud Storage for large files
- Set up Looker Studio for visualizations
