import 'package:flutter/material.dart';

import '../../core/themes/design_tokens.dart';

class SessionExpiredModalOverlay extends StatelessWidget {
  const SessionExpiredModalOverlay({super.key, required this.onReauthenticate});

  final VoidCallback onReauthenticate;

  @override
  Widget build(BuildContext context) {
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final tokens = SalesThemeTokens.of(context);
    return ColoredBox(
      color: tokens.colors.textPrimary.withValues(alpha: 0.4),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isArabic ? 'انتهت الجلسة' : 'Session expired',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isArabic
                        ? 'تعذر التحقق من جلستك. ستبقى الحالة الحالية في الذاكرة.'
                        : 'Your session could not be verified. Your current state will remain in memory.',
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: onReauthenticate,
                    child: Text(
                      isArabic ? 'إعادة المصادقة' : 'Re-authenticate',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
