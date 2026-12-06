import 'package:flutter/material.dart';
import '../config/colors.dart';

class RecyclingTag extends StatelessWidget {
  final String label;
  final String colorName;

  const RecyclingTag({
    super.key,
    required this.label,
    required this.colorName,
  });

  Color _getColor() {
    switch (colorName.toLowerCase()) {
      case 'orange': return AppColors.binPlastic;
      case 'blue': return AppColors.binPaper;
      case 'green': return AppColors.binGlass;
      case 'red': return AppColors.binMetal;
      case 'brown': return AppColors.binOrganic;
      default: return AppColors.binOther;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.recycling, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
