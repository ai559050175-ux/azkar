import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  // Brand
  static const primary = Color(0xFF1E6B7B); // فيروزي هادئ
  static const secondary = Color(0xFFC59B27); // ذهبي
  /// ذهبي أغمق للنص على الخلفية البيضاء (تباين 4.5:1).
  static const goldText = Color(0xFF8A6A0A);

  // Light
  static const lightBackground = Color(0xFFF7F9FC);
  static const lightCard = Colors.white;
  static const lightText = Color(0xFF1B2733);
  static const lightMuted = Color(0xFF6B7A89);

  // Dark
  static const darkBackground = Color(0xFF0F172A);
  static const darkCard = Color(0xFF1B263B);
  static const darkText = Color(0xFFE8EEF4);
  static const darkMuted = Color(0xFF94A3B8);
  static const darkPrimary = Color(0xFF4FA3B5); // أفتح قليلاً لتباين أفضل
}
