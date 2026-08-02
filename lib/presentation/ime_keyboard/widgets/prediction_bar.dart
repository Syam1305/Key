import 'package:flutter/material.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/keyboard_theme_extension.dart';
import '../keyboard_controller.dart';

/// Real prefix-based suggestions (see `WordDictionary`), not placeholder
/// text — tapping a suggestion completes the in-progress word via
/// `KeyboardController.acceptPrediction`.
class PredictionBar extends StatelessWidget {
  final KeyboardController controller;

  const PredictionBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final kb = Theme.of(context).extension<KeyboardThemeExtension>()!;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.predictions.isEmpty) {
          return const SizedBox(height: 36);
        }
        return Container(
          height: 36,
          margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            color: kb.predictionBarFill,
            borderRadius: BorderRadius.circular(AppSpacing.sm),
          ),
          child: Row(
            children: [
              for (final word in controller.predictions)
                Expanded(
                  child: InkWell(
                    onTap: () => controller.acceptPrediction(word),
                    child: Center(
                      child: Text(
                        word,
                        style: const TextStyle(
                          color: AppColorTokens.onSurface,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
