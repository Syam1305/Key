import 'package:flutter/material.dart';
import '../keyboard_layout/keyboard_layout_data.dart';
import 'keycap.dart';
import '../../domain/entities/key_type.dart';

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
    return Row(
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
    );
  }

  String? _labelFor(KeyboardKey k) {
    if (k.type == KeyType.shift) return capsLock ? '⇪' : '⇧';
    if (k.type != KeyType.character) return null;
    return (shiftActive || capsLock) ? k.label.toUpperCase() : null;
  }
}
