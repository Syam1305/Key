import 'package:flutter/material.dart';

import '../../core/widgets/keyboard_row.dart';
import '../../domain/entities/shift_state.dart';
import 'keyboard_controller.dart';
import 'widgets/ai_panel.dart';
import 'widgets/clipboard_panel.dart';
import 'widgets/emoji_panel.dart';
import 'widgets/ocr_panel.dart';
import 'widgets/prediction_bar.dart';
import 'widgets/toolbar.dart';
import 'widgets/translation_panel.dart';
import 'widgets/voice_panel.dart';

/// Main IME keyboard UI.
class ImeKeyboardView extends StatelessWidget {
  final KeyboardController controller;

  const ImeKeyboardView({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(6, 3, 6, 6),
      decoration: const BoxDecoration(
        color: Color(0xFFFFFFFF),
        border: Border(
          top: BorderSide(color: Color(0xFFE2E5EA)),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        children: [
          _HostContextLabel(controller: controller),
          KeyboardToolbar(controller: controller),
          PredictionBar(controller: controller),
          Expanded(child: _KeyboardBody(controller: controller)),
        ],
      ),
    );
  }
}

class _HostContextLabel extends StatelessWidget {
  final KeyboardController controller;

  const _HostContextLabel({required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller.hostListenable,
      builder: (context, _) {
        if (controller.hostPackage == null) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Typing into: ${controller.hostPackage} - '
              '${controller.activeKeyboardLanguage.label}',
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF7C828D),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _KeyboardBody extends StatelessWidget {
  final KeyboardController controller;

  const _KeyboardBody({required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller.panelListenable,
      builder: (context, _) {
        final Widget child = switch (controller.activePanel) {
          ActivePanel.none => _KeyboardRows(controller: controller),
          ActivePanel.ai => AiPanel(controller: controller),
          ActivePanel.emoji => EmojiPanel(controller: controller),
          ActivePanel.clipboard => ClipboardPanel(controller: controller),
          ActivePanel.voice => VoicePanel(controller: controller),
          ActivePanel.translate => TranslationPanel(controller: controller),
          ActivePanel.ocr => OcrPanel(controller: controller),
        };

        return SizedBox.expand(child: child);
      },
    );
  }
}

class _KeyboardRows extends StatelessWidget {
  final KeyboardController controller;

  const _KeyboardRows({required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller.keyboardListenable,
      builder: (context, _) {
        return Column(
          key: ValueKey(controller.layer),
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            for (final row in controller.currentRows)
              KeyboardRow(
                keys: row,
                onKeyTap: controller.handleKey,
                longPressOptionsProvider: controller.longPressOptions,
                onLongPressSelect: controller.typeLongPressVariant,
                shiftActive: controller.shiftState == ShiftState.on,
                capsLock: controller.shiftState == ShiftState.capsLock,
              ),
          ],
        );
      },
    );
  }
}
