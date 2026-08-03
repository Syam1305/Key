import 'package:flutter/material.dart';
import 'color_tokens.dart';
import 'app_typography.dart';
import 'app_spacing.dart';
import 'keyboard_theme_extension.dart';

class AppTheme {
  AppTheme._();

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      surface: AppColorTokens.surfaceBase,
      primary: AppColorTokens.primary,
      primaryContainer: AppColorTokens.primaryContainer,
      secondary: AppColorTokens.badgeTeal,
      error: AppColorTokens.error,
      onSurface: AppColorTokens.onSurface,
      outline: AppColorTokens.outline,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: AppTypography.textTheme(scheme.onSurface),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.textTheme(scheme.onSurface).titleLarge,
      ),
      cardTheme: CardThemeData(
        color: AppColorTokens.surfaceContainer,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.keycapRadius),
          side: const BorderSide(color: AppColorTokens.outline, width: 1),
        ),
      ),
      extensions: const [KeyboardThemeExtension.dark],
    );
  }
}
