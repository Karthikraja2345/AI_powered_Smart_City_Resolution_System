# API Documentation

## Overview

This document describes all API integrations used in the Smart City application.

## Firebase APIs

### Authentication API

#### Sign In
```dart
Future<User> signIn(String email, String password)
```

**Description:** Authenticates user with email and password

**Parameters:**
- `email`: User email address
- `password`: User password

**Returns:** `User` object

**Errors:**
- `user-not-found`
- `wrong-password`
- `invalid-email`

#### Sign Up
```dart
Future<User> signUp({
  required String email,
  required String password,
  required String name,
  required String phone,
})
```

**Description:** Creates new user account

**Parameters:**
- `email`: User email
- `password`: User password (min 6 characters)
- `name`: Full name
- `phone`: 10-digit phone number

**Returns:** `User` object

**Errors:**
- `email-already-in-use`
- `weak-password`
- `invalid-email`

### Firestore API

#### Create Issue
```dart
Future<Issue> createIssue({
  required String userId,
  required String title,
  required String description,
  required double latitude,
  required double longitude,
  required String address,
  required List<File> images,
  File? video,
})
```

**Description:** Creates new issue with AI analysis

**Process:**
1. Upload images to Storage
2. Analyze with Vision AI
3. Predict urgency with Gemini
4. Auto-assign department
5. Save to Firestore

**Returns:** `Issue` object

#### Get User Issues
```dart
Stream<List<Issue>> getUserIssues(String userId)
```

**Description:** Real-time stream of user's issues

**Returns:** Stream of `Issue` list

#### Update Issue Status
```dart
Future<void> updateIssueStatus(String issueId, String status)
```

**Description:** Updates issue status

**Parameters:**
- `issueId`: Issue ID
- `status`: One of: submitted, in_progress, resolved, rejected

## Google Cloud Vision API

### Analyze Image

**Endpoint:**
```
POST https://vision.googleapis.com/v1/images:annotate?key={API_KEY}
```

**Request Body:**
```json
{
  "requests": [{
    "image": {
      "content": "BASE64_ENCODED_IMAGE"
    },
    "features": [
      {"type": "LABEL_DETECTION", "maxResults": 10},
      {"type": "OBJECT_LOCALIZATION", "maxResults": 10}
    ]
  }]
}
```

**Response:**
```json
{
  "responses": [{
    "labelAnnotations": [
      {
        "description": "Road",
        "score": 0.95
      }
    ]
  }]
}
```

**Implementation:**
```dart
Future<AIDetectionResult> analyzeImage(File imageFile)
```

**Returns:**
```dart
AIDetectionResult {
  detectedCategory: "pothole",
  confidence: 0.85,
  description: "Detected road damage",
  urgency: "high",
  labels: ["road", "damage", "crack"]
}
```

## Gemini API

### Generate Content

**Endpoint:**
```
POST https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent?key={API_KEY}
```

**Request Body:**
```json
{
  "contents": [{
    "parts": [{
      "text": "Your prompt here"
    }]
  }],
  "generationConfig": {
    "temperature": 0.7,
    "maxOutputTokens": 1024
  }
}
```

**Response:**
```json
{
  "candidates": [{
    "content": {
      "parts": [{
        "text": "Generated response"
      }]
    }
  }]
}
```

### Issue Summarization

**Implementation:**
```dart
Future<String> generateIssueSummary(Issue issue)
```

**Example Prompt:**
```
Summarize this civic issue in 2-3 concise sentences:

Category: pothole
Description: Large hole on Main Street causing traffic issues
Location: 123 Main St, City

Provide a clear, actionable summary for city authorities.
```

**Example Response:**
```
"A significant pothole on Main Street is causing traffic disruptions. 
The damage requires immediate attention to prevent vehicle damage and 
ensure public safety. Priority repair recommended."
```

### Urgency Prediction

**Implementation:**
```dart
Future<String> predictUrgency(
  String category,
  String description,
  List<String> aiLabels,
)
```

**Returns:** One of: `critical`, `high`, `medium`, `low`

### Risk Assessment

**Implementation:**
```dart
Future<String> generateRiskAssessment(Issue issue)
```

**Returns:** Risk assessment text (2-3 sentences)

### Infrastructure Health Index

**Implementation:**
```dart
Future<double> calculateInfrastructureHealthIndex(
  String department,
  List<Issue> recentIssues,
)
```

**Returns:** Health index from 0-100

## Google Maps API

### Geocoding

**Get Address from Coordinates:**
```dart
Future<String> getAddressFromCoordinates(
  double latitude,
  double longitude,
)
```

**Uses:** `geocoding` package

**Returns:** Formatted address string

### Current Location

**Get Device Location:**
```dart
Future<LocationData> getCurrentLocation()
```

**Returns:**
```dart
LocationData {
  latitude: 28.6139,
  longitude: 77.2090,
  address: "Connaught Place, New Delhi"
}
```

**Requires:** Location permissions

## Firebase Storage API

### Upload Image

**Implementation:**
```dart
Future<String> _uploadFile(File file, String folder)
```

**Path:** `issues/{folder}/{uuid}_{filename}`

**Returns:** Download URL

**Constraints:**
- Max image size: 5MB
- Max video size: 50MB
- Allowed types: image/*, video/*

## Firebase Cloud Messaging

### Get FCM Token

```dart
Future<String?> getToken()
```

**Returns:** FCM token for push notifications

### Send Notification

**Server-side (Cloud Functions):**
```javascript
admin.messaging().send({
  token: userToken,
  notification: {
    title: 'Issue Update',
    body: 'Your issue has been updated to In Progress'
  },
  data: {
    issueId: '123',
    status: 'in_progress'
  }
})
```

## Rate Limits

### Vision API
- **Free Tier:** 1,000 requests/month
- **Paid:** $1.50 per 1,000 units
- **Quota:** 1,800 requests/minute

### Gemini API
- **Free Tier:** 60 requests/minute
- **Rate Limit:** 60 RPM per user

### Maps API
- **Free Credit:** $200/month
- **Geocoding:** 40,000 requests/month free
- **Rate Limit:** 50 requests/second

### Firestore
- **Reads:** 50,000/day (free)
- **Writes:** 20,000/day (free)
- **Deletes:** 20,000/day (free)

## Error Handling

### Common Error Codes

**Vision API:**
- `400`: Invalid request
- `403`: Permission denied
- `429`: Quota exceeded
- `500`: Internal server error

**Gemini API:**
- `400`: Invalid request
- `403`: API key invalid
- `429`: Rate limit exceeded
- `500`: Server error

**Firebase:**
- `permission-denied`: Security rules block
- `unavailable`: Service temporarily down
- `deadline-exceeded`: Request timeout

### Error Handling Pattern

```dart
try {
  final result = await service.analyze(image);
  return result;
} on NetworkFailure catch (e) {
  AppLogger.error('Network error', e);
  throw NetworkFailure('Connection failed');
} on ServerFailure catch (e) {
  AppLogger.error('Server error', e);
  throw ServerFailure('Service unavailable');
} catch (e) {
  AppLogger.error('Unexpected error', e);
  throw Failure('An unexpected error occurred');
}
```

## Authentication Headers

### Firebase Requests
```dart
final idToken = await FirebaseAuth.instance.currentUser?.getIdToken();
headers: {
  'Authorization': 'Bearer $idToken',
  'Content-Type': 'application/json',
}
```

### Google Cloud Requests
```dart
headers: {
  'Content-Type': 'application/json',
}
// API key in URL parameter
```

## Testing APIs

### Test Vision API
```bash
curl -X POST \
  'https://vision.googleapis.com/v1/images:annotate?key=YOUR_KEY' \
  -H 'Content-Type: application/json' \
  -d @test_request.json
```

### Test Gemini API
```bash
curl -X POST \
  'https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent?key=YOUR_KEY' \
  -H 'Content-Type: application/json' \
  -d '{
    "contents": [{
      "parts": [{"text": "Hello"}]
    }]
  }'
```

## Best Practices

1. **Caching:** Cache API responses when possible
2. **Retry Logic:** Implement exponential backoff
3. **Timeout:** Set appropriate timeouts (30s default)
4. **Error Messages:** User-friendly error messages
5. **Logging:** Log all API calls for debugging
6. **Rate Limiting:** Implement client-side throttling
7. **Security:** Never expose API keys in client
8. **Monitoring:** Track API usage and errors

## API Configuration

All API keys should be stored in:
```
lib/core/config/api_config.dart
```

**Never commit this file to version control!**

Example:
```dart
class ApiConfig {
  static const String visionApiKey = 'AIza...';
  static const String geminiApiKey = 'AIza...';
  static const String mapsApiKey = 'AIza...';
}
```
