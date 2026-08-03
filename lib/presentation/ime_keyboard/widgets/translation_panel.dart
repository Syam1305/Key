import 'package:flutter/material.dart';
import '../../../core/keyboard_layout/supported_languages.dart';
import '../../../core/platform/translation_channel.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/color_tokens.dart';
import '../keyboard_controller.dart';

class TranslationPanel extends StatelessWidget {
  final KeyboardController controller;

  const TranslationPanel({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 240,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColorTokens.surfaceBase,
        border: Border(top: BorderSide(color: AppColorTokens.outline)),
      ),
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _LanguageDropdown(
                      value: controller.sourceLanguage,
                      onChanged: controller.setSourceLanguage,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.swap_horiz_rounded,
                        size: 20, color: AppColorTokens.onSurfaceMuted),
                    onPressed: controller.swapLanguages,
                    tooltip: 'Swap languages',
                  ),
                  Expanded(
                    child: _LanguageDropdown(
                      value: controller.targetLanguage,
                      onChanged: controller.setTargetLanguage,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.keyboard_rounded,
                        size: 20, color: AppColorTokens.onSurfaceMuted),
                    onPressed: controller.closePanel,
                    tooltip: 'Back to keyboard',
                  ),
                ],
              ),
              const SizedBox(height: 2),
              _OfflineBadge(
                sourceCode: controller.sourceLanguage.code,
                targetCode: controller.targetLanguage.code,
              ),
              const SizedBox(height: AppSpacing.xs),
              Expanded(
                child: TextField(
                  maxLines: null,
                  expands: true,
                  style: const TextStyle(
                      color: AppColorTokens.onSurface, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Type text to translate…',
                    hintStyle:
                        const TextStyle(color: AppColorTokens.onSurfaceMuted),
                    filled: true,
                    fillColor: AppColorTokens.surfaceContainer,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.sm),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.all(AppSpacing.sm),
                  ),
                  onChanged: controller.setTranslateInput,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: controller.isTranslating
                          ? null
                          : controller.runTranslation,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColorTokens.badgeTeal,
                        padding:
                            const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                      ),
                      child: controller.isTranslating
                          ? const SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('Translate'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              if (controller.translateError != null)
                Text(
                  controller.translateError!,
                  style: const TextStyle(
                      color: AppColorTokens.error, fontSize: 12),
                )
              else
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppColorTokens.surfaceContainer,
                            borderRadius: BorderRadius.circular(AppSpacing.sm),
                          ),
                          child: Text(
                            controller.translateOutput.isEmpty
                                ? 'Translation will appear here'
                                : controller.translateOutput,
                            style: TextStyle(
                              color: controller.translateOutput.isEmpty
                                  ? AppColorTokens.onSurfaceMuted
                                  : AppColorTokens.onSurface,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      IconButton(
                        icon: const Icon(Icons.send_rounded,
                            color: AppColorTokens.badgeTeal),
                        onPressed: controller.translateOutput.isEmpty
                            ? null
                            : controller.insertTranslation,
                        tooltip: 'Insert',
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _OfflineBadge extends StatefulWidget {
  final String sourceCode;
  final String targetCode;

  const _OfflineBadge({required this.sourceCode, required this.targetCode});

  @override
  State<_OfflineBadge> createState() => _OfflineBadgeState();
}

class _OfflineBadgeState extends State<_OfflineBadge> {
  bool? _downloaded;

  @override
  void initState() {
    super.initState();
    _check();
  }

  @override
  void didUpdateWidget(covariant _OfflineBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sourceCode != widget.sourceCode ||
        oldWidget.targetCode != widget.targetCode) {
      _downloaded = null;
      _check();
    }
  }

  Future<void> _check() async {
    final result = await TranslationChannel.isModelDownloaded(
      sourceCode: widget.sourceCode,
      targetCode: widget.targetCode,
    );
    if (mounted) setState(() => _downloaded = result);
  }

  @override
  Widget build(BuildContext context) {
    if (_downloaded == null) {
      return const SizedBox(height: 14);
    }

    final ready = _downloaded!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          ready ? Icons.offline_bolt_rounded : Icons.cloud_download_rounded,
          size: 12,
          color:
              ready ? AppColorTokens.badgeTeal : AppColorTokens.onSurfaceMuted,
        ),
        const SizedBox(width: 3),
        Text(
          ready ? 'Ready offline' : 'Downloads on first use',
          style: TextStyle(
            fontSize: 10,
            color: ready
                ? AppColorTokens.badgeTeal
                : AppColorTokens.onSurfaceMuted,
          ),
        ),
      ],
    );
  }
}

class _LanguageDropdown extends StatelessWidget {
  final SupportedLanguage value;
  final ValueChanged<SupportedLanguage> onChanged;

  const _LanguageDropdown({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return DropdownButton<String>(
      value: value.code,
      isExpanded: true,
      underline: const SizedBox.shrink(),
      dropdownColor: AppColorTokens.surfaceContainer,
      style: const TextStyle(color: AppColorTokens.onSurface, fontSize: 13),
      items: [
        for (final lang in SupportedLanguages.all)
          DropdownMenuItem(value: lang.code, child: Text(lang.label)),
      ],
      onChanged: (code) {
        if (code != null) onChanged(SupportedLanguages.byCode(code));
      },
    );
  }
}
