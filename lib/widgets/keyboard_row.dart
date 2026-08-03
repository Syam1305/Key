import 'package:flutter/material.dart';
import '../keyboard/keyboard_layout_data.dart';
import 'keycap.dart';

class KeyboardRow extends StatelessWidget {
  final List<KeyboardKey> keys;
  final void Function(KeyboardKey key)? onKeyTap;

  const KeyboardRow({super.key, required this.keys, this.onKeyTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final k in keys)
          Keycap(keyData: k, onTap: () => onKeyTap?.call(k)),
      ],
    );
  }
}
