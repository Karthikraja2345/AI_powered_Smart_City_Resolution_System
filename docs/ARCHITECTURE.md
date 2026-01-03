# Architecture Overview

## System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                      FLUTTER APP                             │
│                                                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │ Presentation │  │   Domain     │  │     Data     │     │
│  │    Layer     │→→│    Layer     │→→│    Layer     │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
│         ↑                 ↑                  ↑              │
│         │                 │                  │              │
│    ┌────┴─────┐      ┌───┴───┐         ┌───┴────┐        │
│    │ Riverpod │      │Models │         │Services│        │
│    │ Providers│      │Entities│         │  APIs  │        │
│    └──────────┘      └───────┘         └────────┘        │
└─────────────────────────────────────────────────────────────┘
                             │
                ┌────────────┼────────────┐
                │            │            │
        ┌───────▼──────┐ ┌──▼────┐ ┌────▼──────┐
        │   Firebase   │ │  AI   │ │  Google   │
        │   Services   │ │ APIs  │ │  Cloud    │
        │              │ │       │ │           │
        │ • Auth       │ │Vision│ │ • Maps    │
        │ • Firestore  │ │Gemini│ │ • Storage │
        │ • Storage    │ │      │ │ • Run     │
        │ • FCM        │ │      │ │           │
        └──────────────┘ └───────┘ └───────────┘
                             │
                    ┌────────┴────────┐
                    │   Analytics     │
                    │ • BigQuery      │
                    │ • Looker Studio │
                    └─────────────────┘
```

## Clean Architecture Layers

### 1. Presentation Layer
**Location:** `lib/presentation/`

**Responsibilities:**
- UI components (screens, widgets)
- State management (Riverpod providers)
- User interaction handling
- Navigation

**Components:**
- **Screens:** Full-page views
- **Widgets:** Reusable UI components
- **Providers:** State management with Riverpod

**Key Files:**
```
presentation/
├── screens/
│   ├── signin_screen.dart
│   ├── signup_screen.dart
│   ├── home_screen.dart
│   ├── report_issue_screen.dart
│   ├── dashboard_screen.dart
│   └── profile_screen.dart
├── widgets/
│   ├── issue_card.dart
│   └── loading_overlay.dart
└── providers/
    ├── auth_provider.dart
    ├── issue_provider.dart
    └── location_provider.dart
```

### 2. Domain Layer
**Location:** `lib/domain/`

**Responsibilities:**
- Business logic
- Entity definitions
- Use cases (optional)

**Components:**
- **Entities:** Core business models
- **Use Cases:** Business operations

**Key Files:**
```
domain/
└── entities/
    ├── user.dart
    ├── issue.dart
    ├── department.dart
    ├── location_data.dart
    └── ai_detection_result.dart
```

### 3. Data Layer
**Location:** `lib/data/`

**Responsibilities:**
- Data sources (API, local storage)
- Repository implementations
- Service integrations
- Data transformation

**Components:**
- **Repositories:** Data access abstraction
- **Services:** External API integrations
- **Data Sources:** Remote and local data

**Key Files:**
```
data/
├── repositories/
│   ├── auth_repository.dart
│   └── issue_repository.dart
└── services/
    ├── vision_ai_service.dart
    ├── gemini_ai_service.dart
    └── location_service.dart
```

### 4. Core Layer
**Location:** `lib/core/`

**Responsibilities:**
- Constants and configurations
- Utilities and helpers
- Theme and styling
- Error handling

**Key Files:**
```
core/
├── constants/
│   ├── app_constants.dart
│   └── app_strings.dart
├── config/
│   ├── api_config.dart
│   └── firebase_config.dart
├── theme/
│   └── app_theme.dart
├── utils/
│   ├── helpers.dart
│   └── logger.dart
├── errors/
│   └── failures.dart
└── services/
    ├── network_service.dart
    └── notification_service.dart
```

## Data Flow

### Issue Reporting Flow

```
User Action (Report Issue)
    ↓
ReportIssueScreen
    ↓
createIssueProvider (Riverpod)
    ↓
IssueRepository
    ↓
┌─────────────────┐
│ 1. Upload Images│ → Firebase Storage
│ 2. Analyze Image│ → Vision AI Service
│ 3. Get Urgency  │ → Gemini AI Service
│ 4. Assign Dept  │ → Business Logic
│ 5. Save Issue   │ → Firestore
└─────────────────┘
    ↓
Issue Stream Updates
    ↓
UI Refreshes Automatically
```

### Authentication Flow

```
User Input (Email/Password)
    ↓
SignInScreen
    ↓
signInProvider (Riverpod)
    ↓
AuthRepository
    ↓
Firebase Authentication
    ↓
authStateProvider updates
    ↓
App navigates to HomeScreen
```

## State Management with Riverpod

### Provider Types Used

1. **Provider:** Immutable data
```dart
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});
```

2. **StateNotifierProvider:** Mutable state
```dart
final signInProvider = StateNotifierProvider<SignInNotifier, AsyncValue<User?>>((ref) {
  return SignInNotifier(ref.read(authRepositoryProvider));
});
```

3. **StreamProvider:** Real-time data
```dart
final userIssuesProvider = StreamProvider.family<List<Issue>, String>((ref, userId) {
  return repository.getUserIssues(userId);
});
```

4. **FutureProvider:** Async operations
```dart
final currentUserProvider = FutureProvider<User?>((ref) async {
  // Load user data
});
```

## Database Schema

### Firestore Collections

#### Users Collection
```
users/{userId}
  - id: string
  - email: string
  - name: string
  - phone: string
  - role: string
  - department: string (optional)
  - createdAt: timestamp
  - fcmToken: string (optional)
```

#### Issues Collection
```
issues/{issueId}
  - id: string
  - userId: string
  - title: string
  - description: string
  - category: string
  - urgency: string
  - status: string
  - location: GeoPoint
  - address: string
  - imageUrls: array<string>
  - videoUrl: string (optional)
  - aiDetectionResult: map
  - assignedDepartment: string
  - slaDeadline: timestamp
  - createdAt: timestamp
  - updatedAt: timestamp
  - upvotes: number
  - duplicateOf: string (optional)
  - upvotedBy: array<string>
```

#### Departments Collection
```
departments/{deptId}
  - id: string
  - name: string
  - code: string
  - categories: array<string>
  - activeIssues: number
  - resolvedIssues: number
  - avgResolutionTime: number
```

## AI Integration Architecture

### Vision AI Service
**Purpose:** Image analysis and issue detection

**Process:**
1. Convert image to base64
2. Call Vision API with image data
3. Extract labels and objects
4. Categorize issue based on labels
5. Calculate confidence score
6. Predict initial urgency

**Categories Detected:**
- Potholes
- Garbage overflow
- Water leaks
- Broken streetlights
- Damaged assets

### Gemini AI Service
**Purpose:** Natural language understanding and insights

**Capabilities:**
1. Issue summarization
2. Urgency prediction refinement
3. Risk assessment
4. Recurring pattern analysis
5. Infrastructure health scoring

## API Integration

### Firebase Services

```dart
// Authentication
FirebaseAuth.instance.signInWithEmailAndPassword()

// Firestore
FirebaseFirestore.instance.collection('issues')

// Storage
FirebaseStorage.instance.ref('issues/images')

// Messaging
FirebaseMessaging.instance.getToken()
```

### Google Cloud APIs

```dart
// Vision API
POST https://vision.googleapis.com/v1/images:annotate

// Gemini API
POST https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent

// Geocoding
GET https://maps.googleapis.com/maps/api/geocode/json
```

## Security Architecture

### Authentication
- Firebase Authentication (Email/Password)
- JWT tokens for API calls
- Role-based access control

### Data Security
- Firestore Security Rules
- Storage Security Rules
- API key restrictions
- HTTPS only communication

### Privacy
- User data encryption
- PII handling compliance
- GDPR considerations
- Data retention policies

## Scalability Considerations

### Performance Optimizations
1. **Lazy Loading:** Images and lists
2. **Pagination:** Issue lists
3. **Caching:** API responses, images
4. **Indexing:** Firestore composite indexes
5. **CDN:** Static assets via Firebase Hosting

### Horizontal Scaling
- Cloud Run auto-scaling
- Firestore automatic scaling
- Cloud Storage distributed architecture
- Firebase Functions concurrent execution

### Cost Optimization
- API request caching
- Image compression
- Efficient queries
- Resource cleanup
- Quota monitoring

## Error Handling Strategy

### Error Types
```dart
- NetworkFailure: Connection issues
- AuthFailure: Authentication errors
- ServerFailure: Backend errors
- StorageFailure: File upload/download
- PermissionFailure: Device permissions
- ValidationFailure: Input validation
```

### Error Propagation
```
Service Layer (throw Exception)
    ↓
Repository Layer (catch & convert to Failure)
    ↓
Provider Layer (AsyncValue.error)
    ↓
UI Layer (show user-friendly message)
```

## Testing Strategy

### Unit Tests
- Business logic
- Utilities and helpers
- Data transformations

### Widget Tests
- Individual widgets
- Screen layouts
- User interactions

### Integration Tests
- End-to-end flows
- API integration
- Database operations

## Monitoring and Analytics

### Firebase Analytics
- User engagement
- Screen views
- Custom events

### Crashlytics
- Crash reporting
- Error tracking
- Performance monitoring

### Cloud Monitoring
- API latency
- Error rates
- Resource usage

## Future Enhancements

1. **Offline Support:** Hive/SQLite for local storage
2. **Real-time Chat:** Support tickets
3. **Video Analysis:** ML for video issues
4. **Predictive Maintenance:** ML models
5. **Citizen Engagement:** Gamification
6. **Multi-language:** i18n support
7. **Accessibility:** Screen reader support
8. **Dark Mode:** Theme switching

## Development Workflow

```
1. Feature Branch → 2. Development → 3. Testing → 4. Code Review → 5. Main Branch → 6. Staging → 7. Production
```

## Deployment Strategy

- **Development:** Firebase Hosting (dev environment)
- **Staging:** Cloud Run (staging environment)
- **Production:** Multi-region deployment
- **CI/CD:** GitHub Actions
- **Rollback:** Version control + Firebase versioning
