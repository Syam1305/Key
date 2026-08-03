import 'package:flutter/material.dart';

/// Raw design-token values, matched to the approved reference mockup:
/// near-black navy surfaces, a purple-to-blue gradient as the single brand
/// mark (app icon, primary CTA, active states), and a distinct colored
/// "badge" per feature row instead of one accent reused everywhere.
class AppColorTokens {
  AppColorTokens._();

  // Core dark surfaces
  static const Color surfaceBase = Color(0xFF0B0B14);
  static const Color surfaceContainer = Color(0xFF16161F);
  static const Color surfaceContainerHigh = Color(0xFF1F1F2B);
  static const Color outline = Color(0xFF2A2A38);

  // Brand — purple-to-blue gradient (see AppGradients.brand). `primary` is
  // the flat fallback for places a gradient can't be used (icon tints,
  // splash colors, non-gradient-capable widgets).
  static const Color primary = Color(0xFF8B5CF6);
  static const Color primaryDeep = Color(0xFF6366F1);
  static const Color primaryContainer = Color(0xFF2A2050);

  // Per-feature badge palette — each feature row gets one of these,
  // matching the reference's "Powerful AI Features" list.
  static const Color badgeTeal = Color(0xFF14B8A6);
  static const Color badgeBlue = Color(0xFF3B82F6);
  static const Color badgePink = Color(0xFFEC4899);
  static const Color badgeOrange = Color(0xFFF97316);
  static const Color badgeGreen = Color(0xFF22C55E);
  static const Color badgeIndigo = Color(0xFF6366F1);
  static const Color badgePurple = Color(0xFF8B5CF6);

  static const Color tertiary = Color(0xFFFFC94D); // premium / crown gold
  static const Color error = Color(0xFFFF5470);

  // Text
  static const Color onSurface = Color(0xFFF5F5FA);
  static const Color onSurfaceMuted = Color(0xFF9494A8);
}
