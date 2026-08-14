import 'package:flutter/material.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/color_tokens.dart';
import '../keyboard_controller.dart';

/// A static, single-category emoji grid for Phase 5. Category tabs,
/// search, GIFs, and stickers (per the master plan's Emoji section) are a
/// natural follow-up once this panel's plumbing (open/close, commit) is
/// proven â€” which is what this phase delivers.
class EmojiPanel extends StatelessWidget {
  final KeyboardController controller;

  const EmojiPanel({super.key, required this.controller});

  static const _emojis = [
    'ðŸ˜€',
    'ðŸ˜‚',
    'ðŸ˜',
    'ðŸ¥°',
    'ðŸ˜Ž',
    'ðŸ¤”',
    'ðŸ˜…',
    'ðŸ˜­',
    'ðŸ™Œ',
    'ðŸ‘',
    'ðŸ‘',
    'ðŸ™',
    'ðŸ’¯',
    'ðŸ”¥',
    'âœ¨',
    'ðŸŽ‰',
    'â¤ï¸',
    'ðŸ’œ',
    'ðŸ’™',
    'ðŸ’š',
    'ðŸ˜Š',
    'ðŸ˜‰',
    'ðŸ¤—',
    'ðŸ˜´',
    'ðŸš€',
    'â­',
    'â˜•',
    'ðŸ•',
    'ðŸŽ‚',
    'ðŸ“Œ',
    'âœ…',
    'âŒ',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: const BoxDecoration(
        color: Color(0xFFFFFFFF),
        border: Border(top: BorderSide(color: Color(0xFFE1E5EB))),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text('Emoji', style: Theme.of(context).textTheme.labelLarge),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.keyboard_rounded,
                    size: 20, color: Color(0xFF68717D)),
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

