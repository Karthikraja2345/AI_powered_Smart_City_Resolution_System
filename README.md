# 🏙️ AI-Powered Smart City Issue Reporting & Resolution System

A comprehensive Flutter application for citizen-centric smart city issue reporting with AI-powered analysis, automatic categorization, and SLA-based resolution tracking.

## 📱 Features

### Citizen App
- 📸 Report issues with image/video + GPS location
- 🤖 AI-powered automatic issue detection & categorization
- 📍 Real-time GPS location tagging
- 🔔 Push notifications for status updates
- 📊 Live issue tracking (Submitted → In Progress → Resolved)
- 👍 Duplicate detection with upvote feature
- 📴 Offline reporting with auto-sync
- 🎨 Modern, accessible UI

### Authority Dashboard
- 🔐 Secure admin authentication
- 📥 AI-prioritized issue inbox
- 🎯 Automatic department assignment
- ⏱️ SLA monitoring with escalation alerts
- 📈 Department performance analytics
- 🗺️ Interactive maps & heatmaps
- 📅 Google Calendar integration
- ✅ Issue resolution workflow

## 🧠 AI Capabilities

- **Google Vision API**: Detect potholes, garbage, water leaks, broken streetlights
- **Gemini API**: Issue summarization, urgency prediction, risk scoring
- **Predictive Analytics**: Recurring issue detection, hotspot identification
- **Infrastructure Health Index**: Proactive maintenance insights

## 🏗️ Architecture

This project follows **Clean Architecture** principles:

```
lib/
├── core/                    # Core utilities and constants
├── data/                    # Data layer (repositories, datasources)
├── domain/                  # Business logic (entities, use cases)
├── presentation/            # UI layer (screens, widgets, providers)
└── main.dart               # Entry point
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>= 3.0.0)
- Firebase account
- Google Cloud account (for APIs)
- Android Studio / Xcode

### Setup

1. **Clone the repository**
```bash
git clone <repository-url>
cd smart_city
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Firebase Setup**
   - Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
   - Add Android/iOS apps to your Firebase project
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Place them in respective directories:
     - Android: `android/app/google-services.json`
     - iOS: `ios/Runner/GoogleService-Info.plist`

4. **Google Cloud APIs**
   - Enable Google Vision API
   - Enable Gemini API
   - Enable Google Maps API
   - Create API keys and add to `lib/core/config/api_config.dart`

5. **Configure API Keys**
   - Create `lib/core/config/api_config.dart` (see template below)
   - Add your API keys (never commit to version control)

6. **Run the app**
```bash
flutter run
```

### API Configuration Template

Create `lib/core/config/api_config.dart`:

```dart
class ApiConfig {
  static const String visionApiKey = 'YOUR_VISION_API_KEY';
  static const String geminiApiKey = 'YOUR_GEMINI_API_KEY';
  static const String mapsApiKey = 'YOUR_MAPS_API_KEY';
  static const String cloudRunBaseUrl = 'YOUR_CLOUD_RUN_URL';
}
```

## 📦 Tech Stack

- **Frontend**: Flutter (Dart)
- **State Management**: Riverpod
- **Backend**: Firebase (Auth, Firestore, Storage, Functions)
- **Cloud**: Google Cloud (Vision API, Gemini API, Cloud Run)
- **Maps**: Google Maps API
- **Analytics**: BigQuery, Looker Studio

## 🗂️ Database Schema

### Issues Collection
```
issues/
  {issueId}/
    - id: string
    - userId: string
    - title: string
    - description: string
    - category: string
    - urgency: string
    - status: string
    - location: GeoPoint
    - address: string
    - imageUrls: array
    - videoUrl: string
    - aiDetectionResult: map
    - assignedDepartment: string
    - slaDeadline: timestamp
    - createdAt: timestamp
    - updatedAt: timestamp
    - upvotes: number
    - duplicateOf: string
```

### Users Collection
```
users/
  {userId}/
    - id: string
    - email: string
    - name: string
    - phone: string
    - role: string (citizen/authority/admin)
    - department: string
    - createdAt: timestamp
```

## 🔐 Security

- Firebase Authentication for user management
- Firestore Security Rules for data access control
- API key restrictions and quotas
- Secure cloud function endpoints
- Input validation and sanitization

## 📊 Performance

- Lazy loading for images
- Pagination for issue lists
- Caching strategies
- Offline-first architecture
- Optimized API calls

## 🧪 Testing

```bash
# Run unit tests
flutter test

# Run integration tests
flutter test integration_test/

# Generate coverage
flutter test --coverage
```

## 📱 Build

### Android
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## 📄 License

This project is licensed under the MIT License.

## 👥 Contributors

Built with ❤️ by the Smart City Team

## 📞 Support

For issues and questions, please create an issue on GitHub.
