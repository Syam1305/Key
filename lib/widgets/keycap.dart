import 'package:flutter/material.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../theme/app_gradients.dart';
import '../theme/keyboard_theme_extension.dart';
import 'package:ai_smart_keyboard_pro/domain/entities/keyboard_key.dart';
import 'package:ai_smart_keyboard_pro/domain/entities/key_type.dart';

/// The product's signature shape: a rounded-square "keycap", reused for
/// every key on the preview keyboard. The Enter key wears the brand
/// gradient (per the reference mockup) — the one spot on the keyboard
/// itself that carries brand color; every other key stays neutral dark
/// so the gradient reads as an accent, not wallpaper.
class Keycap extends StatefulWidget {
  final KeyboardKey keyData;
  final VoidCallback? onTap;

  const Keycap({super.key, required this.keyData, this.onTap});

  @override
  State<Keycap> createState() => _KeycapState();
}

class _KeycapState extends State<Keycap> {
  bool _pressed = false;

  bool get _isSpecial => widget.keyData.type != KeyType.character;
  bool get _isBrand => widget.keyData.type == KeyType.enter;

  @override
  Widget build(BuildContext context) {
    final kb = Theme.of(context).extension<KeyboardThemeExtension>()!;
    final flatFill = _pressed
        ? kb.keyFillPressed
        : (_isSpecial ? kb.keyFillSpecial : kb.keyFill);

    return Expanded(
      flex: widget.keyData.flex,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          margin: const EdgeInsets.all(AppSpacing.keycapGap / 2),
          height: 46,
          decoration: BoxDecoration(
            color: _isBrand ? null : flatFill,
            gradient: _isBrand ? AppGradients.brand : null,
            borderRadius: BorderRadius.circular(AppSpacing.keycapRadius),
            boxShadow: _pressed
                ? []
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 0,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          alignment: Alignment.center,
          child: Text(
            widget.keyData.label,
            style: AppTypography.mono(
              size: _isSpecial ? 15 : 17,
              color: _isBrand ? Colors.white : kb.keyLabel,
              weight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
