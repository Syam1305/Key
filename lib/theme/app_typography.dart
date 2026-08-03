import 'package:flutter/material.dart';
import 'color_tokens.dart';

/// Type system for Phase 2. Uses Flutter's bundled system fonts only
/// (no google_fonts / network font fetch) so the project runs offline.
/// When the real brand fonts (Space Grotesk / Inter / JetBrains Mono) are
/// added in a later phase, only this file needs to change — everything
/// else reads from [AppTypography], never a raw font family string.
class AppTypography {
  AppTypography._();

  static TextTheme textTheme(Color onSurface) {
    return TextTheme(
      displayLarge: TextStyle(
        fontSize: 40,
        fontWeight: FontWeight.w700,
        color: onSurface,
        height: 1.1,
        letterSpacing: -0.5,
      ),
      headlineMedium: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: onSurface,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: onSurface,
        height: 1.4,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: onSurface,
        height: 1.4,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: onSurface,
      ),
    );
  }

  /// Used for keycap labels and (later) code-assistant output — monospace
  /// signals "literal character" the same way a physical keycap does.
  static TextStyle mono({double size = 16, Color? color, FontWeight weight = FontWeight.w600}) {
    return TextStyle(
      fontFamily: 'monospace',
      fontSize: size,
      fontWeight: weight,
      color: color ?? AppColorTokens.onSurface,
    );
  }
}
