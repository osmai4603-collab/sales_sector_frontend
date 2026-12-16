import 'package:flutter/material.dart';

import '../../core/themes/design_tokens.dart';
import '../../core/widgets/sales_notice_banner.dart';

class GlobalErrorAlertBanner extends StatelessWidget {
  const GlobalErrorAlertBanner({
    super.key,
    required this.status,
    required this.message,
    this.code,
    required this.correlationId,
  });

  final int status;
  final String message;
  final String? code;
  final String? correlationId;

  @override
  Widget build(BuildContext context) {
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final tokens = SalesThemeTokens.of(context);
    final tone = status == 403
        ? SalesStatusTone.warning
        : status >= 500
        ? SalesStatusTone.danger
        : SalesStatusTone.info;

    return Padding(
      padding: EdgeInsets.all(tokens.spacing.small),
      child: SalesNoticeBanner(
        title: isArabic
            ? 'تعذر إكمال الطلب ($status)'
            : 'Request failed ($status)',
        errorCode: code,
        message: message,
        tone: tone,
        correlationId: correlationId,
        copyTooltip: isArabic ? 'نسخ رمز التتبع' : 'Copy correlation ID',
        copiedMessage: isArabic ? 'تم النسخ' : 'Copied',
      ),
    );
  }
}
