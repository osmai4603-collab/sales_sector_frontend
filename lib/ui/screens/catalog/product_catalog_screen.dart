import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_api/sales_api.dart';

import '../../../application/core/application_core.dart';
import '../../../application/features/features.dart';
import '../../../application/models/models.dart';
import '../../../core/themes/design_tokens.dart';
import '../../../core/widgets/sales_widgets.dart';
import '../../../core/di/injection.dart';
import 'widgets/create_product_drawer.dart';
import 'widgets/product_detail_panel.dart';

enum ProductItemType { all, goods, service }

class ProductCatalogScreen extends StatefulWidget {
  const ProductCatalogScreen({
    super.key,
    this.initialProductId,
    this.canCreate = false,
    this.controller,
  });

  final String? initialProductId;
  final bool canCreate;
  final CatalogController? controller;

  @override
  State<ProductCatalogScreen> createState() => _ProductCatalogScreenState();
}

class _ProductCatalogScreenState extends State<ProductCatalogScreen> {
  final _searchController = TextEditingController();
  ProductItemType _filter = ProductItemType.all;
  SellableItemViewModel? _selected;
  bool _drawerOpen = false;
  late final CatalogController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? sl<CatalogController>();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (_ownsController) _controller.close();
    super.dispose();
  }

  Future<void> _load() async {
    await Future.wait([_controller.load(), _controller.loadUoms()]);
    if (!mounted) return;
    if (widget.initialProductId != null) {
      await _selectFromServer(widget.initialProductId!);
    }
  }

  Future<void> _selectFromServer(String id) async {
    await _controller.get(id);
    if (!mounted) return;
    final detail = _controller.detailState;
    setState(() {
      _selected = detail is AsyncSuccess<SellableItemViewModel>
          ? detail.data
          : null;
    });
  }

  List<SellableItemViewModel> _filtered(List<SellableItemViewModel> items) {
    final query = _searchController.text.trim().toLowerCase();
    return items.where((item) {
      final itemType = item.itemType.toUpperCase();
      final matchesType =
          _filter == ProductItemType.all ||
          (_filter == ProductItemType.goods && itemType == 'GOODS') ||
          (_filter == ProductItemType.service && itemType == 'SERVICE');
      final matchesQuery =
          query.isEmpty ||
          item.sku.toLowerCase().contains(query) ||
          item.itemRef.toLowerCase().contains(query) ||
          item.name.toLowerCase().contains(query);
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

    return SafeArea(
      child:
          BlocBuilder<
            CatalogController,
            AsyncViewState<List<SellableItemViewModel>>
          >(
            bloc: _controller,
            builder: (context, state) {
              return Stack(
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
                                    isArabic
                                        ? 'كتالوج المنتجات'
                                        : 'Product Catalog',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.headlineSmall,
                                  ),
                                ),
                                if (widget.canCreate)
                                  FilledButton.icon(
                                    onPressed: () =>
                                        setState(() => _drawerOpen = true),
                                    icon: const Icon(Icons.add),
                                    label: Text(
                                      isArabic
                                          ? 'إنشاء منتج'
                                          : 'Create product',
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
                                      child: Text(
                                        isArabic ? 'خدمات' : 'Services',
                                      ),
                                    ),
                                  ],
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() => _filter = value);
                                    }
                                  },
                                ),
                                TextButton(
                                  onPressed: _reset,
                                  child: Text(
                                    isArabic ? 'إعادة الضبط' : 'Reset',
                                  ),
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
                                      child: _buildListState(
                                        context,
                                        state,
                                        isArabic,
                                        tokens,
                                      ),
                                    ),
                                  ),
                                  if (_selected != null) ...[
                                    SizedBox(width: tokens.spacing.small),
                                    SizedBox(
                                      width: 340,
                                      child: ProductDetailPanel(
                                        item: _selected!,
                                        uoms: _uoms,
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
                  if (_drawerOpen) ...[
                    Positioned.fill(
                      child: GestureDetector(
                        onTap: () => setState(() => _drawerOpen = false),
                        child: ColoredBox(
                          color: tokens.colors.textPrimary.withValues(
                            alpha: 0.35,
                          ),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      end: 0,
                      top: 0,
                      bottom: 0,
                      child: CreateProductDrawer(
                        uoms: _uoms,
                        onClose: () => setState(() => _drawerOpen = false),
                        onSubmit: (input) async {
                          final result = await _controller.create(input);
                          return result
                              is CommandSuccess<SellableItemViewModel>;
                        },
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
    );
  }

  List<UnitOfMeasure> get _uoms {
    final state = _controller.uomsState;
    return state is AsyncSuccess<List<UnitOfMeasure>> ? state.data : const [];
  }

  Widget _buildListState(
    BuildContext context,
    AsyncViewState<List<SellableItemViewModel>> state,
    bool isArabic,
    SalesThemeTokens tokens,
  ) {
    if (state is AsyncLoading || state is AsyncInitial) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state is AsyncFailure<List<SellableItemViewModel>>) {
      final error = state.error;
      return SingleChildScrollView(
        padding: EdgeInsets.all(tokens.spacing.medium),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 96),
          child: Center(
            child: SalesNoticeBanner(
              tone: SalesStatusTone.danger,
              title: isArabic
                  ? 'تعذر تحميل الكتالوج'
                  : 'Unable to load catalog',
              message: error.message,
              errorCode: error.code?.toString(),
              correlationId: error.correlationId,
              action: TextButton(
                onPressed: _controller.load,
                child: Text(isArabic ? 'إعادة المحاولة' : 'Retry'),
              ),
            ),
          ),
        ),
      );
    }
    if (state is AsyncEmpty) {
      return SingleChildScrollView(
        padding: EdgeInsets.all(tokens.spacing.medium),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 96),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(isArabic ? 'لا توجد منتجات' : 'No products'),
                TextButton(
                  onPressed: _controller.load,
                  child: Text(isArabic ? 'تحديث' : 'Refresh'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (state is! AsyncSuccess<List<SellableItemViewModel>>) {
      return const SizedBox.shrink();
    }

    final filtered = _filtered(state.data);
    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(isArabic ? 'لا توجد نتائج' : 'No Results'),
            TextButton(
              onPressed: _reset,
              child: Text(isArabic ? 'إعادة الضبط' : 'Reset'),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: filtered.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final item = filtered[index];
        return ListTile(
          selected: _selected?.id == item.id,
          leading: Icon(
            item.itemType.toUpperCase() == 'GOODS'
                ? Icons.inventory_2_outlined
                : Icons.miscellaneous_services_outlined,
          ),
          title: Text(item.name),
          subtitle: Directionality(
            textDirection: TextDirection.ltr,
            child: Text('${item.sku} · ${item.itemRef}'),
          ),
          trailing: SalesStatusBadge(
            label: item.isSellable
                ? (isArabic ? 'قابل للبيع' : 'Sellable')
                : (isArabic ? 'غير قابل للبيع' : 'Not sellable'),
            tone: item.isSellable
                ? SalesStatusTone.success
                : SalesStatusTone.neutral,
          ),
          onTap: () {
            context.go('/products/${item.id}');
            _selectFromServer(item.id);
          },
        );
      },
    );
  }
}
