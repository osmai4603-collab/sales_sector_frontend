import 'package:flutter/material.dart';

import '../../../application/models/view_models.dart';
import '../../../core/themes/design_tokens.dart';
import '../../../core/utils/currency_places.dart';
import '../../../core/widgets/sales_widgets.dart';

class PricingSummaryCard extends StatelessWidget {
  const PricingSummaryCard({
    super.key,
    required this.breakdown,
    required this.currency,
  });

  final PricingBreakdownViewModel breakdown;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final places = CurrencyPlaces.placesFor(currency);
    final discount =
        breakdown.lineDiscountTotal + breakdown.documentDiscountTotal;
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
              value: breakdown.subtotal.roundToPlaces(places).toPlainString(),
              currency: currency,
            ),
            _SummaryRow(
              label: isArabic ? 'الخصم' : 'Discount',
              value: discount.roundToPlaces(places).toPlainString(),
              danger: true,
              currency: currency,
            ),
            _SummaryRow(
              label: isArabic ? 'الضريبة' : 'Tax',
              value: breakdown.taxTotal.roundToPlaces(places).toPlainString(),
              currency: currency,
            ),
            const Divider(),
            _SummaryRow(
              label: isArabic ? 'الإجمالي' : 'Total',
              value: breakdown.total.roundToPlaces(places).toPlainString(),
              emphasize: true,
              currency: currency,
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
    required this.currency,
    this.emphasize = false,
    this.danger = false,
  });

  final String label;
  final String value;
  final bool emphasize;
  final bool danger;
  final String currency;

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
            currency: currency,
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
