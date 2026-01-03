import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppStrings {
  // App
  static const String appName = 'Smart City';
  static const String tagline = 'Report. Track. Resolve.';

  // Auth
  static const String signIn = 'Sign In';
  static const String signUp = 'Sign Up';
  static const String signOut = 'Sign Out';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm Password';
  static const String fullName = 'Full Name';
  static const String phone = 'Phone Number';
  static const String forgotPassword = 'Forgot Password?';
  static const String resetPassword = 'Reset Password';

  // Home
  static const String reportIssue = 'Report Issue';
  static const String myIssues = 'My Issues';
  static const String dashboard = 'Dashboard';
  static const String profile = 'Profile';

  // Issue Reporting
  static const String takePhoto = 'Take Photo';
  static const String choosePhoto = 'Choose from Gallery';
  static const String recordVideo = 'Record Video';
  static const String issueTitle = 'Issue Title';
  static const String issueDescription = 'Describe the issue';
  static const String location = 'Location';
  static const String useCurrentLocation = 'Use Current Location';
  static const String submit = 'Submit';
  static const String analyzing = 'Analyzing...';

  // Issue Categories
  static const String pothole = 'Pothole';
  static const String garbage = 'Garbage Overflow';
  static const String waterLeak = 'Water Leak';
  static const String streetlight = 'Broken Streetlight';
  static const String damagedAsset = 'Damaged Public Asset';
  static const String other = 'Other';

  // Status
  static const String submitted = 'Submitted';
  static const String inProgress = 'In Progress';
  static const String resolved = 'Resolved';
  static const String rejected = 'Rejected';

  // Urgency
  static const String critical = 'Critical';
  static const String high = 'High';
  static const String medium = 'Medium';
  static const String low = 'Low';

  // Messages
  static const String issueReportedSuccess = 'Issue reported successfully!';
  static const String issueUpdatedSuccess = 'Issue updated successfully!';
  static const String errorOccurred = 'An error occurred. Please try again.';
  static const String noIssuesFound = 'No issues found';
  static const String loading = 'Loading...';

  // Departments
  static const String roads = 'Roads & Infrastructure';
  static const String sanitation = 'Sanitation';
  static const String water = 'Water Supply';
  static const String electricity = 'Electricity';
  static const String publicWorks = 'Public Works';
}

class AppIcons {
  static const IconData pothole = Icons.warning_amber_rounded;
  static const IconData garbage = Icons.delete_outline;
  static const IconData waterLeak = Icons.water_drop_outlined;
  static const IconData streetlight = Icons.lightbulb_outline;
  static const IconData damagedAsset = Icons.broken_image_outlined;
  static const IconData other = Icons.more_horiz;

  static const IconData home = Icons.home_outlined;
  static const IconData report = Icons.add_circle_outline;
  static const IconData myIssues = Icons.list_alt;
  static const IconData dashboard = Icons.dashboard_outlined;
  static const IconData profile = Icons.person_outline;

  static const IconData location = Icons.location_on_outlined;
  static const IconData camera = Icons.camera_alt_outlined;
  static const IconData gallery = Icons.photo_library_outlined;
  static const IconData video = Icons.videocam_outlined;

  static IconData getUrgencyIcon(String urgency) {
    switch (urgency) {
      case 'critical':
        return Icons.warning;
      case 'high':
        return Icons.error_outline;
      case 'medium':
        return Icons.info_outline;
      case 'low':
        return Icons.check_circle_outline;
      default:
        return Icons.help_outline;
    }
  }

  static Color getUrgencyColor(String urgency) {
    switch (urgency) {
      case 'critical':
        return AppColors.urgencyCritical;
      case 'high':
        return AppColors.urgencyHigh;
      case 'medium':
        return AppColors.urgencyMedium;
      case 'low':
        return AppColors.urgencyLow;
      default:
        return AppColors.textSecondary;
    }
  }

  static IconData getCategoryIcon(String category) {
    switch (category) {
      case 'pothole':
        return pothole;
      case 'garbage':
        return garbage;
      case 'water_leak':
        return waterLeak;
      case 'streetlight':
        return streetlight;
      case 'damaged_asset':
        return damagedAsset;
      default:
        return other;
    }
  }

  static Color getCategoryColor(String category) {
    switch (category) {
      case 'pothole':
        return AppColors.categoryPothole;
      case 'garbage':
        return AppColors.categoryGarbage;
      case 'water_leak':
        return AppColors.categoryWaterLeak;
      case 'streetlight':
        return AppColors.categoryStreetlight;
      case 'damaged_asset':
        return AppColors.categoryDamagedAsset;
      default:
        return AppColors.categoryOther;
    }
  }
}
