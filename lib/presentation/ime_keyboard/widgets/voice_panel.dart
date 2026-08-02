import 'package:flutter/material.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/color_tokens.dart';
import '../keyboard_controller.dart';

/// The "Listening…" surface shown while voice typing is active — a small
/// animated waveform driven by real mic RMS levels from
/// `VoiceRecognitionChannel.kt`, plus the live partial transcript so the
/// user can see what's being recognized before it commits.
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
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.keyboard_rounded,
                        size: 20, color: AppColorTokens.onSurfaceMuted),
                    onPressed: controller.closePanel,
                    tooltip: 'Back to keyboard',
                  ),
                ],
              ),
              if (hasError) ...[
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
