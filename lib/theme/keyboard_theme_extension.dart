import 'package:flutter/material.dart';
import 'color_tokens.dart';

/// Keyboard-specific tokens that don't fit Material's ColorScheme
/// (individual key states, prediction bar). Registered as a ThemeExtension
/// so both the keyboard preview and the future real IME UI share one
/// source of truth per installed theme pack.
@immutable
class KeyboardThemeExtension extends ThemeExtension<KeyboardThemeExtension> {
  final Color keyFill;
  final Color keyFillPressed;
  final Color keyFillSpecial;
  final Color keyLabel;
  final Color predictionBarFill;
  final Color aiAccent;

  const KeyboardThemeExtension({
    required this.keyFill,
    required this.keyFillPressed,
    required this.keyFillSpecial,
    required this.keyLabel,
    required this.predictionBarFill,
    required this.aiAccent,
  });

  static const dark = KeyboardThemeExtension(
    keyFill: AppColorTokens.surfaceContainerHigh,
    keyFillPressed: AppColorTokens.primaryContainer,
    keyFillSpecial: AppColorTokens.surfaceContainer,
    keyLabel: AppColorTokens.onSurface,
    predictionBarFill: AppColorTokens.surfaceBase,
    aiAccent: AppColorTokens.primary,
  );

  @override
  KeyboardThemeExtension copyWith({
    Color? keyFill,
    Color? keyFillPressed,
    Color? keyFillSpecial,
    Color? keyLabel,
    Color? predictionBarFill,
    Color? aiAccent,
  }) {
    return KeyboardThemeExtension(
      keyFill: keyFill ?? this.keyFill,
      keyFillPressed: keyFillPressed ?? this.keyFillPressed,
      keyFillSpecial: keyFillSpecial ?? this.keyFillSpecial,
      keyLabel: keyLabel ?? this.keyLabel,
      predictionBarFill: predictionBarFill ?? this.predictionBarFill,
      aiAccent: aiAccent ?? this.aiAccent,
    );
  }

  @override
  KeyboardThemeExtension lerp(ThemeExtension<KeyboardThemeExtension>? other, double t) {
    if (other is! KeyboardThemeExtension) return this;
    return KeyboardThemeExtension(
      keyFill: Color.lerp(keyFill, other.keyFill, t)!,
      keyFillPressed: Color.lerp(keyFillPressed, other.keyFillPressed, t)!,
      keyFillSpecial: Color.lerp(keyFillSpecial, other.keyFillSpecial, t)!,
      keyLabel: Color.lerp(keyLabel, other.keyLabel, t)!,
      predictionBarFill: Color.lerp(predictionBarFill, other.predictionBarFill, t)!,
      aiAccent: Color.lerp(aiAccent, other.aiAccent, t)!,
    );
  }
}
