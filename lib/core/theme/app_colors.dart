import 'package:flutter/material.dart';

class AppColors {
  // Primary Brand Colors
  static const Color primary = Color(0xFF00D09E);
  static const Color primaryDark = Color(0xFF00A87E);
  static const Color primaryLight = Color(0xFFE0FBF4);

  // Dark Theme
  static const Color darkBg = Color(0xFF0E3E3E);
  static const Color darkCard = Color(0xFF1A5050);

  // Light Theme
  static const Color lightBg = Color(0xFFF5F5F5);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color softGreen = Color(0xFFF1FDF9);

  // Text Colors
  static const Color textDark = Color(0xFF0E3E3E);
  static const Color textMedium = Color(0xFF637074);
  static const Color textLight = Color(0xFFA0AEB2);

  // Status Colors
  static const Color income = Color(0xFF00D09E);
  static const Color expense = Color(0xFFFF6B6B);
  static const Color warning = Color(0xFFFFB344);
  static const Color info = Color(0xFF50B5FF);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF00D09E), Color(0xFF00A87E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF0E3E3E), Color(0xFF1A5050)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Category Colors
  static const List<Color> categoryColors = [
    Color(0xFF00D09E),
    Color(0xFF50B5FF),
    Color(0xFFFF6B6B),
    Color(0xFFFFB344),
    Color(0xFFAB7BFF),
    Color(0xFFFF87B2),
    Color(0xFF5CC8FF),
    Color(0xFF78DD72),
  ];
}
