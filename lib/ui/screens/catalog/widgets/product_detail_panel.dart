import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_api/sales_api.dart';

import '../../../../core/themes/design_tokens.dart';
import '../../../../application/models/models.dart';

class ProductDetailPanel extends StatelessWidget {
  const ProductDetailPanel({
    super.key,
    required this.item,
    required this.uoms,
    required this.onClose,
  });

  final SellableItemViewModel item;
  final List<UnitOfMeasure> uoms;
  final VoidCallback onClose;

  String _uomLabel(String id) {
    for (final uom in uoms) {
      if (uom.id == id) return '${uom.code} · ${uom.name}';
    }
    return id;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: isArabic ? 'إغلاق' : 'Close',
                  onPressed: onClose,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(),
            for (final entry in [
              ('SKU', item.sku),
              ('ItemRef', item.itemRef),
              ('BaseUOMID', _uomLabel(item.baseUomId)),
              ('TaxCode', item.taxCode ?? '-'),
            ])
              Padding(
                padding: EdgeInsets.symmetric(
                  vertical: tokens.spacing.extraSmall,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.$1,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(entry.$2, style: tokens.numericStyle),
                    ),
                  ],
                ),
              ),
            const Spacer(),
            FilledButton.icon(
              onPressed: () => context.go('/pricing-simulator'),
              icon: const Icon(Icons.calculate_outlined),
              label: Text(
                isArabic ? 'فتح في حاسبة التسعير' : 'Open in pricing simulator',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
