import 'package:flutter/material.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/color_tokens.dart';
import '../keyboard_controller.dart';

/// A static, single-category emoji grid for Phase 5. Category tabs,
/// search, GIFs, and stickers (per the master plan's Emoji section) are a
/// natural follow-up once this panel's plumbing (open/close, commit) is
/// proven — which is what this phase delivers.
class EmojiPanel extends StatelessWidget {
  final KeyboardController controller;

  const EmojiPanel({super.key, required this.controller});

  static const _emojis = [
    '😀',
    '😂',
    '😍',
    '🥰',
    '😎',
    '🤔',
    '😅',
    '😭',
    '🙌',
    '👍',
    '👏',
    '🙏',
    '💯',
    '🔥',
    '✨',
    '🎉',
    '❤️',
    '💜',
    '💙',
    '💚',
    '😊',
    '😉',
    '🤗',
    '😴',
    '🚀',
    '⭐',
    '☕',
    '🍕',
    '🎂',
    '📌',
    '✅',
    '❌',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: const BoxDecoration(
        color: AppColorTokens.surfaceBase,
        border: Border(top: BorderSide(color: AppColorTokens.outline)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text('Emoji', style: Theme.of(context).textTheme.labelLarge),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.keyboard_rounded,
                    size: 20, color: AppColorTokens.onSurfaceMuted),
                onPressed: controller.closePanel,
                tooltip: 'Back to keyboard',
              ),
            ],
          ),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.zero,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8,
              ),
              itemCount: _emojis.length,
              itemBuilder: (context, i) => InkWell(
                borderRadius: BorderRadius.circular(AppSpacing.sm),
                onTap: () => controller.commitEmoji(_emojis[i]),
                child: Center(
                  child: Text(_emojis[i], style: const TextStyle(fontSize: 22)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
