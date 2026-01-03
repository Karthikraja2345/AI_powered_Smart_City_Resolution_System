import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../core/config/api_config.dart';
import '../../core/utils/logger.dart';
import '../../domain/entities/ai_detection_result.dart';

class VisionAIService {
  Future<AIDetectionResult> analyzeImage(File imageFile) async {
    try {
      // Read image as base64
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);

      // Prepare request
      final url = '${ApiConfig.visionApiUrl}?key=${ApiConfig.visionApiKey}';
      final body = jsonEncode({
        'requests': [
          {
            'image': {'content': base64Image},
            'features': [
              {'type': 'LABEL_DETECTION', 'maxResults': 10},
              {'type': 'OBJECT_LOCALIZATION', 'maxResults': 10},
              {'type': 'IMAGE_PROPERTIES'},
            ]
          }
        ]
      });

      // Make API call
      final response = await http
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(Duration(seconds: ApiConfig.apiTimeout));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return _processVisionResponse(data);
      } else {
        AppLogger.error('Vision API error: ${response.statusCode}');
        throw Exception('Failed to analyze image');
      }
    } catch (e, stackTrace) {
      AppLogger.error('Vision AI Service error', e, stackTrace);
      rethrow;
    }
  }

  AIDetectionResult _processVisionResponse(Map<String, dynamic> data) {
    try {
      final responses = data['responses'] as List;
      if (responses.isEmpty) {
        throw Exception('No response from Vision API');
      }

      final response = responses[0];
      final labels = _extractLabels(response);
      final category = _categorizeIssue(labels);
      final confidence = _calculateConfidence(response);

      return AIDetectionResult(
        detectedCategory: category,
        confidence: confidence,
        description: _generateDescription(labels, category),
        urgency: _predictUrgency(category, confidence),
        labels: labels,
      );
    } catch (e) {
      AppLogger.error('Error processing Vision API response', e);
      rethrow;
    }
  }

  List<String> _extractLabels(Map<String, dynamic> response) {
    final labelAnnotations = response['labelAnnotations'] as List? ?? [];
    return labelAnnotations
        .map((label) => label['description'] as String)
        .toList();
  }

  String _categorizeIssue(List<String> labels) {
    final labelsLower = labels.map((l) => l.toLowerCase()).toList();

    // Pothole detection
    if (labelsLower.any((l) =>
        l.contains('road') ||
        l.contains('asphalt') ||
        l.contains('crack') ||
        l.contains('damage') ||
        l.contains('hole'))) {
      return 'pothole';
    }

    // Garbage detection
    if (labelsLower.any((l) =>
        l.contains('trash') ||
        l.contains('garbage') ||
        l.contains('waste') ||
        l.contains('litter') ||
        l.contains('dump'))) {
      return 'garbage';
    }

    // Water leak detection
    if (labelsLower.any((l) =>
        l.contains('water') ||
        l.contains('leak') ||
        l.contains('pipe') ||
        l.contains('flooding') ||
        l.contains('overflow'))) {
      return 'water_leak';
    }

    // Streetlight detection
    if (labelsLower.any((l) =>
        l.contains('light') ||
        l.contains('lamp') ||
        l.contains('street') ||
        l.contains('pole') ||
        l.contains('bulb'))) {
      return 'streetlight';
    }

    // Damaged asset detection
    if (labelsLower.any((l) =>
        l.contains('broken') ||
        l.contains('damaged') ||
        l.contains('vandalism') ||
        l.contains('graffiti'))) {
      return 'damaged_asset';
    }

    return 'other';
  }

  double _calculateConfidence(Map<String, dynamic> response) {
    final labelAnnotations = response['labelAnnotations'] as List? ?? [];
    if (labelAnnotations.isEmpty) return 0.0;

    final scores = labelAnnotations
        .take(5)
        .map((label) => (label['score'] as num).toDouble())
        .toList();

    return scores.reduce((a, b) => a + b) / scores.length;
  }

  String _generateDescription(List<String> labels, String category) {
    final topLabels = labels.take(3).join(', ');

    switch (category) {
      case 'pothole':
        return 'Detected road damage: $topLabels';
      case 'garbage':
        return 'Detected waste management issue: $topLabels';
      case 'water_leak':
        return 'Detected water-related issue: $topLabels';
      case 'streetlight':
        return 'Detected lighting issue: $topLabels';
      case 'damaged_asset':
        return 'Detected damaged public property: $topLabels';
      default:
        return 'Detected: $topLabels';
    }
  }

  String _predictUrgency(String category, double confidence) {
    if (confidence > 0.8) {
      if (category == 'water_leak' || category == 'pothole') {
        return 'high';
      } else if (category == 'streetlight' || category == 'damaged_asset') {
        return 'medium';
      }
    }

    if (confidence > 0.6) {
      return 'medium';
    }

    return 'low';
  }
}
