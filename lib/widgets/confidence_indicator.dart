import 'package:flutter/material.dart';
import '../config/colors.dart';

class ConfidenceIndicator extends StatelessWidget {
  final double confidence;
  final String label;

  const ConfidenceIndicator({
    super.key,
    required this.confidence,
    this.label = 'Confidence',
  });

  @override
  Widget build(BuildContext context) {
    Color indicatorColor;
    if (confidence >= 0.8) {
      indicatorColor = Colors.green;
    } else if (confidence >= 0.5) {
      indicatorColor = Colors.orange;
    } else {
      indicatorColor = Colors.red;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              '${(confidence * 100).toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: indicatorColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: confidence,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(indicatorColor),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}
