import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/themes/design_tokens.dart';
import '../../../core/utils/currency_places.dart';
import '../../../core/utils/decimal_money.dart';
import 'order_models.dart';

class OrderLinesTable extends StatelessWidget {
  const OrderLinesTable({
    super.key,
    required this.lines,
    required this.currency,
  });

  final List<SalesOrderLineData> lines;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final table = DataTable(
      columnSpacing: tokens.spacing.medium,
      headingRowColor: WidgetStatePropertyAll(tokens.colors.bgSubtle),
      columns: [
        DataColumn(label: Text(isArabic ? 'الصنف' : 'Item')),
        DataColumn(label: Text(isArabic ? 'الكمية' : 'Qty'), numeric: true),
        DataColumn(
          label: Text(isArabic ? 'سعر الوحدة' : 'Unit price'),
          numeric: true,
        ),
        DataColumn(label: Text(isArabic ? 'الضريبة' : 'Tax'), numeric: true),
        DataColumn(
          label: Text(isArabic ? 'إجمالي السطر' : 'Line total'),
          numeric: true,
        ),
      ],
      rows: [
        for (final line in lines)
          DataRow(
            cells: [
              DataCell(
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 180),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(line.name(isArabic)),
                      Directionality(
                        textDirection: ui.TextDirection.ltr,
                        child: Text(
                          line.sku,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: tokens.colors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              DataCell(_numeric(line.quantity.toString())),
              DataCell(_numeric(_amount(line.unitPrice))),
              DataCell(_numeric(_amount(line.taxAmount))),
              DataCell(_numeric(_amount(line.lineTotal))),
            ],
          ),
      ],
    );

    return Container(
      decoration: BoxDecoration(
        color: tokens.colors.bgSurface,
        border: Border.all(color: tokens.colors.borderDefault),
        borderRadius: tokens.radii.controlRadius,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.all(tokens.spacing.medium),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    isArabic ? 'بنود أمر البيع' : 'Sales order lines',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  isArabic ? '${lines.length} بنود' : '${lines.length} lines',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: tokens.colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: tokens.colors.borderDefault),
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: table),
        ],
      ),
    );
  }

  Widget _numeric(String value) => Directionality(
    textDirection: ui.TextDirection.ltr,
    child: Text(value, textAlign: TextAlign.end),
  );

  String _amount(DecimalMoney value) =>
      NumberFormat.currency(
        name: currency,
        decimalDigits: CurrencyPlaces.placesFor(currency),
      ).format(
        double.parse(
          value
              .roundToPlaces(CurrencyPlaces.placesFor(currency))
              .toPlainString(),
        ),
      );
}
