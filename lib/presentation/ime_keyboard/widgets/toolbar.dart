import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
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
      height: 40,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return Row(
            children: [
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
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color:
                isActive ? color.withValues(alpha: 0.20) : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSpacing.sm),
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 19,
            color: isActive ? color : AppColorTokens.onSurfaceMuted,
          ),
        ),
      ),
    );
  }
}
