import 'package:flutter/material.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/color_tokens.dart';
import '../keyboard_controller.dart';

class OcrPanel extends StatelessWidget {
  final KeyboardController controller;

  const OcrPanel({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColorTokens.surfaceBase,
        border: Border(top: BorderSide(color: AppColorTokens.outline)),
      ),
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return Column(
            children: [
              Row(
                children: [
                  Text('Scan Text',
                      style: Theme.of(context).textTheme.labelLarge),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.keyboard_rounded,
                        size: 20, color: AppColorTokens.onSurfaceMuted),
                    onPressed: controller.closePanel,
                    tooltip: 'Back to keyboard',
                  ),
                ],
              ),
              Expanded(child: _body(context)),
            ],
          );
        },
      ),
    );
  }

  Widget _body(BuildContext context) {
    if (controller.isProcessingOcr) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
                strokeWidth: 2, color: AppColorTokens.badgePink),
            SizedBox(height: AppSpacing.md),
            Text('Reading image…',
                style: TextStyle(
                    color: AppColorTokens.onSurfaceMuted, fontSize: 13)),
          ],
        ),
      );
    }

    if (controller.ocrError != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded,
                color: AppColorTokens.error, size: 28),
            const SizedBox(height: AppSpacing.sm),
            Text(
              controller.ocrError!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColorTokens.error, fontSize: 13),
            ),
            const SizedBox(height: AppSpacing.md),
            TextButton(
              onPressed: controller.retryOcr,
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    if (controller.ocrText.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColorTokens.surfaceContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.sm),
                ),
                child: Text(
                  controller.ocrText,
                  style: const TextStyle(
                      color: AppColorTokens.onSurface, fontSize: 13),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: controller.sendOcrTextToTranslate,
                  icon: const Icon(Icons.translate_rounded, size: 16),
                  label: const Text('Translate'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilledButton.icon(
                  onPressed: controller.insertOcrText,
                  icon: const Icon(Icons.keyboard_return_rounded, size: 16),
                  label: const Text('Insert'),
                  style: FilledButton.styleFrom(
                      backgroundColor: AppColorTokens.badgePink),
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _ChooserButton(
              icon: Icons.photo_camera_rounded,
              label: 'Camera',
              onTap: controller.startOcrCamera),
          const SizedBox(width: AppSpacing.lg),
          _ChooserButton(
              icon: Icons.photo_library_rounded,
              label: 'Gallery',
              onTap: controller.startOcrGallery),
        ],
      ),
    );
  }
}

class _ChooserButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ChooserButton(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.keycapRadius),
      child: Container(
        width: 100,
        height: 90,
        decoration: BoxDecoration(
          color: AppColorTokens.surfaceContainer,
          borderRadius: BorderRadius.circular(AppSpacing.keycapRadius),
          border: Border.all(color: AppColorTokens.outline),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColorTokens.badgePink, size: 26),
            const SizedBox(height: AppSpacing.xs),
            Text(label,
                style: const TextStyle(
                    color: AppColorTokens.onSurface, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
