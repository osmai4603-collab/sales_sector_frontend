import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/themes/design_tokens.dart';
import '../product_catalog_screen.dart';

class ProductDetailPanel extends StatelessWidget {
  const ProductDetailPanel({
    super.key,
    required this.item,
    required this.onClose,
  });

  final ProductCatalogItem item;
  final VoidCallback onClose;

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
                    isArabic ? item.nameAr : item.nameEn,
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
              ('BaseUOMID', item.baseUomId),
              ('TaxCode', item.taxCode),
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
