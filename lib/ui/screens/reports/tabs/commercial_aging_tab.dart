import 'package:flutter/material.dart';

import '../../../../core/themes/design_tokens.dart';
import '../../../../core/widgets/sales_widgets.dart';

class CommercialAgingTab extends StatefulWidget {
  const CommercialAgingTab({
    super.key,
    this.initialPage = 1,
    this.initialPageSize = 50,
  });

  final int initialPage;
  final int initialPageSize;

  @override
  State<CommercialAgingTab> createState() => _CommercialAgingTabState();
}

class _CommercialAgingTabState extends State<CommercialAgingTab> {
  late int _page;
  late int _pageSize;
  String? _error;

  @override
  void initState() {
    super.initState();
    _page = widget.initialPage > 0 ? widget.initialPage : 1;
    if (widget.initialPageSize > 200) {
      _pageSize = 200;
      _error = 'page_size <= 200';
    } else {
      _pageSize = widget.initialPageSize > 0 ? widget.initialPageSize : 50;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final rows = const [
      ('C-001', 'شركة الأفق', '12,500', '0', '8,000', '4,500'),
      ('C-008', 'المؤسسة التجارية', '26,800', '5,200', '11,600', '10,000'),
      ('C-014', 'الصفوة للتوريد', '9,300', '9,300', '0', '0'),
    ];

    return ListView(
      padding: EdgeInsets.all(tokens.spacing.medium),
      children: [
        Row(
          children: [
            DropdownButton<int>(
              value: _pageSize,
              items: const [25, 50, 100, 200]
                  .map(
                    (value) =>
                        DropdownMenuItem(value: value, child: Text('$value')),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _pageSize = value);
              },
            ),
            SizedBox(width: tokens.spacing.small),
            Text(isArabic ? 'لكل صفحة' : 'per page'),
            if (_error != null) ...[
              SizedBox(width: tokens.spacing.small),
              Text(_error!, style: TextStyle(color: tokens.colors.dangerFg)),
            ],
          ],
        ),
        SizedBox(height: tokens.spacing.small),
        LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: DataTable(
                columns: [
                  DataColumn(label: Text(isArabic ? 'العميل' : 'Customer')),
                  DataColumn(label: Text(isArabic ? 'الإجمالي' : 'Total')),
                  DataColumn(label: Text(isArabic ? 'حالياً' : 'Current')),
                  DataColumn(label: Text(isArabic ? '31-60' : '31-60')),
                  DataColumn(label: Text(isArabic ? '61+' : '61+')),
                ],
                rows: [
                  for (final row in rows)
                    DataRow(
                      cells: [
                        DataCell(Text('${row.$1} · ${row.$2}')),
                        DataCell(SalesNumericText(row.$3, currency: 'YER')),
                        DataCell(SalesNumericText(row.$4, currency: 'YER')),
                        DataCell(SalesNumericText(row.$5, currency: 'YER')),
                        DataCell(
                          SalesStatusBadge(
                            label: row.$6,
                            tone: row.$6 == '0'
                                ? SalesStatusTone.success
                                : SalesStatusTone.danger,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: _page > 1 ? () => setState(() => _page--) : null,
              icon: const Icon(Icons.chevron_left),
            ),
            Text('$_page'),
            IconButton(
              onPressed: () => setState(() => _page++),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ],
    );
  }
}
