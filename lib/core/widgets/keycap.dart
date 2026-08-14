import 'package:flutter/material.dart';

import '../keyboard_layout/keyboard_layout_data.dart';
import '../theme/app_spacing.dart';

/// Compact Android-style keycap used by the IME keyboard.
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
  static const _keyFill = Color(0xFFF3F4F6);
  static const _specialFill = Color(0xFFE5E8ED);
  static const _pressedFill = Color(0xFFDCE2EA);
  static const _activeFill = Color(0xFFDDEBFF);
  static const _labelColor = Color(0xFF1F2933);
  static const _mutedLabelColor = Color(0xFF4F5966);
  static const _enterFill = Color(0xFF4D8DFF);

  bool _pressed = false;

  final LayerLink _link = LayerLink();
  OverlayEntry? _popupEntry;
  List<String> _popupOptions = const [];
  int _highlighted = 0;

  bool get _isSpecial => widget.keyData.type != KeyType.character;
  bool get _isEnter => widget.keyData.type == KeyType.enter;

  List<String> get _longPressOptions =>
      widget.longPressOptionsProvider?.call(widget.keyData) ?? const [];

  void _openPopup(List<String> options) {
    _popupOptions = options;
    _highlighted = 0;
    final overlay = Overlay.of(context);
    _popupEntry = OverlayEntry(
      builder: (_) => Positioned(
        child: CompositedTransformFollower(
          link: _link,
          showWhenUnlinked: false,
          targetAnchor: Alignment.topCenter,
          followerAnchor: Alignment.bottomCenter,
          offset: const Offset(0, -6),
          child: _LongPressPopup(
            options: _popupOptions,
            highlighted: _highlighted,
          ),
        ),
      ),
    );
    overlay.insert(_popupEntry!);
  }

  void _updateHighlight(Offset globalPosition) {
    if (_popupOptions.isEmpty) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;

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
    final longPressOptions = _longPressOptions;
    final hasLongPress = longPressOptions.isNotEmpty;

    return Expanded(
      flex: widget.keyData.flex,
      child: CompositedTransformTarget(
        link: _link,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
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
            duration: const Duration(milliseconds: 70),
            curve: Curves.easeOut,
            margin: const EdgeInsets.symmetric(horizontal: 2.5, vertical: 3),
            height: 40,
            decoration: BoxDecoration(
              color: _fillColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFD7DCE3), width: 0.5),
              boxShadow: _pressed
                  ? const []
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.10),
                        blurRadius: 1,
                        offset: const Offset(0, 1),
                      ),
                    ],
            ),
            alignment: Alignment.center,
            child: _contentForKey(),
          ),
        ),
      ),
    );
  }

  Color get _fillColor {
    if (_pressed) return _pressedFill;
    if (_isEnter) return _enterFill;
    if (widget.isActive) return _activeFill;
    return _isSpecial ? _specialFill : _keyFill;
  }

  Widget _contentForKey() {
    final color = _isEnter ? Colors.white : _labelColor;
    final mutedColor = _isEnter ? Colors.white : _mutedLabelColor;

    switch (widget.keyData.type) {
      case KeyType.shift:
        return Icon(
          widget.isActive
              ? Icons.keyboard_capslock_rounded
              : Icons.arrow_upward_rounded,
          size: 21,
          color: widget.isActive ? const Color(0xFF246BCE) : mutedColor,
        );
      case KeyType.backspace:
        return Icon(Icons.backspace_outlined, size: 21, color: mutedColor);
      case KeyType.globe:
        return Icon(Icons.language_rounded, size: 20, color: mutedColor);
      case KeyType.enter:
        return const Icon(Icons.keyboard_return_rounded,
            size: 22, color: Colors.white);
      case KeyType.space:
        return const Text(
          'space',
          style: TextStyle(
            fontSize: 13,
            height: 1,
            color: _mutedLabelColor,
            fontWeight: FontWeight.w500,
          ),
        );
      case KeyType.symbols:
      case KeyType.letters:
      case KeyType.character:
        return Text(
          widget.displayLabelOverride ?? widget.keyData.label,
          maxLines: 1,
          overflow: TextOverflow.fade,
          softWrap: false,
          style: TextStyle(
            fontSize: _isSpecial ? 13.5 : 18,
            height: 1,
            color: _isSpecial ? mutedColor : color,
            fontWeight: _isSpecial ? FontWeight.w600 : FontWeight.w500,
            letterSpacing: 0,
          ),
        );
    }
  }
}

class _LongPressPopup extends StatelessWidget {
  final List<String> options;
  final int highlighted;

  const _LongPressPopup({required this.options, required this.highlighted});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(AppSpacing.sm),
          border: Border.all(color: const Color(0xFFD7DCE3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < options.length; i++)
              Container(
                width: 34,
                height: 38,
                margin: const EdgeInsets.symmetric(horizontal: 1),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == highlighted
                      ? const Color(0xFFDDEBFF)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  options[i],
                  style: const TextStyle(
                    fontSize: 17,
                    color: _KeycapState._labelColor,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
