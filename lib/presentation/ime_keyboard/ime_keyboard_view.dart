import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/color_tokens.dart';
import '../../core/widgets/keyboard_row.dart';
import '../../domain/entities/shift_state.dart';
import 'keyboard_controller.dart';
import 'widgets/clipboard_panel.dart';
import 'widgets/emoji_panel.dart';
import 'widgets/ocr_panel.dart';
import 'widgets/prediction_bar.dart';
import 'widgets/toolbar.dart';
import 'widgets/translation_panel.dart';
import 'widgets/voice_panel.dart';
import 'widgets/ai_panel.dart';

/// Main IME keyboard UI.
class ImeKeyboardView extends StatefulWidget {
  final KeyboardController controller;

  const ImeKeyboardView({super.key, required this.controller});

  @override
  State<ImeKeyboardView> createState() => _ImeKeyboardViewState();
}

class _ImeKeyboardViewState extends State<ImeKeyboardView> {
  KeyboardController get _controller => widget.controller;

  Widget _buildKeyboard() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final row in _controller.currentRows)
          KeyboardRow(
            keys: row,
            onKeyTap: _controller.handleKey,
            longPressOptionsProvider: _controller.longPressOptions,
            onLongPressSelect: _controller.typeLongPressVariant,
            shiftActive: _controller.shiftState == ShiftState.on,
            capsLock: _controller.shiftState == ShiftState.capsLock,
          ),
      ],
    );
  }

  Widget _buildBody() {
    switch (_controller.activePanel) {
      case ActivePanel.none:
        return _buildKeyboard();

      case ActivePanel.ai:
        return _buildKeyboard();

      case ActivePanel.emoji:
        return EmojiPanel(controller: _controller);

      case ActivePanel.clipboard:
        return ClipboardPanel(controller: _controller);

      case ActivePanel.voice:
        return VoicePanel(controller: _controller);

      case ActivePanel.translate:
        return TranslationPanel(controller: _controller);

      case ActivePanel.ocr:
        return OcrPanel(controller: _controller);

      case ActivePanel.ai:
        return AiPanel(controller: _controller);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.sm,
        AppSpacing.md,
      ),
      decoration: const BoxDecoration(
        color: AppColorTokens.surfaceBase,
        border: Border(
          top: BorderSide(
            color: AppColorTokens.outline,
          ),
        ),
      ),
      child: ListenableBuilder(
        listenable: _controller,
        builder: (_, __) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_controller.hostPackage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Typing into: ${_controller.hostPackage} · '
                    '${_controller.activeKeyboardLanguage.label}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColorTokens.onSurfaceMuted,
                    ),
                  ),
                ),
              ),
            KeyboardToolbar(controller: _controller),
            PredictionBar(controller: _controller),
            _buildBody(),
          ],
        ),
      ),
    );
  }
}
