import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config/api_config.dart';
import '../../core/utils/logger.dart';
import '../../domain/entities/issue.dart';

class GeminiAIService {
  Future<String> generateIssueSummary(Issue issue) async {
    try {
      final prompt = _buildSummaryPrompt(issue);
      final response = await _callGeminiAPI(prompt);
      return response;
    } catch (e, stackTrace) {
      AppLogger.error('Gemini AI Service error', e, stackTrace);
      return 'Unable to generate summary';
    }
  }

  Future<String> predictUrgency(
    String category,
    String description,
    List<String> aiLabels,
  ) async {
    try {
      final prompt = '''
Analyze the following civic issue and predict its urgency level (critical, high, medium, or low):

Category: $category
Description: $description
AI Labels: ${aiLabels.join(', ')}

Consider:
1. Public safety risk
2. Impact on daily life
3. Potential for escalation
4. Number of people affected

Respond with only one word: critical, high, medium, or low.
''';

      final response = await _callGeminiAPI(prompt);
      return _extractUrgency(response);
    } catch (e) {
      AppLogger.error('Error predicting urgency', e);
      return 'medium';
    }
  }

  Future<String> generateRiskAssessment(Issue issue) async {
    try {
      final prompt = '''
Assess the risk and potential impact of this civic issue:

Category: ${issue.category}
Description: ${issue.description}
Location: ${issue.address}
Urgency: ${issue.urgency}

Provide a brief risk assessment (2-3 sentences) covering:
1. Immediate risks
2. Potential consequences if unresolved
3. Recommended action priority
''';

      final response = await _callGeminiAPI(prompt);
      return response;
    } catch (e) {
      AppLogger.error('Error generating risk assessment', e);
      return 'Risk assessment unavailable';
    }
  }

  Future<Map<String, dynamic>> predictRecurringIssues(
    List<Issue> historicalIssues,
  ) async {
    try {
      final issuesSummary = historicalIssues
          .take(50)
          .map((i) => '${i.category} at ${i.address}')
          .join('\n');

      final prompt = '''
Analyze these historical civic issues and identify patterns:

$issuesSummary

Provide insights on:
1. Most common issue types
2. Problem hotspots (locations)
3. Seasonal patterns
4. Predictive recommendations

Format as JSON with keys: commonIssues, hotspots, patterns, recommendations
''';

      final response = await _callGeminiAPI(prompt);
      return jsonDecode(response);
    } catch (e) {
      AppLogger.error('Error predicting recurring issues', e);
      return {};
    }
  }

  Future<double> calculateInfrastructureHealthIndex(
    String department,
    List<Issue> recentIssues,
  ) async {
    try {
      final stats = _calculateIssueStats(recentIssues);
      final prompt = '''
Calculate infrastructure health index (0-100) for $department department:

Total Issues: ${stats['total']}
Critical: ${stats['critical']}
High: ${stats['high']}
Resolved: ${stats['resolved']}
Avg Resolution Time: ${stats['avgResolutionTime']} hours

Respond with only a number between 0-100.
''';

      final response = await _callGeminiAPI(prompt);
      final index = double.tryParse(response.trim()) ?? 50.0;
      return index.clamp(0.0, 100.0);
    } catch (e) {
      AppLogger.error('Error calculating health index', e);
      return 50.0;
    }
  }

  Future<String> _callGeminiAPI(String prompt) async {
    final url = '${ApiConfig.geminiApiUrl}?key=${ApiConfig.geminiApiKey}';
    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': prompt}
          ]
        }
      ],
      'generationConfig': {
        'temperature': 0.7,
        'maxOutputTokens': 1024,
      }
    });

    final response = await http
        .post(
          Uri.parse(url),
          headers: {'Content-Type': 'application/json'},
          body: body,
        )
        .timeout(Duration(seconds: ApiConfig.apiTimeout));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final candidates = data['candidates'] as List;
      if (candidates.isNotEmpty) {
        final content = candidates[0]['content'];
        final parts = content['parts'] as List;
        if (parts.isNotEmpty) {
          return parts[0]['text'] as String;
        }
      }
      throw Exception('No response from Gemini API');
    } else {
      AppLogger.error('Gemini API error: ${response.statusCode}');
      throw Exception('Failed to call Gemini API');
    }
  }

  String _buildSummaryPrompt(Issue issue) {
    return '''
Summarize this civic issue in 2-3 concise sentences:

Category: ${issue.category}
Description: ${issue.description}
Location: ${issue.address}
AI Detection: ${issue.aiDetectionResult?['description'] ?? 'N/A'}

Provide a clear, actionable summary for city authorities.
''';
  }

  String _extractUrgency(String response) {
    final normalized = response.toLowerCase().trim();
    if (normalized.contains('critical')) return 'critical';
    if (normalized.contains('high')) return 'high';
    if (normalized.contains('low')) return 'low';
    return 'medium';
  }

  Map<String, dynamic> _calculateIssueStats(List<Issue> issues) {
    final total = issues.length;
    final critical = issues.where((i) => i.urgency == 'critical').length;
    final high = issues.where((i) => i.urgency == 'high').length;
    final resolved = issues.where((i) => i.status == 'resolved').length;

    return {
      'total': total,
      'critical': critical,
      'high': high,
      'resolved': resolved,
      'avgResolutionTime': 24, // Simplified
    };
  }
}
