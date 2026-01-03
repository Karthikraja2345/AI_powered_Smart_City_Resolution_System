import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/issue.dart';
import '../../domain/entities/ai_detection_result.dart';
import '../../core/constants/app_constants.dart';

class MockIssueRepository {
  static final List<Issue> _mockIssues = [
    Issue(
      id: 'issue001',
      userId: 'user001',
      title: 'Large pothole on Main Street',
      description: 'Deep pothole causing traffic hazards near City Hall',
      category: AppConstants.categoryPothole,
      status: AppConstants.statusInProgress,
      urgency: AppConstants.urgencyHigh,
      location: const GeoPoint(40.7128, -74.0060),
      address: '123 Main Street, New York, NY',
      imageUrls: ['https://picsum.photos/400/300?random=1'],
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 1)),
      assignedDepartment: 'Roads & Infrastructure',
      upvotedBy: ['user002', 'user003'],
      upvotes: 2,
      slaDeadline: DateTime.now().add(const Duration(hours: 22)),
      aiDetectionResult: {
        'category': AppConstants.categoryPothole,
        'confidence': 0.92,
        'labels': ['pothole', 'road damage', 'asphalt'],
        'urgency': AppConstants.urgencyHigh,
      },
    ),
    Issue(
      id: 'issue002',
      userId: 'user001',
      title: 'Overflowing garbage bin',
      description: 'Garbage bin at Central Park is overflowing',
      category: AppConstants.categoryGarbage,
      status: AppConstants.statusSubmitted,
      urgency: AppConstants.urgencyMedium,
      location: const GeoPoint(40.7589, -73.9851),
      address: 'Central Park West, New York, NY',
      imageUrls: ['https://picsum.photos/400/300?random=2'],
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      assignedDepartment: 'Sanitation',
      upvotedBy: ['user004'],
      upvotes: 1,
      slaDeadline: DateTime.now().add(const Duration(days: 2)),
      aiDetectionResult: {
        'category': AppConstants.categoryGarbage,
        'confidence': 0.88,
        'labels': ['garbage', 'waste', 'overflow'],
        'urgency': AppConstants.urgencyMedium,
      },
    ),
    Issue(
      id: 'issue003',
      userId: 'user002',
      title: 'Streetlight not working',
      description: 'Streetlight at intersection is out',
      category: AppConstants.categoryStreetlight,
      status: AppConstants.statusResolved,
      urgency: AppConstants.urgencyLow,
      location: const GeoPoint(40.7580, -73.9855),
      address: '5th Avenue & 59th Street, New York, NY',
      imageUrls: ['https://picsum.photos/400/300?random=3'],
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      assignedDepartment: 'Electrical Services',
      upvotedBy: [],
      upvotes: 0,
      slaDeadline: DateTime.now().subtract(const Duration(days: 1)),
      aiDetectionResult: {
        'category': AppConstants.categoryStreetlight,
        'confidence': 0.95,
        'labels': ['streetlight', 'lighting', 'maintenance'],
        'urgency': AppConstants.urgencyLow,
      },
    ),
  ];

  Stream<List<Issue>> getUserIssues(String userId) async* {
    await Future.delayed(const Duration(milliseconds: 500));
    yield _mockIssues.where((issue) => issue.userId == userId).toList();
  }

  Stream<List<Issue>> getAllIssues() async* {
    await Future.delayed(const Duration(milliseconds: 500));
    yield _mockIssues;
  }

  Future<Issue> createIssue({
    required String userId,
    required String title,
    required String description,
    required List<File> images,
    required GeoPoint location,
    required String address,
  }) async {
    await Future.delayed(
        const Duration(seconds: 2)); // Simulate upload + AI analysis

    final newIssue = Issue(
      id: 'issue${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      title: title,
      description: description,
      category: AppConstants.categoryPothole, // Mock AI detection
      status: AppConstants.statusSubmitted,
      urgency: AppConstants.urgencyMedium,
      location: location,
      address: address,
      imageUrls: [
        'https://picsum.photos/400/300?random=${_mockIssues.length + 1}'
      ],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      assignedDepartment: 'Roads & Infrastructure',
      upvotedBy: [],
      upvotes: 0,
      slaDeadline: DateTime.now().add(const Duration(days: 3)),
      aiDetectionResult: {
        'category': AppConstants.categoryPothole,
        'confidence': 0.87,
        'labels': ['infrastructure', 'damage'],
        'urgency': AppConstants.urgencyMedium,
      },
    );

    _mockIssues.insert(0, newIssue);
    return newIssue;
  }

  Future<void> updateIssueStatus(String issueId, String status) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _mockIssues.indexWhere((i) => i.id == issueId);
    if (index != -1) {
      _mockIssues[index] = _mockIssues[index].copyWith(status: status);
    }
  }

  Future<void> upvoteIssue(String issueId, String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _mockIssues.indexWhere((i) => i.id == issueId);
    if (index != -1) {
      final upvotes = List<String>.from(_mockIssues[index].upvotedBy);
      if (!upvotes.contains(userId)) {
        upvotes.add(userId);
        _mockIssues[index] = _mockIssues[index].copyWith(upvotedBy: upvotes);
      }
    }
  }
}
