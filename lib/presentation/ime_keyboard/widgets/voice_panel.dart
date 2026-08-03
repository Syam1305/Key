import 'package:flutter/material.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/color_tokens.dart';
import '../keyboard_controller.dart';

class VoicePanel extends StatelessWidget {
  final KeyboardController controller;

  const VoicePanel({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColorTokens.surfaceBase,
        border: Border(top: BorderSide(color: AppColorTokens.outline)),
      ),
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final hasError = controller.voiceError != null;

          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  TextButton.icon(
                    onPressed: controller.cycleVoiceLanguage,
                    icon: const Icon(Icons.language_rounded,
                        size: 16, color: AppColorTokens.onSurfaceMuted),
                    label: Text(
                      controller.activeVoiceLanguage.label,
                      style: const TextStyle(
                        color: AppColorTokens.onSurfaceMuted,
                        fontSize: 12,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                  const Spacer(),
                  _TranslateToggle(controller: controller),
                  IconButton(
                    icon: const Icon(Icons.keyboard_rounded,
                        size: 20, color: AppColorTokens.onSurfaceMuted),
                    onPressed: controller.closePanel,
                    tooltip: 'Back to keyboard',
                  ),
                ],
              ),
              if (controller.isTranslatingVoice) ...[
                const SizedBox(height: AppSpacing.md),
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColorTokens.badgeTeal,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                const Text(
                  'Translating…',
                  style: TextStyle(
                      color: AppColorTokens.badgeTeal,
                      fontWeight: FontWeight.w600),
                ),
              ] else if (hasError) ...[
                const Icon(Icons.mic_off_rounded,
                    color: AppColorTokens.error, size: 32),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  controller.voiceError!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: AppColorTokens.error, fontSize: 13),
                ),
              ] else ...[
                _Waveform(
                    level: controller.micLevel, active: controller.isListening),
                const SizedBox(height: AppSpacing.md),
                Text(
                  controller.isListening ? 'Listening…' : 'Starting…',
                  style: const TextStyle(
                      color: AppColorTokens.badgeBlue,
                      fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpacing.sm),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: Text(
                    controller.liveTranscript.isEmpty
                        ? 'Say something…'
                        : controller.liveTranscript,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: controller.liveTranscript.isEmpty
                          ? AppColorTokens.onSurfaceMuted
                          : AppColorTokens.onSurface,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextButton.icon(
                  onPressed: controller.toggleVoice,
                  icon: const Icon(Icons.stop_circle_rounded, size: 18),
                  label: const Text('Stop'),
                  style: TextButton.styleFrom(
                      foregroundColor: AppColorTokens.badgeBlue),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _TranslateToggle extends StatelessWidget {
  final KeyboardController controller;

  const _TranslateToggle({required this.controller});

  @override
  Widget build(BuildContext context) {
    final on = controller.translateVoiceInput;
    return GestureDetector(
      onTap: controller.toggleVoiceTranslation,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding:
            const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
        decoration: BoxDecoration(
          color: on
              ? AppColorTokens.badgeTeal.withValues(alpha: 0.20)
              : Colors.transparent,
          border: Border.all(
            color: on ? AppColorTokens.badgeTeal : AppColorTokens.outline,
          ),
          borderRadius: BorderRadius.circular(AppSpacing.sm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.translate_rounded,
                size: 14,
                color: on
                    ? AppColorTokens.badgeTeal
                    : AppColorTokens.onSurfaceMuted),
            const SizedBox(width: 4),
            Text(
              '→ ${controller.targetLanguage.label}',
              style: TextStyle(
                fontSize: 11,
                color: on
                    ? AppColorTokens.badgeTeal
                    : AppColorTokens.onSurfaceMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Waveform extends StatefulWidget {
  final double level;
  final bool active;

  const _Waveform({required this.level, required this.active});

  @override
  State<_Waveform> createState() => _WaveformState();
}

class _WaveformState extends State<_Waveform>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ticker;

  @override
  void initState() {
    super.initState();
    _ticker =
        AnimationController(vsync: this, duration: const Duration(seconds: 1))
          ..repeat();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ticker,
      builder: (context, _) {
        return SizedBox(
          height: 40,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(7, (i) {
              final phase = (_ticker.value + i * 0.13) % 1.0;
              final wobble =
                  (0.5 + 0.5 * (phase < 0.5 ? phase * 2 : (1 - phase) * 2));
              final base = widget.active ? (0.25 + widget.level * 0.75) : 0.15;
              final height = (10 + base * wobble * 30).clamp(6.0, 40.0);
              return AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: 4,
                height: height,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: AppColorTokens.badgeBlue,
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
