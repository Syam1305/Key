import 'package:flutter/material.dart';

import '../keyboard_controller.dart';

/// Real prefix-based suggestions; tapping one completes the current word.
class PredictionBar extends StatelessWidget {
  final KeyboardController controller;

  const PredictionBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller.predictionsListenable,
      builder: (context, _) {
        if (controller.predictions.isEmpty) {
          return const SizedBox(height: 28);
        }

        return Container(
          height: 28,
          margin: const EdgeInsets.only(bottom: 2),
          decoration: const BoxDecoration(
            color: Color(0xFFFFFFFF),
            border: Border(
              top: BorderSide(color: Color(0xFFE7EAF0), width: 0.5),
              bottom: BorderSide(color: Color(0xFFE7EAF0), width: 0.5),
            ),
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF2B323B),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0,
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
