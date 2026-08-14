import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/theme/color_tokens.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/primary_button.dart';
import 'package:ai_smart_keyboard_pro/presentation/home/keyboard_settings_controller.dart';

/// Same visual design as Phase 2, now wired to real state: navigation goes
/// through GoRouter, and "AI suggestions" is a live Riverpod-backed toggle
/// persisted via the settings repository (core/di -> domain -> data).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const _features = [
    _Feature(Icons.edit_note_rounded, 'AI Writing Assistant',
        'Rewrite, improve, summarize', AppColorTokens.badgeIndigo),
    _Feature(Icons.translate_rounded, 'Smart Translation',
        'Translate in 100+ languages', AppColorTokens.badgeTeal),
    _Feature(Icons.mic_rounded, 'Voice Typing', 'Speak & type in your language',
        AppColorTokens.badgeBlue),
    _Feature(Icons.document_scanner_rounded, 'OCR Text Scanner',
        'Extract text from images', AppColorTokens.badgePink),
    _Feature(Icons.forum_rounded, 'Smart Replies',
        'Generate context-aware replies', AppColorTokens.badgeOrange),
    _Feature(Icons.content_paste_rounded, 'Clipboard Intelligence',
        'Translate, rewrite, paste', AppColorTokens.badgeGreen),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final settingsAsync = ref.watch(keyboardSettingsControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          children: [
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: AppGradients.brand,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.keyboard_rounded,
                      color: Colors.white, size: 28),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: textTheme.headlineMedium,
                      children: const [
                        TextSpan(text: 'AI Smart\n'),
                        TextSpan(
                          text: 'Keyboard Pro',
                          style: TextStyle(color: AppColorTokens.primary),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'AI-Powered. Smart. Fast. Yours.',
              style: textTheme.bodyMedium
                  ?.copyWith(color: AppColorTokens.onSurfaceMuted),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppCard(
              onTap: () => context.pushNamed('keyboardPreview'),
              child: Row(
                children: [
                  const Icon(Icons.keyboard_alt_rounded,
                      color: AppColorTokens.primary, size: 22),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Keyboard Preview',
                            style: textTheme.bodyLarge
                                ?.copyWith(fontWeight: FontWeight.w600)),
                        Text('Basic QWERTY layout, tap to try',
                            style: textTheme.bodyMedium?.copyWith(
                                color: AppColorTokens.onSurfaceMuted)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: AppColorTokens.onSurfaceMuted),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              child: settingsAsync.when(
                loading: () => const SizedBox(
                  height: 24,
                  child:
                      Center(child: CircularProgressIndicator(strokeWidth: 2)),
                ),
                error: (e, _) => Text('Could not load settings',
                    style: textTheme.bodyMedium
                        ?.copyWith(color: AppColorTokens.error)),
                data: (settings) => Row(
                  children: [
                    const Icon(Icons.auto_awesome_rounded,
                        color: AppColorTokens.primary, size: 22),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('AI suggestions',
                              style: textTheme.bodyLarge
                                  ?.copyWith(fontWeight: FontWeight.w600)),
                          Text('Persisted via SharedPreferences repository',
                              style: textTheme.bodyMedium?.copyWith(
                                  color: AppColorTokens.onSurfaceMuted)),
                        ],
                      ),
                    ),
                    Switch(
                      value: settings.aiSuggestionsEnabled,
                      activeThumbColor: AppColorTokens.primary,
                      onChanged: (v) => ref
                          .read(keyboardSettingsControllerProvider.notifier)
                          .setAiSuggestionsEnabled(v),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Powerful AI Features', style: textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            Container(
              decoration: BoxDecoration(
                color: AppColorTokens.surfaceContainer,
                borderRadius: BorderRadius.circular(AppSpacing.keycapRadius),
                border: Border.all(color: AppColorTokens.outline),
              ),
              child: Column(
                children: [
                  for (int i = 0; i < _features.length; i++) ...[
                    _FeatureRow(feature: _features[i]),
                    if (i != _features.length - 1)
                      const Divider(height: 1, color: AppColorTokens.outline),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.workspace_premium_rounded,
                          color: AppColorTokens.tertiary, size: 20),
                      const SizedBox(width: AppSpacing.sm),
                      Text('Premium Experience',
                          style: textTheme.titleLarge?.copyWith(
                              color: AppColorTokens.tertiary, fontSize: 17)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Unlock all AI tools, themes, and advanced features.',
                    style: textTheme.bodyMedium
                        ?.copyWith(color: AppColorTokens.onSurfaceMuted),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PrimaryButton(label: 'Upgrade Now', onPressed: () {}),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Feature {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color badgeColor;
  const _Feature(this.icon, this.title, this.subtitle, this.badgeColor);
}

class _FeatureRow extends StatelessWidget {
  final _Feature feature;
  const _FeatureRow({required this.feature});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: feature.badgeColor.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(feature.icon, color: feature.badgeColor, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(feature.title,
                    style: textTheme.bodyLarge
                        ?.copyWith(fontWeight: FontWeight.w600)),
                Text(feature.subtitle,
                    style: textTheme.bodyMedium
                        ?.copyWith(color: AppColorTokens.onSurfaceMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
