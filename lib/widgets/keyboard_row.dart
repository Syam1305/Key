import 'package:flutter/material.dart';
import 'package:ai_smart_keyboard_pro/domain/entities/keyboard_key.dart';

import 'keycap.dart';

class KeyboardRow extends StatelessWidget {
  final List<KeyboardKey> keys;
  final void Function(KeyboardKey key)? onKeyTap;

  const KeyboardRow({
    super.key,
    required this.keys,
    this.onKeyTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final k in keys)
          Keycap(
            keyData: k,
            onTap: () => onKeyTap?.call(k),
          ),
      ],
    );
  }
}
