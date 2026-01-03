class AIDetectionResult {
  final String detectedCategory;
  final double confidence;
  final String description;
  final String urgency;
  final List<String> labels;
  final String? riskAssessment;

  AIDetectionResult({
    required this.detectedCategory,
    required this.confidence,
    required this.description,
    required this.urgency,
    required this.labels,
    this.riskAssessment,
  });

  factory AIDetectionResult.fromJson(Map<String, dynamic> json) {
    return AIDetectionResult(
      detectedCategory: json['detectedCategory'] ?? '',
      confidence: (json['confidence'] ?? 0).toDouble(),
      description: json['description'] ?? '',
      urgency: json['urgency'] ?? '',
      labels: List<String>.from(json['labels'] ?? []),
      riskAssessment: json['riskAssessment'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'detectedCategory': detectedCategory,
      'confidence': confidence,
      'description': description,
      'urgency': urgency,
      'labels': labels,
      'riskAssessment': riskAssessment,
    };
  }
}
