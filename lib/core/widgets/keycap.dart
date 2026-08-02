import 'package:flutter/material.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../theme/app_gradients.dart';
import '../theme/keyboard_theme_extension.dart';
import '../keyboard_layout/keyboard_layout_data.dart';
import '../../domain/entities/key_type.dart';

/// The product's signature shape: a rounded-square "keycap". The Enter key
/// wears the brand gradient; the Shift key gets a highlighted fill when
/// active (single-shift) or the accent color when caps-locked, so the
/// keyboard visually communicates state the way a physical keyboard's
/// Caps Lock LED would.
class Keycap extends StatefulWidget {
  final KeyboardKey keyData;
  final String? displayLabelOverride;
  final bool isActive;
  final VoidCallback? onTap;

  const Keycap({
    super.key,
    required this.keyData,
    this.displayLabelOverride,
    this.isActive = false,
    this.onTap,
  });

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
        : (widget.isActive
            ? kb.aiAccent.withValues(alpha: 0.35)
            : (_isSpecial ? kb.keyFillSpecial : kb.keyFill));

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
            widget.displayLabelOverride ?? widget.keyData.label,
            style: AppTypography.mono(
              size: _isSpecial ? 15 : 17,
              color: _isBrand
                  ? Colors.white
                  : (widget.isActive ? kb.aiAccent : kb.keyLabel),
              weight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
