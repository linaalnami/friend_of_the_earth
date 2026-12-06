import 'package:flutter/material.dart';

class AppColors {
  // Tech Green Dark Palette
  static const Color background = Color(0xFF0B1512); // #0B1512
  static const Color surface = Color(0xFF0E1C17); // #0E1C17

  static const Color primary = Color(0xFF32E27A); // Neon Green #32E27A
  static const Color secondary = Color(0xFF1E8F5A); // #1E8F5A

  static const Color textPrimary = Color(0xFFEAF4EE); // #EAF4EE
  static const Color textSecondary = Color(0xFFA9B8AE); // Muted #A9B8AE

  static const Color error = Color(0xFFCF6679);
  static const Color success = Color(0xFF32E27A);

  static const Color glassColor = Color(0x1FFFFFFF); // White with ~12% opacity
  static const double glassBlur = 16.0;

  // Legacy/Functional Colors
  static const Color accent = secondary;
  static const Color danger = error;
  static const Color cardBackground = glassColor;
  static const Color white = Colors.white;

  // Recycling Bin Colors (Kept vibrant for visibility)
  static const Color binPlastic = Colors.orange;
  static const Color binPaper = Colors.blue;
  static const Color binGlass = Colors.green;
  static const Color binMetal = Colors.red;
  static const Color binOrganic = Colors.brown;
  static const Color binOther = Colors.grey;
}
