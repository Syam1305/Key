import 'package:flutter/material.dart';

import '../../../core/theme/color_tokens.dart';
import '../keyboard_controller.dart';

/// Toolbar displayed above the keyboard.
///
/// Features: AI, Translate, Voice, OCR, Clipboard, Emoji, Theme toggle.
class KeyboardToolbar extends StatelessWidget {
  final KeyboardController controller;

  const KeyboardToolbar({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: ListenableBuilder(
        listenable: controller.toolbarListenable,
        builder: (context, _) {
          return Row(
            children: [
              if (controller.activePanel != ActivePanel.none)
                _ToolbarIcon(
                  icon: Icons.keyboard_rounded,
                  color: const Color(0xFF2563EB),
                  isActive: true,
                  onTap: controller.closePanel,
                ),
              _ToolbarIcon(
                icon: Icons.translate_rounded,
                color: AppColorTokens.badgeTeal,
                isActive: controller.activePanel == ActivePanel.translate,
                onTap: controller.toggleTranslatePanel,
              ),
              _ToolbarIcon(
                icon: Icons.mic_rounded,
                color: AppColorTokens.badgeBlue,
                isActive: controller.activePanel == ActivePanel.voice,
                onTap: controller.toggleVoice,
              ),
              _ToolbarIcon(
                icon: Icons.document_scanner_rounded,
                color: AppColorTokens.badgePink,
                isActive: controller.activePanel == ActivePanel.ocr,
                onTap: controller.toggleOcrPanel,
              ),
              _ToolbarIcon(
                icon: Icons.content_paste_rounded,
                color: AppColorTokens.badgeGreen,
                isActive: controller.activePanel == ActivePanel.clipboard,
                onTap: controller.toggleClipboardPanel,
              ),
              _ToolbarIcon(
                icon: Icons.auto_awesome_rounded,
                color: AppColorTokens.primary,
                isActive: controller.activePanel == ActivePanel.ai,
                onTap: controller.toggleAiPanel,
              ),
              _ToolbarIcon(
                icon: Icons.emoji_emotions_rounded,
                color: AppColorTokens.badgeOrange,
                isActive: controller.activePanel == ActivePanel.emoji,
                onTap: controller.toggleEmojiPanel,
              ),
              _ToolbarIcon(
                icon: controller.isLightTheme
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                color: AppColorTokens.tertiary,
                onTap: controller.toggleTheme,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ToolbarIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final bool isActive;
  final VoidCallback onTap;

  const _ToolbarIcon({
    required this.icon,
    required this.color,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Tooltip(
        message: _tooltip,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 1.5, vertical: 3),
            decoration: BoxDecoration(
              color: isActive ? color.withValues(alpha: 0.14) : null,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 18,
              color: isActive ? color : const Color(0xFF68717D),
            ),
          ),
        ),
      ),
    );
  }

  String get _tooltip {
    if (icon == Icons.keyboard_rounded) return 'Keyboard';
    if (icon == Icons.translate_rounded) return 'Translation';
    if (icon == Icons.mic_rounded) return 'Voice';
    if (icon == Icons.document_scanner_rounded) return 'OCR';
    if (icon == Icons.content_paste_rounded) return 'Clipboard';
    if (icon == Icons.auto_awesome_rounded) return 'AI';
    if (icon == Icons.emoji_emotions_rounded) return 'Emoji';
    return 'Theme';
  }
}
