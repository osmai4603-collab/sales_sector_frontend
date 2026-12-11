import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/themes/design_tokens.dart';
import '../../../core/widgets/sales_widgets.dart';
import 'widgets/create_product_drawer.dart';
import 'widgets/product_detail_panel.dart';

enum ProductItemType { all, goods, service }

class ProductCatalogItem {
  const ProductCatalogItem({
    required this.itemRef,
    required this.sku,
    required this.nameAr,
    required this.nameEn,
    required this.itemType,
    required this.baseUomId,
    required this.taxCode,
    required this.isSellable,
  });

  final String itemRef;
  final String sku;
  final String nameAr;
  final String nameEn;
  final ProductItemType itemType;
  final String baseUomId;
  final String taxCode;
  final bool isSellable;
}

class ProductCatalogScreen extends StatefulWidget {
  const ProductCatalogScreen({
    super.key,
    this.initialProductId,
    this.canCreate = false,
  });

  final String? initialProductId;
  final bool canCreate;

  @override
  State<ProductCatalogScreen> createState() => _ProductCatalogScreenState();
}

class _ProductCatalogScreenState extends State<ProductCatalogScreen> {
  static const _items = [
    ProductCatalogItem(
      itemRef: 'ITEM-001',
      sku: 'SKU-CEMENT-01',
      nameAr: 'أسمنت بورتلاندي',
      nameEn: 'Portland Cement',
      itemType: ProductItemType.goods,
      baseUomId: 'UOM-BAG',
      taxCode: 'TAX-15',
      isSellable: true,
    ),
    ProductCatalogItem(
      itemRef: 'ITEM-002',
      sku: 'SKU-WATER-01',
      nameAr: 'خدمة توريد مياه',
      nameEn: 'Water Supply Service',
      itemType: ProductItemType.service,
      baseUomId: 'UOM-HOUR',
      taxCode: 'TAX-15',
      isSellable: true,
    ),
    ProductCatalogItem(
      itemRef: 'ITEM-003',
      sku: 'SKU-STEEL-01',
      nameAr: 'حديد تسليح',
      nameEn: 'Rebar',
      itemType: ProductItemType.goods,
      baseUomId: 'UOM-TON',
      taxCode: 'TAX-15',
      isSellable: true,
    ),
  ];

  final _searchController = TextEditingController();
  ProductItemType _filter = ProductItemType.all;
  ProductCatalogItem? _selected;
  bool _drawerOpen = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialProductId != null) {
      for (final item in _items) {
        if (item.itemRef == widget.initialProductId) _selected = item;
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ProductCatalogItem> get _filtered {
    final query = _searchController.text.trim().toLowerCase();
    return _items.where((item) {
      final matchesType =
          _filter == ProductItemType.all || item.itemType == _filter;
      final matchesQuery =
          query.isEmpty ||
          item.sku.toLowerCase().contains(query) ||
          item.itemRef.toLowerCase().contains(query) ||
          item.nameAr.contains(query) ||
          item.nameEn.toLowerCase().contains(query);
      return matchesType && matchesQuery;
    }).toList();
  }

  void _reset() {
    _searchController.clear();
    setState(() => _filter = ProductItemType.all);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final filtered = _filtered;

    return SafeArea(
      child: Stack(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: SalesLayout.maxContentWidth,
              ),
              child: Padding(
                padding: EdgeInsets.all(tokens.spacing.medium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            isArabic ? 'كتالوج المنتجات' : 'Product Catalog',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                        if (widget.canCreate)
                          FilledButton.icon(
                            onPressed: () => setState(() => _drawerOpen = true),
                            icon: const Icon(Icons.add),
                            label: Text(
                              isArabic ? 'إنشاء منتج' : 'Create product',
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: tokens.spacing.medium),
                    Wrap(
                      spacing: tokens.spacing.small,
                      runSpacing: tokens.spacing.small,
                      children: [
                        SizedBox(
                          width: 280,
                          child: TextField(
                            controller: _searchController,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              labelText: isArabic ? 'البحث' : 'Search',
                              prefixIcon: const Icon(Icons.search),
                            ),
                          ),
                        ),
                        DropdownButton<ProductItemType>(
                          value: _filter,
                          items: [
                            DropdownMenuItem(
                              value: ProductItemType.all,
                              child: Text(isArabic ? 'الكل' : 'All'),
                            ),
                            DropdownMenuItem(
                              value: ProductItemType.goods,
                              child: Text(isArabic ? 'سلع' : 'Goods'),
                            ),
                            DropdownMenuItem(
                              value: ProductItemType.service,
                              child: Text(isArabic ? 'خدمات' : 'Services'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) setState(() => _filter = value);
                          },
                        ),
                        TextButton(
                          onPressed: _reset,
                          child: Text(isArabic ? 'إعادة الضبط' : 'Reset'),
                        ),
                      ],
                    ),
                    SizedBox(height: tokens.spacing.small),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Card(
                              child: filtered.isEmpty
                                  ? Center(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            isArabic
                                                ? 'لا توجد نتائج'
                                                : 'No Results',
                                          ),
                                          TextButton(
                                            onPressed: _reset,
                                            child: Text(
                                              isArabic
                                                  ? 'إعادة الضبط'
                                                  : 'Reset',
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  : ListView.separated(
                                      itemCount: filtered.length,
                                      separatorBuilder: (_, _) =>
                                          const Divider(height: 1),
                                      itemBuilder: (context, index) {
                                        final item = filtered[index];
                                        return ListTile(
                                          selected:
                                              _selected?.itemRef ==
                                              item.itemRef,
                                          leading: Icon(
                                            item.itemType ==
                                                    ProductItemType.goods
                                                ? Icons.inventory_2_outlined
                                                : Icons
                                                      .miscellaneous_services_outlined,
                                          ),
                                          title: Text(
                                            isArabic
                                                ? item.nameAr
                                                : item.nameEn,
                                          ),
                                          subtitle: Directionality(
                                            textDirection: TextDirection.ltr,
                                            child: Text(
                                              '${item.sku} · ${item.itemRef}',
                                            ),
                                          ),
                                          trailing: SalesStatusBadge(
                                            label: item.isSellable
                                                ? (isArabic
                                                      ? 'قابل للبيع'
                                                      : 'Sellable')
                                                : (isArabic
                                                      ? 'غير قابل للبيع'
                                                      : 'Not sellable'),
                                            tone: item.isSellable
                                                ? SalesStatusTone.success
                                                : SalesStatusTone.neutral,
                                          ),
                                          onTap: () {
                                            setState(() => _selected = item);
                                            context.go(
                                              '/products/${item.itemRef}',
                                            );
                                          },
                                        );
                                      },
                                    ),
                            ),
                          ),
                          if (_selected != null) ...[
                            SizedBox(width: tokens.spacing.small),
                            SizedBox(
                              width: 340,
                              child: ProductDetailPanel(
                                item: _selected!,
                                onClose: () {
                                  setState(() => _selected = null);
                                  context.go('/products');
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_drawerOpen)
            Positioned(
              right: Directionality.of(context) == TextDirection.rtl ? 0 : null,
              left: Directionality.of(context) == TextDirection.ltr ? 0 : null,
              top: 0,
              bottom: 0,
              child: CreateProductDrawer(
                onClose: () => setState(() => _drawerOpen = false),
              ),
            ),
        ],
      ),
    );
  }
}
