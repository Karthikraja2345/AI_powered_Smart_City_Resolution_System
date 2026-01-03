import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/logger.dart';
import '../../domain/entities/issue.dart';
import '../../domain/entities/ai_detection_result.dart';
import '../services/vision_ai_service.dart';
import '../services/gemini_ai_service.dart';

class IssueRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final VisionAIService _visionService = VisionAIService();
  final GeminiAIService _geminiService = GeminiAIService();
  final Uuid _uuid = const Uuid();

  Future<Issue> createIssue({
    required String userId,
    required String title,
    required String description,
    required double latitude,
    required double longitude,
    required String address,
    required List<File> images,
    File? video,
  }) async {
    try {
      // Analyze first image with AI
      AIDetectionResult? aiResult;
      if (images.isNotEmpty) {
        aiResult = await _visionService.analyzeImage(images.first);
      }

      // Upload media files
      final imageUrls = await _uploadImages(images);
      final videoUrl = video != null ? await _uploadVideo(video) : null;

      // Create issue
      final issueId = _uuid.v4();
      final now = DateTime.now();

      final issue = Issue(
        id: issueId,
        userId: userId,
        title: title,
        description: description,
        category: aiResult?.detectedCategory ?? AppConstants.categoryOther,
        urgency: aiResult?.urgency ?? AppConstants.urgencyMedium,
        status: AppConstants.statusSubmitted,
        location: GeoPoint(latitude, longitude),
        address: address,
        imageUrls: imageUrls,
        videoUrl: videoUrl,
        aiDetectionResult: aiResult?.toJson(),
        assignedDepartment: _assignDepartment(aiResult?.detectedCategory),
        slaDeadline: _calculateSlaDeadline(aiResult?.urgency),
        createdAt: now,
        updatedAt: now,
      );

      await _firestore
          .collection(AppConstants.issuesCollection)
          .doc(issueId)
          .set(issue.toFirestore());

      AppLogger.info('Issue created: $issueId');
      return issue;
    } catch (e, stackTrace) {
      AppLogger.error('Error creating issue', e, stackTrace);
      throw ServerFailure('Failed to create issue');
    }
  }

  Future<List<String>> _uploadImages(List<File> images) async {
    final urls = <String>[];
    for (final image in images) {
      final url = await _uploadFile(image, 'images');
      urls.add(url);
    }
    return urls;
  }

  Future<String> _uploadVideo(File video) async {
    return await _uploadFile(video, 'videos');
  }

  Future<String> _uploadFile(File file, String folder) async {
    try {
      final fileName = '${_uuid.v4()}_${file.path.split('/').last}';
      final ref = _storage.ref().child('issues/$folder/$fileName');
      await ref.putFile(file);
      return await ref.getDownloadURL();
    } catch (e) {
      AppLogger.error('Error uploading file', e);
      throw StorageFailure('Failed to upload file');
    }
  }

  String? _assignDepartment(String? category) {
    switch (category) {
      case AppConstants.categoryPothole:
        return AppConstants.deptRoads;
      case AppConstants.categoryGarbage:
        return AppConstants.deptSanitation;
      case AppConstants.categoryWaterLeak:
        return AppConstants.deptWater;
      case AppConstants.categoryStreetlight:
        return AppConstants.deptElectricity;
      case AppConstants.categoryDamagedAsset:
        return AppConstants.deptPublicWorks;
      default:
        return null;
    }
  }

  DateTime _calculateSlaDeadline(String? urgency) {
    final now = DateTime.now();
    switch (urgency) {
      case AppConstants.urgencyCritical:
        return now.add(Duration(hours: AppConstants.slaCritical));
      case AppConstants.urgencyHigh:
        return now.add(Duration(hours: AppConstants.slaHigh));
      case AppConstants.urgencyMedium:
        return now.add(Duration(hours: AppConstants.slaMedium));
      default:
        return now.add(Duration(hours: AppConstants.slaLow));
    }
  }

  Stream<List<Issue>> getUserIssues(String userId) {
    return _firestore
        .collection(AppConstants.issuesCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Issue.fromFirestore(doc)).toList());
  }

  Stream<List<Issue>> getAllIssues({
    String? status,
    String? department,
    String? urgency,
  }) {
    Query query = _firestore.collection(AppConstants.issuesCollection);

    if (status != null) {
      query = query.where('status', isEqualTo: status);
    }
    if (department != null) {
      query = query.where('assignedDepartment', isEqualTo: department);
    }
    if (urgency != null) {
      query = query.where('urgency', isEqualTo: urgency);
    }

    return query.orderBy('createdAt', descending: true).snapshots().map(
        (snapshot) =>
            snapshot.docs.map((doc) => Issue.fromFirestore(doc)).toList());
  }

  Future<void> updateIssueStatus(String issueId, String status) async {
    try {
      await _firestore
          .collection(AppConstants.issuesCollection)
          .doc(issueId)
          .update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      AppLogger.info('Issue status updated: $issueId -> $status');
    } catch (e) {
      AppLogger.error('Error updating issue status', e);
      throw ServerFailure('Failed to update issue');
    }
  }

  Future<void> upvoteIssue(String issueId, String userId) async {
    try {
      await _firestore
          .collection(AppConstants.issuesCollection)
          .doc(issueId)
          .update({
        'upvotes': FieldValue.increment(1),
        'upvotedBy': FieldValue.arrayUnion([userId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      AppLogger.error('Error upvoting issue', e);
      throw ServerFailure('Failed to upvote issue');
    }
  }

  Future<Issue?> getIssue(String issueId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.issuesCollection)
          .doc(issueId)
          .get();

      if (doc.exists) {
        return Issue.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      AppLogger.error('Error getting issue', e);
      throw ServerFailure('Failed to load issue');
    }
  }
}
