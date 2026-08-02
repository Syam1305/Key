import 'package:flutter/material.dart';
import 'color_tokens.dart';

/// The one gradient this product uses, everywhere it uses a gradient at
/// all: the app icon, the primary CTA, the active/enter key. Kept to a
/// single named gradient so "brand" stays recognizable instead of every
/// screen picking its own colors.
class AppGradients {
  AppGradients._();

  static const LinearGradient brand = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColorTokens.primary, AppColorTokens.primaryDeep],
  );
}
