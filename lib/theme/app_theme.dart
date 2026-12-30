import 'package:flutter/material.dart';

class AppColors {
  static const Color navyDark = Color(0xFF0E2442);
  static const Color navyMid = Color(0xFF17365D);
  static const Color navyLight = Color(0xFF21497A);

  static const Color primaryBlue = Color(0xFF1E63E9);
  static const Color scaffoldBg = Color(0xFFF3F6FB);
  static const Color cardBg = Colors.white;

  static const Color textPrimary = Color(0xFF162032);
  static const Color textSecondary = Color(0xFF6B778C);
  static const Color divider = Color(0xFFE8EDF5);

  static const Color red = Color(0xFFE54D4D);
  static const Color redLight = Color(0xFFFDECEC);

  static const Color green = Color(0xFF2AB380);
  static const Color greenLight = Color(0xFFE6F7F1);

  static const Color orange = Color(0xFFF07B42);
  static const Color orangeLight = Color(0xFFFFF2E8);

  static const Color purple = Color(0xFF6B5CE7);
  static const Color purpleLight = Color(0xFFEEEBFC);

  static const Color infoBg = Color(0xFFEBF3FF);
  static const Color infoBorder = Color(0xFFC9DFFE);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.scaffoldBg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryBlue,
        primary: AppColors.primaryBlue,
        surface: AppColors.cardBg,
      ),
      fontFamily: 'Roboto',
      cardTheme: CardThemeData(
        color: AppColors.cardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }
}
