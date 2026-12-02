import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  /// خط الآيات (عثماني). يُضاف لاحقاً كملف في assets/fonts وتسجيله في pubspec.
  static const quranFontFamily =
      'UthmanicHafs'; // مُسجَّل في pubspec بملف Amiri Quran (OFL)

  static ThemeData get light => _build(
    brightness: Brightness.light,
    scheme:
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          surface: AppColors.lightCard,
          onSurface: AppColors.lightText,
        ),
    background: AppColors.lightBackground,
    card: AppColors.lightCard,
  );

  static ThemeData get dark => _build(
    brightness: Brightness.dark,
    scheme:
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.darkPrimary,
          secondary: AppColors.secondary,
          surface: AppColors.darkCard,
          onSurface: AppColors.darkText,
        ),
    background: AppColors.darkBackground,
    card: AppColors.darkCard,
  );

  static ThemeData _build({
    required Brightness brightness,
    required ColorScheme scheme,
    required Color background,
    required Color card,
  }) {
    final base = ThemeData(brightness: brightness, colorScheme: scheme);
    final textTheme = base.textTheme.apply(
      fontFamily: 'Cairo',
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );

    return base.copyWith(
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: brightness == Brightness.light ? 1 : 0,
        shadowColor: Colors.black12,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        indicatorColor: scheme.primary.withValues(alpha: 0.15),
      ),
    );
  }
}
