import 'package:flutter/material.dart';

import '../../../../core/themes/design_tokens.dart';
import '../../../../core/widgets/sales_widgets.dart';

class SalesSummaryTab extends StatefulWidget {
  const SalesSummaryTab({super.key, this.initialFrom, this.initialTo});

  final String? initialFrom;
  final String? initialTo;

  @override
  State<SalesSummaryTab> createState() => _SalesSummaryTabState();
}

class _SalesSummaryTabState extends State<SalesSummaryTab> {
  late final TextEditingController _fromController;
  late final TextEditingController _toController;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fromController = TextEditingController(
      text: widget.initialFrom ?? '2026-12-01',
    );
    _toController = TextEditingController(
      text: widget.initialTo ?? '2026-12-11',
    );
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  void _validate() {
    final from = DateTime.tryParse(_fromController.text);
    final to = DateTime.tryParse(_toController.text);
    setState(() {
      _error = from == null || to == null
          ? 'Enter valid Gregorian dates'
          : from.isAfter(to)
          ? 'from > to'
          : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final rows = const [
      ('2026-12-11', '8', '12,500', '9,800', '6,200'),
      ('2026-12-10', '11', '18,300', '14,100', '10,400'),
      ('2026-12-09', '6', '7,900', '7,200', '5,100'),
    ];

    return ListView(
      padding: EdgeInsets.all(tokens.spacing.medium),
      children: [
        Wrap(
          spacing: tokens.spacing.small,
          runSpacing: tokens.spacing.small,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            SizedBox(
              width: 180,
              child: TextField(
                controller: _fromController,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(labelText: 'From / من'),
              ),
            ),
            SizedBox(
              width: 180,
              child: TextField(
                controller: _toController,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(labelText: 'To / إلى'),
              ),
            ),
            FilledButton(
              onPressed: _validate,
              child: Text(isArabic ? 'تطبيق' : 'Apply'),
            ),
          ],
        ),
        if (_error != null)
          Padding(
            padding: EdgeInsets.only(top: tokens.spacing.small),
            child: Text(
              _error!,
              style: TextStyle(color: tokens.colors.dangerFg),
            ),
          ),
        SizedBox(height: tokens.spacing.medium),
        LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: DataTable(
                columns: [
                  DataColumn(label: Text(isArabic ? 'التاريخ' : 'Date')),
                  DataColumn(
                    label: Text(isArabic ? 'الأوامر المؤكدة' : 'Confirmed'),
                  ),
                  DataColumn(label: Text(isArabic ? 'المبيعات' : 'Sales')),
                  DataColumn(label: Text(isArabic ? 'الفواتير' : 'Invoices')),
                  DataColumn(
                    label: Text(isArabic ? 'التحصيلات' : 'Collections'),
                  ),
                ],
                rows: [
                  for (final row in rows)
                    DataRow(
                      cells: [
                        DataCell(SalesNumericText(row.$1)),
                        DataCell(SalesNumericText(row.$2)),
                        DataCell(SalesNumericText(row.$3, currency: 'YER')),
                        DataCell(SalesNumericText(row.$4, currency: 'YER')),
                        DataCell(SalesNumericText(row.$5, currency: 'YER')),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
