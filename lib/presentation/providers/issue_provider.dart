import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/repositories/mock_issue_repository.dart';
import '../../domain/entities/issue.dart';

// Mock Issue Repository Provider
final issueRepositoryProvider = Provider<MockIssueRepository>((ref) {
  return MockIssueRepository();
});

// User Issues Provider
final userIssuesProvider =
    StreamProvider.family<List<Issue>, String>((ref, userId) {
  final repository = ref.watch(issueRepositoryProvider);
  return repository.getUserIssues(userId);
});

// All Issues Provider (for admin/authority)
final allIssuesProvider = StreamProvider.autoDispose<List<Issue>>((ref) {
  final repository = ref.watch(issueRepositoryProvider);
  return repository.getAllIssues();
});

// Create Issue Provider
final createIssueProvider =
    StateNotifierProvider<CreateIssueNotifier, AsyncValue<Issue?>>((ref) {
  return CreateIssueNotifier(ref.read(issueRepositoryProvider));
});

class CreateIssueNotifier extends StateNotifier<AsyncValue<Issue?>> {
  final MockIssueRepository _repository;

  CreateIssueNotifier(this._repository) : super(const AsyncValue.data(null));

  Future<void> createIssue({
    required String userId,
    required String title,
    required String description,
    required GeoPoint location,
    required String address,
    required List<File> images,
    File? video,
  }) async {
    state = const AsyncValue.loading();
    try {
      final issue = await _repository.createIssue(
        userId: userId,
        title: title,
        description: description,
        location: location,
        address: address,
        images: images,
      );
      state = AsyncValue.data(issue);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  void reset() {
    state = const AsyncValue.data(null);
  }
}

// Update Issue Status Provider
final updateIssueStatusProvider = Provider<UpdateIssueStatusService>((ref) {
  return UpdateIssueStatusService(ref.read(issueRepositoryProvider));
});

class UpdateIssueStatusService {
  final MockIssueRepository _repository;

  UpdateIssueStatusService(this._repository);

  Future<void> updateStatus(String issueId, String status) async {
    await _repository.updateIssueStatus(issueId, status);
  }

  Future<void> upvoteIssue(String issueId, String userId) async {
    await _repository.upvoteIssue(issueId, userId);
  }
}
