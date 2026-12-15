import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_language.dart';

class AppTheme {
  AppTheme._();

  // Material's default letter spacing pulls joined Bengali/Hindi letters apart.
  static const _joined = TextStyle(letterSpacing: 0);
  static const _joinedText = TextTheme(
    headlineSmall: _joined,
    titleLarge: _joined,
    titleMedium: _joined,
    titleSmall: _joined,
    bodyLarge: _joined,
    bodyMedium: _joined,
    bodySmall: _joined,
    labelLarge: _joined,
    labelMedium: _joined,
    labelSmall: _joined,
  );

  static ThemeData light(AppLanguage language) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.accent,
      error: AppColors.error,
      surface: AppColors.surface,
    );

    return ThemeData(
      useMaterial3: true,
      textTheme: language == AppLanguage.english ? null : _joinedText,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textOnPrimary,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.link, width: 1.5),
        ),
      ),
    );
  }
}
