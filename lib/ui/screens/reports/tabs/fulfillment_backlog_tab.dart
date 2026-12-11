import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/themes/design_tokens.dart';
import '../../../../core/widgets/sales_widgets.dart';

class FulfillmentBacklogTab extends StatelessWidget {
  const FulfillmentBacklogTab({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final rows = const [
      ('SO-1042', 'شركة الأفق', '2026-12-07', 40, 24, 'جزئي'),
      ('SO-1038', 'المؤسسة التجارية', '2026-12-05', 25, 0, 'معلق'),
      ('SO-1031', 'الصفوة للتوريد', '2026-12-02', 18, 18, 'جزئي'),
    ];

    return ListView(
      padding: EdgeInsets.all(tokens.spacing.medium),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton.icon(
              onPressed: () => context.go('/deliveries/new'),
              icon: const Icon(Icons.local_shipping_outlined),
              label: Text(isArabic ? 'تسجيل تسليم' : 'Record delivery'),
            ),
          ],
        ),
        LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: DataTable(
                columns: [
                  DataColumn(label: Text(isArabic ? 'رقم الأمر' : 'Order')),
                  DataColumn(label: Text(isArabic ? 'العميل' : 'Customer')),
                  DataColumn(label: Text(isArabic ? 'التاريخ' : 'Date')),
                  DataColumn(label: Text(isArabic ? 'المطلوب' : 'Requested')),
                  DataColumn(label: Text(isArabic ? 'المسلّم' : 'Delivered')),
                  DataColumn(label: Text(isArabic ? 'الحالة' : 'Status')),
                ],
                rows: [
                  for (final row in rows)
                    DataRow(
                      cells: [
                        DataCell(Text(row.$1)),
                        DataCell(Text(row.$2)),
                        DataCell(SalesNumericText(row.$3)),
                        DataCell(SalesNumericText('${row.$4}')),
                        DataCell(SalesNumericText('${row.$5}')),
                        DataCell(
                          SalesStatusBadge(
                            label: row.$6,
                            tone: row.$5 == 0
                                ? SalesStatusTone.pending
                                : SalesStatusTone.warning,
                          ),
                        ),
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
