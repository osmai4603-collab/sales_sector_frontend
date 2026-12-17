import 'package:flutter/material.dart';

import '../themes/design_tokens.dart';

/// Status pill from `docs/ux/design.md` (`UX-CMP-005`).
///
/// Status is never colour-only: the widget always renders an icon and a text
/// label. Pass [icon] to override the semantic default.
class SalesStatusBadge extends StatelessWidget {
  const SalesStatusBadge({
    super.key,
    required this.label,
    this.tone = SalesStatusTone.neutral,
    this.icon,
    this.dense = false,
  });

  final String label;
  final SalesStatusTone tone;
  final IconData? icon;
  final bool dense;

  static IconData iconFor(SalesStatusTone tone) {
    return switch (tone) {
      SalesStatusTone.neutral => Icons.radio_button_unchecked,
      SalesStatusTone.info => Icons.info_outline,
      SalesStatusTone.success => Icons.check_circle_outline,
      SalesStatusTone.warning => Icons.warning_amber_rounded,
      SalesStatusTone.danger => Icons.error_outline,
      SalesStatusTone.pending => Icons.schedule_outlined,
      SalesStatusTone.reconciliationRequired => Icons.sync_problem_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final background = tokens.statusBackground(tone);
    final foreground = tokens.statusForeground(tone);
    final textStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: foreground,
      fontWeight: FontWeight.w500,
      height: 1.4,
    );

    return Semantics(
      container: true,
      label: label,
      child: ExcludeSemantics(
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: dense ? tokens.spacing.small : 10,
            vertical: dense ? 2 : 4,
          ),
          decoration: BoxDecoration(
            color: background,
            borderRadius: tokens.radii.pillRadius,
            border: Border.all(color: foreground.withValues(alpha: 0.28)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon ?? iconFor(tone),
                size: dense ? 12 : 14,
                color: foreground,
              ),
              SizedBox(width: dense ? 4 : 6),
              Flexible(
                child: Text(
                  label,
                  style: textStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
