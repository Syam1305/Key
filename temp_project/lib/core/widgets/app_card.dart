import 'package:flutter/material.dart';
import '../theme/app_spacing.dart';
import '../theme/color_tokens.dart';

/// Base surface container used by feature/settings cards app-wide, so
/// every card shares the same radius/border/fill without repeating the
/// `BoxDecoration` at every call site.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColorTokens.surfaceContainer,
        borderRadius: BorderRadius.circular(AppSpacing.keycapRadius),
        border: Border.all(color: AppColorTokens.outline),
      ),
      child: child,
    );

    if (onTap == null) return content;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppSpacing.keycapRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.keycapRadius),
        child: content,
      ),
    );
  }
}
