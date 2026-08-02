import 'package:flutter/material.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../domain/entities/ai_feature.dart';
import '../../../domain/entities/ai_tone.dart';
import '../keyboard_controller.dart';

class AiPanel extends StatefulWidget {
  final KeyboardController controller;

  const AiPanel({super.key, required this.controller});

  @override
  State<AiPanel> createState() => _AiPanelState();
}

class _AiPanelState extends State<AiPanel> {
  late final TextEditingController _textController;
  KeyboardController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: controller.aiInputText);
    controller.addListener(_syncTextIfChangedExternally);
  }

  void _syncTextIfChangedExternally() {
    if (_textController.text != controller.aiInputText) {
      _textController.value = _textController.value.copyWith(
        text: controller.aiInputText,
        selection:
            TextSelection.collapsed(offset: controller.aiInputText.length),
      );
    }
  }

  @override
  void dispose() {
    controller.removeListener(_syncTextIfChangedExternally);
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 260,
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
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final feature in AIFeature.values)
                            Padding(
                              padding:
                                  const EdgeInsets.only(right: AppSpacing.xs),
                              child: _Chip(
                                label: feature.label,
                                selected: controller.aiFeature == feature,
                                color: AppColorTokens.primary,
                                onTap: () => controller.setAiFeature(feature),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.keyboard_rounded,
                        size: 20, color: AppColorTokens.onSurfaceMuted),
                    onPressed: controller.toggleAiPanel,
                    tooltip: 'Back to keyboard',
                  ),
                ],
              ),
              if (controller.aiFeature == AIFeature.rewrite) ...[
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    for (final tone in AITone.values)
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.xs),
                        child: _Chip(
                          label: tone.label,
                          selected: controller.aiTone == tone,
                          color: AppColorTokens.badgeIndigo,
                          onTap: () => controller.setAiTone(tone),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: TextField(
                  controller: _textController,
                  maxLines: null,
                  expands: true,
                  style: const TextStyle(
                      color: AppColorTokens.onSurface, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Type or edit text…',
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
                  onChanged: controller.setAiInputText,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              FilledButton(
                onPressed: controller.isProcessingAi ? null : controller.runAi,
                style: FilledButton.styleFrom(
                    backgroundColor: AppColorTokens.primary),
                child: controller.isProcessingAi
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : Text(controller.aiFeature.label),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(child: _resultArea(context)),
            ],
          );
        },
      ),
    );
  }

  Widget _resultArea(BuildContext context) {
    if (controller.aiError != null) {
      return Text(controller.aiError!,
          style: const TextStyle(color: AppColorTokens.error, fontSize: 12));
    }

    if (controller.aiFeature == AIFeature.smartReply &&
        controller.aiSmartReplies.isNotEmpty) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final reply in controller.aiSmartReplies)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: OutlinedButton(
                  onPressed: () => controller.insertAiOutput(reply),
                  child: Text(reply, style: const TextStyle(fontSize: 12)),
                ),
              ),
          ],
        ),
      );
    }

    if (controller.aiOutputText.isEmpty) {
      return const Center(
        child: Text('Result will appear here',
            style:
                TextStyle(color: AppColorTokens.onSurfaceMuted, fontSize: 12)),
      );
    }

    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColorTokens.surfaceContainer,
                borderRadius: BorderRadius.circular(AppSpacing.sm),
              ),
              child: Text(controller.aiOutputText,
                  style: const TextStyle(
                      color: AppColorTokens.onSurface, fontSize: 13)),
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.send_rounded, color: AppColorTokens.primary),
          onPressed: () => controller.insertAiOutput(controller.aiOutputText),
          tooltip: 'Insert',
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _Chip(
      {required this.label,
      required this.selected,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? color : AppColorTokens.surfaceContainer,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? color : AppColorTokens.outline),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppColorTokens.onSurfaceMuted,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
