import 'package:flutter/material.dart';
import '../../core/keyboard_layout/keyboard_layout_data.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/color_tokens.dart';
import '../../core/widgets/keyboard_row.dart';

/// Renders the basic QWERTY layout inside the app so the design system and
/// keycap component are visibly working end-to-end without needing the
/// full Android IME service wired up yet (that's Phase 4).
class KeyboardPreviewScreen extends StatefulWidget {
  const KeyboardPreviewScreen({super.key});

  @override
  State<KeyboardPreviewScreen> createState() => _KeyboardPreviewScreenState();
}

class _KeyboardPreviewScreenState extends State<KeyboardPreviewScreen> {
  String _typed = '';

  void _handleKey(KeyboardKey key) {
    setState(() {
      switch (key.type) {
        case KeyType.character:
          _typed += key.label;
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
        case KeyType.symbols:
        case KeyType.letters:
        case KeyType.globe:
          // Placeholder: shift/symbol layers arrive in Phase 5.
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Keyboard Preview')),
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
              border: Border(top: BorderSide(color: AppColorTokens.outline)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final row in KeyboardLayoutData.basicQwerty)
                  KeyboardRow(keys: row, onKeyTap: _handleKey),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
