import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/classification_result.dart';

class AIService {
  Future<ClassificationResult?> classifyImage(String imagePath) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.aiServerBaseUrl}${ApiConfig.classifyEndpoint}'),
      );

      request.files.add(await http.MultipartFile.fromPath('file', imagePath));

      final streamedResponse = await request.send().timeout(ApiConfig.aiTimeout);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        // Remap Flask API keys to match Flutter ClassificationResult model
        final localCnn = responseData['local_cnn_prediction'] as Map<String, dynamic>? ?? {};
        final gemini = responseData['gemini_prediction'] as Map<String, dynamic>? ?? {};

        return ClassificationResult.fromMap({
          'cnnPrediction': {
            'predictedClass': localCnn['classification'] ?? '',
            'confidence': localCnn['confidence'] ?? 0.0,
            'allPredictions': <String, double>{},
          },
          'geminiPrediction': {
            'wasteClassification': gemini['classification'] ?? '',
            'confidenceAssessment': '',
            'recyclingTips': gemini['suggestions'] ?? [],
            'environmentalImpact': '',
            'properDisposalMethod': '',
            'error': gemini['error'],
          },
        });
      }
      return null;
    } catch (e) {
      print('AI Classification failed: $e');
      return null;
    }
  }
}
