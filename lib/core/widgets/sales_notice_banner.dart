import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../themes/design_tokens.dart';
import 'sales_status_badge.dart';

/// Inline or page-level notice from `docs/ux/design.md` (`UX-CMP-006`).
///
/// Use for errors, blockers and asynchronous projection notices. When a
/// [correlationId] is provided it is rendered in a monospace, copyable field so
/// support can trace 403/409/5xx responses (`NFR-002`).
class SalesNoticeBanner extends StatelessWidget {
  const SalesNoticeBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = SalesStatusTone.info,
    this.correlationId,
    this.errorCode,
    this.onCopied,
    this.copyTooltip = 'Copy correlation ID',
    this.copiedMessage = 'Copied',
    this.action,
  });

  final String message;
  final String? title;
  final SalesStatusTone tone;
  final String? correlationId;
  final String? errorCode;
  final VoidCallback? onCopied;
  final String copyTooltip;
  final String copiedMessage;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final background = tokens.statusBackground(tone);
    final foreground = tokens.statusForeground(tone);
    final hasCorrelation = correlationId != null && correlationId!.isNotEmpty;

    return Semantics(
      container: true,
      liveRegion: true,
      label: [title, message].whereType<String>().join('. '),
      child: Container(
        padding: EdgeInsets.all(tokens.spacing.smallMedium),
        decoration: BoxDecoration(
          color: background,
          borderRadius: tokens.radii.controlRadius,
          border: Border.all(color: foreground.withValues(alpha: 0.32)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(SalesStatusBadge.iconFor(tone), size: 18, color: foreground),
            SizedBox(width: tokens.spacing.small),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null && title!.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: tokens.spacing.extraSmall,
                      ),
                      child: Text(
                        title!,
                        style: textTheme.labelLarge?.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  Text(
                    message,
                    style: textTheme.bodyMedium?.copyWith(
                      color: foreground,
                      height: 1.5,
                    ),
                  ),
                  if (errorCode != null && errorCode!.isNotEmpty) ...[
                    SizedBox(height: tokens.spacing.extraSmall),
                    Text(
                      errorCode!,
                      style: textTheme.bodySmall?.copyWith(
                        color: foreground,
                        fontFamilyFallback: SalesFonts.numeric,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (hasCorrelation) ...[
                    SizedBox(height: tokens.spacing.small),
                    Row(
                      children: [
                        Flexible(
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: tokens.spacing.small,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: tokens.colors.bgSurface.withValues(
                                alpha: 0.65,
                              ),
                              borderRadius: BorderRadius.circular(
                                tokens.radii.small,
                              ),
                            ),
                            child: SelectableText(
                              correlationId!,
                              style: textTheme.bodySmall?.copyWith(
                                color: foreground,
                                fontFamilyFallback: SalesFonts.numeric,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: tokens.spacing.extraSmall),
                        IconButton(
                          tooltip: copyTooltip,
                          onPressed: () =>
                              _copy(context, correlationId!, copiedMessage),
                          icon: const Icon(Icons.copy_all_outlined, size: 18),
                          color: foreground,
                          style: IconButton.styleFrom(
                            minimumSize: const Size.square(28),
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (action != null) ...[
                    SizedBox(height: tokens.spacing.small),
                    action!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _copy(BuildContext context, String value, String message) async {
    await Clipboard.setData(ClipboardData(text: value));
    onCopied?.call();
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
