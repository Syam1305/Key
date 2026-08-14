import 'package:flutter/material.dart';

import '../keyboard_layout/keyboard_layout_data.dart';
import 'keycap.dart';

class KeyboardRow extends StatelessWidget {
  final List<KeyboardKey> keys;
  final void Function(KeyboardKey key)? onKeyTap;
  final List<String> Function(KeyboardKey key)? longPressOptionsProvider;
  final void Function(String variant)? onLongPressSelect;
  final bool shiftActive;
  final bool capsLock;

  const KeyboardRow({
    super.key,
    required this.keys,
    this.onKeyTap,
    this.longPressOptionsProvider,
    this.onLongPressSelect,
    this.shiftActive = false,
    this.capsLock = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: _horizontalInset),
      child: Row(
        children: [
          for (final k in keys)
            Keycap(
              keyData: k,
              onTap: () => onKeyTap?.call(k),
              isActive: k.type == KeyType.shift && (shiftActive || capsLock),
              displayLabelOverride: _labelFor(k),
              longPressOptionsProvider: longPressOptionsProvider,
              onLongPressSelect: onLongPressSelect,
            ),
        ],
      ),
    );
  }

  double get _horizontalInset {
    final isHomeLetterRow = keys.length == 9 &&
        keys.every((key) => key.type == KeyType.character && key.flex == 1);
    return isHomeLetterRow ? 16 : 0;
  }

  String? _labelFor(KeyboardKey k) {
    if (k.type != KeyType.character) return null;
    return (shiftActive || capsLock) ? k.label.toUpperCase() : null;
  }
}
