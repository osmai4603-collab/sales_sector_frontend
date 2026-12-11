import 'package:flutter/material.dart';

import '../themes/design_tokens.dart';

/// Visual weight of an action button.
enum SalesButtonTone { primary, secondary, destructive }

/// Size of an action button (`sm` for dense tables, `md` elsewhere).
enum SalesButtonSize { small, medium }

/// Token-driven action button (`UX-CMP-002`).
///
/// Shows an inline spinner while [loading], disables the button immediately and
/// exposes [disabledReason] through a tooltip and accessibility hint when the
/// action is unavailable (for example segregation-of-duties blocks).
class SalesActionButton extends StatelessWidget {
  const SalesActionButton({
    super.key,
    required this.label,
    this.onPressed,
    this.tone = SalesButtonTone.primary,
    this.size = SalesButtonSize.medium,
    this.icon,
    this.loading = false,
    this.disabledReason,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final SalesButtonTone tone;
  final SalesButtonSize size;
  final IconData? icon;
  final bool loading;
  final String? disabledReason;
  final bool expand;

  bool get _enabled => onPressed != null && !loading;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final theme = Theme.of(context);
    final height = size == SalesButtonSize.small
        ? 32.0
        : tokens.density.controlHeight;
    final horizontalPadding = size == SalesButtonSize.small
        ? tokens.spacing.small
        : tokens.spacing.medium;

    final foreground = switch (tone) {
      SalesButtonTone.primary => tokens.colors.onActionPrimary,
      SalesButtonTone.secondary => tokens.colors.textPrimary,
      SalesButtonTone.destructive => tokens.colors.bgSurface,
    };

    final destructiveStyle = FilledButton.styleFrom(
      backgroundColor: tokens.colors.dangerFg,
      foregroundColor: tokens.colors.bgSurface,
      disabledBackgroundColor: tokens.colors.bgSubtle,
      disabledForegroundColor: tokens.colors.textSecondary,
      minimumSize: Size(0, height),
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      textStyle: theme.textTheme.labelLarge,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: tokens.radii.controlRadius),
    );

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading) ...[
          SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: _enabled ? foreground : tokens.colors.textSecondary,
            ),
          ),
          SizedBox(width: tokens.spacing.small),
        ] else if (icon != null) ...[
          Icon(icon, size: 18),
          SizedBox(width: tokens.spacing.small),
        ],
        Text(label),
      ],
    );

    final button = switch (tone) {
      SalesButtonTone.primary => FilledButton(
        onPressed: _enabled ? onPressed : null,
        style: FilledButton.styleFrom(
          minimumSize: Size(0, height),
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          textStyle: theme.textTheme.labelLarge,
        ),
        child: content,
      ),
      SalesButtonTone.secondary => OutlinedButton(
        onPressed: _enabled ? onPressed : null,
        style: OutlinedButton.styleFrom(
          minimumSize: Size(0, height),
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          textStyle: theme.textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: tokens.radii.controlRadius,
          ),
        ),
        child: content,
      ),
      SalesButtonTone.destructive => FilledButton(
        onPressed: _enabled ? onPressed : null,
        style: destructiveStyle,
        child: content,
      ),
    };

    final wrapped = expand
        ? SizedBox(width: double.infinity, child: button)
        : button;

    return Semantics(
      container: true,
      button: true,
      enabled: _enabled,
      hint: disabledReason,
      child: disabledReason == null || disabledReason!.isEmpty
          ? wrapped
          : Tooltip(
              message: disabledReason!,
              excludeFromSemantics: true,
              child: wrapped,
            ),
    );
  }
}
