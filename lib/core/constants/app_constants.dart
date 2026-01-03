// Core Constants
class AppConstants {
  // App Info
  static const String appName = 'Smart City';
  static const String appVersion = '1.0.0';

  // Firebase Collections
  static const String issuesCollection = 'issues';
  static const String usersCollection = 'users';
  static const String departmentsCollection = 'departments';
  static const String notificationsCollection = 'notifications';

  // Issue Status
  static const String statusSubmitted = 'submitted';
  static const String statusInProgress = 'in_progress';
  static const String statusResolved = 'resolved';
  static const String statusRejected = 'rejected';

  // Issue Categories
  static const String categoryPothole = 'pothole';
  static const String categoryGarbage = 'garbage';
  static const String categoryWaterLeak = 'water_leak';
  static const String categoryStreetlight = 'streetlight';
  static const String categoryDamagedAsset = 'damaged_asset';
  static const String categoryOther = 'other';

  // Urgency Levels
  static const String urgencyCritical = 'critical';
  static const String urgencyHigh = 'high';
  static const String urgencyMedium = 'medium';
  static const String urgencyLow = 'low';

  // User Roles
  static const String roleCitizen = 'citizen';
  static const String roleAuthority = 'authority';
  static const String roleAdmin = 'admin';

  // Departments
  static const String deptRoads = 'roads';
  static const String deptSanitation = 'sanitation';
  static const String deptWater = 'water';
  static const String deptElectricity = 'electricity';
  static const String deptPublicWorks = 'public_works';

  // SLA (in hours)
  static const int slaCritical = 4;
  static const int slaHigh = 24;
  static const int slaMedium = 72;
  static const int slaLow = 168;

  // Map
  static const double defaultZoom = 14.0;
  static const double defaultLatitude = 28.6139;
  static const double defaultLongitude = 77.2090;

  // Pagination
  static const int issuesPerPage = 20;

  // Image/Video
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const int maxVideoSize = 50 * 1024 * 1024; // 50MB
  static const int imageQuality = 85;
}
