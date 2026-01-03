import 'package:cloud_firestore/cloud_firestore.dart';

class Issue {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String category;
  final String urgency;
  final String status;
  final GeoPoint location;
  final String address;
  final List<String> imageUrls;
  final String? videoUrl;
  final Map<String, dynamic>? aiDetectionResult;
  final String? assignedDepartment;
  final DateTime? slaDeadline;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int upvotes;
  final String? duplicateOf;
  final List<String> upvotedBy;

  Issue({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.category,
    required this.urgency,
    required this.status,
    required this.location,
    required this.address,
    required this.imageUrls,
    this.videoUrl,
    this.aiDetectionResult,
    this.assignedDepartment,
    this.slaDeadline,
    required this.createdAt,
    required this.updatedAt,
    this.upvotes = 0,
    this.duplicateOf,
    this.upvotedBy = const [],
  });

  factory Issue.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Issue(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      urgency: data['urgency'] ?? '',
      status: data['status'] ?? '',
      location: data['location'] ?? const GeoPoint(0, 0),
      address: data['address'] ?? '',
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      videoUrl: data['videoUrl'],
      aiDetectionResult: data['aiDetectionResult'],
      assignedDepartment: data['assignedDepartment'],
      slaDeadline: data['slaDeadline'] != null
          ? (data['slaDeadline'] as Timestamp).toDate()
          : null,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      upvotes: data['upvotes'] ?? 0,
      duplicateOf: data['duplicateOf'],
      upvotedBy: List<String>.from(data['upvotedBy'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'description': description,
      'category': category,
      'urgency': urgency,
      'status': status,
      'location': location,
      'address': address,
      'imageUrls': imageUrls,
      'videoUrl': videoUrl,
      'aiDetectionResult': aiDetectionResult,
      'assignedDepartment': assignedDepartment,
      'slaDeadline':
          slaDeadline != null ? Timestamp.fromDate(slaDeadline!) : null,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'upvotes': upvotes,
      'duplicateOf': duplicateOf,
      'upvotedBy': upvotedBy,
    };
  }

  Issue copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    String? category,
    String? urgency,
    String? status,
    GeoPoint? location,
    String? address,
    List<String>? imageUrls,
    String? videoUrl,
    Map<String, dynamic>? aiDetectionResult,
    String? assignedDepartment,
    DateTime? slaDeadline,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? upvotes,
    String? duplicateOf,
    List<String>? upvotedBy,
  }) {
    return Issue(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      urgency: urgency ?? this.urgency,
      status: status ?? this.status,
      location: location ?? this.location,
      address: address ?? this.address,
      imageUrls: imageUrls ?? this.imageUrls,
      videoUrl: videoUrl ?? this.videoUrl,
      aiDetectionResult: aiDetectionResult ?? this.aiDetectionResult,
      assignedDepartment: assignedDepartment ?? this.assignedDepartment,
      slaDeadline: slaDeadline ?? this.slaDeadline,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      upvotes: upvotes ?? this.upvotes,
      duplicateOf: duplicateOf ?? this.duplicateOf,
      upvotedBy: upvotedBy ?? this.upvotedBy,
    );
  }
}
