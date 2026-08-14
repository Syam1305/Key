import 'package:flutter/material.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/color_tokens.dart';
import '../keyboard_controller.dart';

/// Shows [KeyboardController.clipboardItems] (mocked history for Phase 5 â€”
/// see the controller's doc comment on `ClipboardChannel`). Tapping an
/// item commits it into the host app's text field.
class ClipboardPanel extends StatelessWidget {
  final KeyboardController controller;

  const ClipboardPanel({super.key, required this.controller});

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
              Text('Clipboard', style: Theme.of(context).textTheme.labelLarge),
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
            child: controller.clipboardItems.isEmpty
                ? const Center(
                    child: Text(
                      'Nothing copied yet',
                      style: TextStyle(
                          color: Color(0xFF68717D), fontSize: 13),
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: controller.clipboardItems.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.xs),
                    itemBuilder: (context, i) {
                      final text = controller.clipboardItems[i];
                      return Container(
                        decoration: BoxDecoration(
                          color: Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(AppSpacing.sm),
                          border: Border.all(color: Color(0xFFE1E5EB)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                borderRadius:
                                    BorderRadius.circular(AppSpacing.sm),
                                onTap: () =>
                                    controller.commitClipboardText(text),
                                child: Padding(
                                  padding: const EdgeInsets.all(AppSpacing.sm),
                                  child: Text(
                                    text,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        color: Color(0xFF1F2933),
                                        fontSize: 13),
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.translate_rounded,
                                  size: 18, color: AppColorTokens.badgeTeal),
                              onPressed: () =>
                                  controller.sendClipboardItemToTranslate(text),
                              tooltip: 'Translate',
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

