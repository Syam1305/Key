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
///
/// Also hosts the long-press accent popup: if [longPressOptionsProvider]
/// returns a non-empty list for this key, a long press opens a small
/// horizontal strip of variants above the key; dragging left/right
/// highlights one, and lifting the finger commits whichever is
/// highlighted (matching Gboard/SwiftKey/iOS's own accent-popup gesture).
class Keycap extends StatefulWidget {
  final KeyboardKey keyData;
  final String? displayLabelOverride;
  final bool isActive;
  final VoidCallback? onTap;
  final List<String> Function(KeyboardKey key)? longPressOptionsProvider;
  final void Function(String variant)? onLongPressSelect;

  const Keycap({
    super.key,
    required this.keyData,
    this.displayLabelOverride,
    this.isActive = false,
    this.onTap,
    this.longPressOptionsProvider,
    this.onLongPressSelect,
  });

  @override
  State<Keycap> createState() => _KeycapState();
}

class _KeycapState extends State<Keycap> {
  bool _pressed = false;

  final LayerLink _link = LayerLink();
  OverlayEntry? _popupEntry;
  List<String> _popupOptions = const [];
  int _highlighted = 0;

  bool get _isSpecial => widget.keyData.type != KeyType.character;
  bool get _isBrand => widget.keyData.type == KeyType.enter;

  List<String> get _longPressOptions =>
      widget.longPressOptionsProvider?.call(widget.keyData) ?? const [];

  void _openPopup(List<String> options) {
    _popupOptions = options;
    _highlighted = 0;
    final overlay = Overlay.of(context);
    _popupEntry = OverlayEntry(
      builder: (_) => Positioned(
        // CompositedTransformFollower needs a Positioned/Stack ancestor;
        // the offset itself is handled by the follower's anchors below.
        child: CompositedTransformFollower(
          link: _link,
          showWhenUnlinked: false,
          targetAnchor: Alignment.topCenter,
          followerAnchor: Alignment.bottomCenter,
          offset: const Offset(0, -6),
          child: _LongPressPopup(
              options: _popupOptions, highlighted: _highlighted),
        ),
      ),
    );
    overlay.insert(_popupEntry!);
  }

  void _updateHighlight(Offset globalPosition) {
    if (_popupOptions.isEmpty) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;

    // Approximation: treat each variant bubble as roughly one keycap
    // wide, centered under the original key. Good enough for a 2-6
    // option accent strip without needing exact popup geometry.
    final local = box.globalToLocal(globalPosition);
    final keyWidth = box.size.width;
    final centerIndex = (_popupOptions.length - 1) / 2;
    final offsetFromCenter = (local.dx - keyWidth / 2) / keyWidth;
    var index = (centerIndex + offsetFromCenter).round();
    index = index.clamp(0, _popupOptions.length - 1);

    if (index != _highlighted) {
      setState(() => _highlighted = index);
      _popupEntry?.markNeedsBuild();
    }
  }

  void _closePopup({bool commit = false}) {
    if (commit && _popupOptions.isNotEmpty) {
      widget.onLongPressSelect?.call(_popupOptions[_highlighted]);
    }
    _popupEntry?.remove();
    _popupEntry = null;
    _popupOptions = const [];
  }

  @override
  void dispose() {
    _popupEntry?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kb = Theme.of(context).extension<KeyboardThemeExtension>()!;
    final flatFill = _pressed
        ? kb.keyFillPressed
        : (widget.isActive
            ? kb.aiAccent.withValues(alpha: 0.35)
            : (_isSpecial ? kb.keyFillSpecial : kb.keyFill));

    final longPressOptions = _longPressOptions;
    final hasLongPress = longPressOptions.isNotEmpty;

    return Expanded(
      flex: widget.keyData.flex,
      child: CompositedTransformTarget(
        link: _link,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: widget.onTap,
          onLongPressStart:
              hasLongPress ? (_) => _openPopup(longPressOptions) : null,
          onLongPressMoveUpdate: hasLongPress
              ? (details) => _updateHighlight(details.globalPosition)
              : null,
          onLongPressEnd: hasLongPress
              ? (_) {
                  setState(() => _pressed = false);
                  _closePopup(commit: true);
                }
              : null,
          onLongPressCancel:
              hasLongPress ? () => _closePopup(commit: false) : null,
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
      ),
    );
  }
}

/// The floating strip of accent/variant characters shown above a key
/// while it's being long-pressed.
class _LongPressPopup extends StatelessWidget {
  final List<String> options;
  final int highlighted;

  const _LongPressPopup({required this.options, required this.highlighted});

  @override
  Widget build(BuildContext context) {
    final kb = Theme.of(context).extension<KeyboardThemeExtension>()!;
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: kb.keyFillSpecial,
          borderRadius: BorderRadius.circular(AppSpacing.keycapRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < options.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 80),
                width: 34,
                height: 40,
                margin: const EdgeInsets.symmetric(horizontal: 1),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == highlighted
                      ? kb.aiAccent.withValues(alpha: 0.4)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  options[i],
                  style: AppTypography.mono(
                    size: 17,
                    color: kb.keyLabel,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
