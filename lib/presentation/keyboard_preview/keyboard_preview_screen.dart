import 'package:flutter/material.dart';

import '../../core/keyboard_layout/keyboard_layout_data.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/color_tokens.dart';
import '../../core/widgets/keyboard_row.dart';
import '../../domain/entities/key_type.dart';

/// Simple keyboard preview used inside the companion app.
///
/// This screen is intentionally lightweight. It demonstrates the keyboard
/// layout and key interactions without requiring the Android IME service.
class KeyboardPreviewScreen extends StatefulWidget {
  const KeyboardPreviewScreen({super.key});

  @override
  State<KeyboardPreviewScreen> createState() => _KeyboardPreviewScreenState();
}

class _KeyboardPreviewScreenState extends State<KeyboardPreviewScreen> {
  String _typed = '';

  bool _shift = false;
  bool _capsLock = false;

  void _handleKey(KeyboardKey key) {
    setState(() {
      switch (key.type) {
        case KeyType.character:
          final letter =
              (_shift || _capsLock) ? key.label.toUpperCase() : key.label;

          _typed += letter;

          if (_shift && !_capsLock) {
            _shift = false;
          }
          break;

        case KeyType.space:
          _typed += ' ';
          break;

        case KeyType.backspace:
          if (_typed.isNotEmpty) {
            _typed = _typed.substring(0, _typed.length - 1);
          }
          break;

        case KeyType.enter:
          _typed += '\n';
          break;

        case KeyType.shift:
          if (!_shift && !_capsLock) {
            _shift = true;
          } else if (_shift && !_capsLock) {
            _shift = false;
            _capsLock = true;
          } else {
            _shift = false;
            _capsLock = false;
          }
          break;

        case KeyType.symbols:
          // Layout switching is not implemented in the preview.
          break;

        case KeyType.letters:
          // Layout switching is not implemented in the preview.
          break;

        case KeyType.globe:
          // Language switching is not implemented in the preview.
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keyboard Preview'),
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Align(
                alignment: Alignment.topLeft,
                child: Text(
                  _typed.isEmpty ? 'Tap keys below to test typing…' : _typed,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: _typed.isEmpty
                            ? AppColorTokens.onSurfaceMuted
                            : AppColorTokens.onSurface,
                      ),
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.sm,
              AppSpacing.sm,
              AppSpacing.sm,
              AppSpacing.lg,
            ),
            decoration: const BoxDecoration(
              color: AppColorTokens.surfaceBase,
              border: Border(
                top: BorderSide(
                  color: AppColorTokens.outline,
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final row in KeyboardLayoutData.basicQwerty)
                  KeyboardRow(
                    keys: row,
                    onKeyTap: _handleKey,
                    shiftActive: _shift,
                    capsLock: _capsLock,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
