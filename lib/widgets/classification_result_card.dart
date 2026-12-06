import 'package:flutter/material.dart';
import '../models/classification_result.dart';
import '../config/colors.dart';
import 'confidence_indicator.dart';
import 'suggestions_list.dart';

class ClassificationResultCard extends StatelessWidget {
  final ClassificationResult? result;
  final bool isLoading;
  final String? errorMessage;

  const ClassificationResultCard({
    super.key,
    this.result,
    this.isLoading = false,
    this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Analyzing image with AI...'),
            ],
          ),
        ),
      );
    }

    if (errorMessage != null) {
      return Card(
        color: Colors.red[50],
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.red),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (result == null) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Icon(Icons.auto_awesome, color: AppColors.primary),
                SizedBox(width: 8),
                Text(
                  'AI Classification Result',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // CNN Category
            Row(
              children: [
                _getCategoryIcon(result!.cnnPrediction.predictedClass),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Detected Material',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        result!.cnnPrediction.predictedClass,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Confidence Indicator (CNN)
            // ConfidenceIndicator(
            //   confidence: result!.cnnPrediction.confidence,
            //   label: 'CNN Confidence',
            // ),
            const Divider(height: 32),
            
            // Gemini Details
            if (result!.geminiPrediction.wasteClassification.isNotEmpty) ...[
              const Text(
                'Detailed Analysis',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                result!.geminiPrediction.wasteClassification,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
            ],

            if (result!.geminiPrediction.recyclingTips.isNotEmpty) ...[
              const Text(
                'Suggestions & Tips',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              SuggestionsList(tips: result!.geminiPrediction.recyclingTips),
            ],

            // Show Gemini error if present
            if (result!.geminiPrediction.error != null && result!.geminiPrediction.error!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Gemini analysis unavailable: ${result!.geminiPrediction.error}',
                        style: const TextStyle(fontSize: 12, color: Colors.orange),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _getCategoryIcon(String category) {
    IconData iconData;
    Color iconColor;

    final catLower = category.toLowerCase();
    if (catLower.contains('plastic')) {
      iconData = Icons.local_drink;
      iconColor = Colors.orange;
    } else if (catLower.contains('paper') || catLower.contains('cardboard')) {
      iconData = Icons.description;
      iconColor = Colors.blue;
    } else if (catLower.contains('glass')) {
      iconData = Icons.wine_bar;
      iconColor = Colors.cyan;
    } else if (catLower.contains('metal')) {
      iconData = Icons.memory;
      iconColor = Colors.grey;
    } else if (catLower.contains('organic') || catLower.contains('food')) {
      iconData = Icons.apple;
      iconColor = Colors.green;
    } else {
      iconData = Icons.delete_outline;
      iconColor = Colors.brown;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(iconData, color: iconColor, size: 28),
    );
  }
}
