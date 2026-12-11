import 'package:flutter/material.dart';

import '../../../core/themes/design_tokens.dart';
import '../../../core/widgets/sales_widgets.dart';

class PricingSummaryCard extends StatelessWidget {
  const PricingSummaryCard({
    super.key,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.total,
  });

  final double subtotal;
  final double discount;
  final double tax;
  final double total;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    String amount(double value) => value.toStringAsFixed(2);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isArabic ? 'ملخص التسعير' : 'Pricing summary',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: tokens.spacing.medium),
            _SummaryRow(
              label: isArabic ? 'الإجمالي الفرعي' : 'Subtotal',
              value: amount(subtotal),
            ),
            _SummaryRow(
              label: isArabic ? 'الخصم' : 'Discount',
              value: amount(discount),
              danger: true,
            ),
            _SummaryRow(
              label: isArabic ? 'الضريبة 5%' : 'Tax 5%',
              value: amount(tax),
            ),
            const Divider(),
            _SummaryRow(
              label: isArabic ? 'الإجمالي' : 'Total',
              value: amount(total),
              emphasize: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasize = false,
    this.danger = false,
  });

  final String label;
  final String value;
  final bool emphasize;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacing.extraSmall),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: emphasize
                  ? Theme.of(context).textTheme.titleMedium
                  : Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          SalesNumericText(
            value,
            currency: 'YER',
            style: TextStyle(
              color: danger ? tokens.colors.dangerFg : null,
              fontWeight: emphasize ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
