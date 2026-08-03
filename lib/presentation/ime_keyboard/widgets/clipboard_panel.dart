import 'package:flutter/material.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/color_tokens.dart';
import '../keyboard_controller.dart';

/// Shows [KeyboardController.clipboardItems] (mocked history for Phase 5 —
/// see the controller's doc comment on `ClipboardChannel`). Tapping an
/// item commits it into the host app's text field.
class ClipboardPanel extends StatelessWidget {
  final KeyboardController controller;

  const ClipboardPanel({super.key, required this.controller});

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
              Text('Clipboard', style: Theme.of(context).textTheme.labelLarge),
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
            child: controller.clipboardItems.isEmpty
                ? const Center(
                    child: Text(
                      'Nothing copied yet',
                      style: TextStyle(
                          color: AppColorTokens.onSurfaceMuted, fontSize: 13),
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: controller.clipboardItems.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.xs),
                    iitemBuilder: (context, i) {
                      final text = controller.clipboardItems[i];
                      return Container(
                        decoration: BoxDecoration(
                          color: AppColorTokens.surfaceContainer,
                          borderRadius: BorderRadius.circular(AppSpacing.sm),
                          border: Border.all(color: AppColorTokens.outline),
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
                                        color: AppColorTokens.onSurface,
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
