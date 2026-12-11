import 'package:flutter/material.dart';

import '../themes/design_tokens.dart';
import 'sales_action_button.dart';

/// Destructive or immutable confirmation modal (`UX-CMP-007`).
///
/// The dialog always names the action verb on the confirm button, traps focus
/// inside the route, and closes with Escape or the cancel action. Use [show]
/// for the common case; it resolves to `true` only when the user confirms.
class SalesConfirmDialog extends StatelessWidget {
  const SalesConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmLabel = 'Confirm',
    this.cancelLabel = 'Cancel',
    this.tone = SalesStatusTone.danger,
    this.loading = false,
    this.details,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final SalesStatusTone tone;
  final bool loading;
  final Widget? details;

  /// Shows the dialog and resolves to `true` when the action is confirmed.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    SalesStatusTone tone = SalesStatusTone.danger,
    Widget? details,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) => SalesConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        tone: tone,
        details: details,
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isDestructive = tone == SalesStatusTone.danger;
    final accent = tokens.statusForeground(tone);

    return PopScope(
      canPop: !loading,
      child: AlertDialog(
        icon: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: tokens.statusBackground(tone),
            borderRadius: BorderRadius.circular(tokens.radii.medium),
          ),
          child: Icon(_iconFor(tone), color: accent, size: 20),
        ),
        iconPadding: EdgeInsets.only(
          left: tokens.spacing.largeMedium,
          right: tokens.spacing.largeMedium,
          top: tokens.spacing.largeMedium,
        ),
        title: Text(title, textAlign: TextAlign.start),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message,
                style: textTheme.bodyMedium?.copyWith(
                  color: tokens.colors.textSecondary,
                ),
              ),
              if (details != null) ...[
                SizedBox(height: tokens.spacing.smallMedium),
                details!,
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: loading ? null : () => Navigator.of(context).pop(false),
            child: Text(cancelLabel),
          ),
          SalesActionButton(
            label: confirmLabel,
            onPressed: loading ? null : () => Navigator.of(context).pop(true),
            tone: isDestructive
                ? SalesButtonTone.destructive
                : SalesButtonTone.primary,
            size: SalesButtonSize.small,
            loading: loading,
          ),
        ],
      ),
    );
  }

  static IconData _iconFor(SalesStatusTone tone) => switch (tone) {
    SalesStatusTone.danger => Icons.warning_amber_rounded,
    SalesStatusTone.warning => Icons.info_outline,
    SalesStatusTone.info => Icons.info_outline,
    SalesStatusTone.success => Icons.check_circle_outline,
    SalesStatusTone.neutral => Icons.help_outline,
    SalesStatusTone.pending => Icons.schedule_outlined,
    SalesStatusTone.reconciliationRequired => Icons.sync_problem_outlined,
  };
}
