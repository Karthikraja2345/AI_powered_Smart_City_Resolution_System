import 'package:cloud_firestore/cloud_firestore.dart';

class Department {
  final String id;
  final String name;
  final String code;
  final List<String> categories;
  final int activeIssues;
  final int resolvedIssues;
  final double avgResolutionTime;

  Department({
    required this.id,
    required this.name,
    required this.code,
    required this.categories,
    this.activeIssues = 0,
    this.resolvedIssues = 0,
    this.avgResolutionTime = 0,
  });

  factory Department.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Department(
      id: doc.id,
      name: data['name'] ?? '',
      code: data['code'] ?? '',
      categories: List<String>.from(data['categories'] ?? []),
      activeIssues: data['activeIssues'] ?? 0,
      resolvedIssues: data['resolvedIssues'] ?? 0,
      avgResolutionTime: (data['avgResolutionTime'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'code': code,
      'categories': categories,
      'activeIssues': activeIssues,
      'resolvedIssues': resolvedIssues,
      'avgResolutionTime': avgResolutionTime,
    };
  }
}
