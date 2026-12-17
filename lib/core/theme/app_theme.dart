import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class AppColors {
  const AppColors._();

  static const Color primaryBlue = Color(0xFF0052CC);
  static const Color darkBlue = Color(0xFF003380);
  static const Color lightBlueBg = Color(0xFFF3F7FF);
  static const Color softBlueSurface = Color(0xFFE6F0FF);
  static const Color borderBlue = Color(0xFFE2EBFF);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);
}

class AppTheme {
  const AppTheme._();

  static const String fontFamily = 'PlusJakartaSans';

  static ShadThemeData get lightShadTheme {
    final baseScheme = const ShadBlueColorScheme.light();
    return ShadThemeData(
      brightness: Brightness.light,
      colorScheme: baseScheme.copyWith(
        primary: AppColors.primaryBlue,
        primaryForeground: Colors.white,
        ring: AppColors.primaryBlue,
      ),
      textTheme: ShadTextTheme(
        family: fontFamily,
      ),
    );
  }

  static ThemeData buildMaterialTheme(BuildContext context, ThemeData theme) {
    return theme.copyWith(
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryBlue),
      textTheme: theme.textTheme.apply(fontFamily: fontFamily),
      primaryTextTheme: theme.primaryTextTheme.apply(fontFamily: fontFamily),
    );
  }
}
