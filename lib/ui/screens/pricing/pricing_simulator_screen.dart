import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../application/core/application_core.dart';
import '../../../application/features/features.dart';
import '../../../application/models/models.dart';
import '../../../core/di/injection.dart';
import '../../../core/themes/design_tokens.dart';
import '../../../core/utils/currency_places.dart';
import '../../../core/utils/decimal_money.dart';
import '../../../core/widgets/sales_widgets.dart';
import 'pricing_line_grid.dart';
import 'pricing_summary_card.dart';

class PricingLine {
  const PricingLine({
    required this.id,
    required this.sku,
    required this.name,
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.lineDiscountPct,
    required this.taxRate,
  });

  final String id;
  final String sku;
  final String name;
  final String productId;
  final DecimalMoney quantity;
  final DecimalMoney unitPrice;
  final DecimalMoney lineDiscountPct;
  final DecimalMoney taxRate;
}

class PricingSimulatorScreen extends StatefulWidget {
  const PricingSimulatorScreen({
    super.key,
    this.pricingController,
    this.customersController,
    this.catalogController,
  });

  final PricingController? pricingController;
  final CustomersController? customersController;
  final CatalogController? catalogController;

  @override
  State<PricingSimulatorScreen> createState() => _PricingSimulatorScreenState();
}

class _PricingSimulatorScreenState extends State<PricingSimulatorScreen> {
  List<PricingLine> _lines = const [];
  late final PricingController _pricingController;
  late final CustomersController _customersController;
  late final CatalogController _catalogController;
  late final bool _ownsPricingController;
  late final bool _ownsCustomersController;
  late final bool _ownsCatalogController;
  String _currency = 'YER';
  CustomerViewModel? _customer;
  SellableItemViewModel? _selectedProduct;
  final DecimalMoney _documentDiscountPct = DecimalMoney.zero();

  @override
  void initState() {
    super.initState();
    _ownsPricingController = widget.pricingController == null;
    _ownsCustomersController = widget.customersController == null;
    _ownsCatalogController = widget.catalogController == null;
    _pricingController = widget.pricingController ?? sl<PricingController>();
    _customersController =
        widget.customersController ?? sl<CustomersController>();
    _catalogController = widget.catalogController ?? sl<CatalogController>();
    _customersController.load();
    _catalogController.load();
  }

  @override
  void dispose() {
    if (_ownsPricingController) _pricingController.close();
    if (_ownsCustomersController) _customersController.close();
    if (_ownsCatalogController) _catalogController.close();
    super.dispose();
  }

  void _reset() {
    setState(() {
      _lines = const [];
      _customer = null;
      _selectedProduct = null;
      _currency = 'YER';
    });
    _pricingController.reset();
  }

  void _addLine() {
    final product = _selectedProduct;
    if (product == null) return;
    final places = CurrencyPlaces.placesFor(_currency);
    setState(() {
      _lines = [
        ..._lines,
        PricingLine(
          id: '${_lines.length + 1}',
          sku: product.sku,
          name: product.name,
          productId: product.id,
          quantity: DecimalMoney.parse('1', places: places),
          unitPrice: DecimalMoney.zero(places: places),
          lineDiscountPct: DecimalMoney.zero(places: places),
          taxRate: DecimalMoney.zero(places: places),
        ),
      ];
    });
  }

  void _removeLine(String id) {
    setState(() => _lines = _lines.where((line) => line.id != id).toList());
  }

  void _updateLine(PricingLine line) {
    setState(() {
      _lines = _lines
          .map((current) => current.id == line.id ? line : current)
          .toList();
    });
  }

  Future<void> _calculate() async {
    if (_lines.isEmpty) return;
    final places = CurrencyPlaces.placesFor(_currency);
    await _pricingController.quote(
      PricingRequestViewModel(
        currency: _currency,
        documentDiscountPct: _documentDiscountPct,
        maxRoleDiscountPct: DecimalMoney.zero(places: places),
        lines: _lines
            .map(
              (line) => PricingLineInputViewModel(
                productId: line.productId,
                quantity: line.quantity,
                unitPrice: line.unitPrice,
                lineDiscountPct: line.lineDiscountPct,
                taxRate: line.taxRate,
              ),
            )
            .toList(growable: false),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final places = CurrencyPlaces.placesFor(_currency);
    final emptyBreakdown = PricingBreakdownViewModel(
      currency: _currency,
      subtotal: DecimalMoney.zero(places: places),
      lineDiscountTotal: DecimalMoney.zero(places: places),
      documentDiscountTotal: DecimalMoney.zero(places: places),
      taxTotal: DecimalMoney.zero(places: places),
      total: DecimalMoney.zero(places: places),
      lines: const [],
      requiresDiscountApproval: false,
    );

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: SalesLayout.maxContentWidth,
          ),
          child: Padding(
            padding: EdgeInsets.all(tokens.spacing.medium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: tokens.spacing.small,
                  children: [
                    Text(
                      isArabic ? 'حاسبة التسعير' : 'Pricing Simulator',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    TextButton.icon(
                      onPressed: _reset,
                      icon: const Icon(Icons.restore),
                      label: Text(isArabic ? 'إعادة الضبط' : 'Reset'),
                    ),
                  ],
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final customerField =
                        BlocBuilder<
                          CustomersController,
                          PagedState<CustomerViewModel>
                        >(
                          bloc: _customersController,
                          builder: (context, state) {
                            final customers =
                                state is PagedSuccess<CustomerViewModel>
                                ? state.items
                                : state
                                      is PagedLoadingNextPage<CustomerViewModel>
                                ? state.items
                                : state is PagedRefreshing<CustomerViewModel>
                                ? state.items
                                : const <CustomerViewModel>[];
                            return DropdownButtonFormField<CustomerViewModel>(
                              initialValue: _customer,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: isArabic ? 'العميل' : 'Customer',
                              ),
                              items: customers
                                  .map(
                                    (customer) => DropdownMenuItem(
                                      value: customer,
                                      child: Text(customer.name),
                                    ),
                                  )
                                  .toList(growable: false),
                              onChanged: (customer) {
                                if (customer == null) return;
                                setState(() {
                                  _customer = customer;
                                  _currency = customer.defaultCurrency;
                                });
                              },
                            );
                          },
                        );
                    final productField =
                        BlocBuilder<
                          CatalogController,
                          AsyncViewState<List<SellableItemViewModel>>
                        >(
                          bloc: _catalogController,
                          builder: (context, state) {
                            final products =
                                state
                                    is AsyncSuccess<List<SellableItemViewModel>>
                                ? state.data
                                      .where((product) => product.isSellable)
                                      .toList(growable: false)
                                : const <SellableItemViewModel>[];
                            return Row(
                              children: [
                                Expanded(
                                  child:
                                      DropdownButtonFormField<
                                        SellableItemViewModel
                                      >(
                                        initialValue: _selectedProduct,
                                        isExpanded: true,
                                        decoration: InputDecoration(
                                          labelText: isArabic
                                              ? 'الصنف'
                                              : 'Product',
                                        ),
                                        items: products
                                            .map(
                                              (product) => DropdownMenuItem(
                                                value: product,
                                                child: Text(product.name),
                                              ),
                                            )
                                            .toList(growable: false),
                                        onChanged: (product) => setState(
                                          () => _selectedProduct = product,
                                        ),
                                      ),
                                ),
                                SizedBox(width: tokens.spacing.extraSmall),
                                IconButton(
                                  onPressed: _selectedProduct == null
                                      ? null
                                      : _addLine,
                                  tooltip: isArabic ? 'إضافة سطر' : 'Add line',
                                  icon: const Icon(Icons.add),
                                ),
                              ],
                            );
                          },
                        );

                    if (constraints.maxWidth < SalesLayout.compactBreakpoint) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          customerField,
                          SizedBox(height: tokens.spacing.small),
                          productField,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: customerField),
                        SizedBox(width: tokens.spacing.small),
                        Expanded(child: productField),
                      ],
                    );
                  },
                ),
                SizedBox(height: tokens.spacing.small),
                Expanded(
                  child:
                      BlocBuilder<
                        PricingController,
                        AsyncViewState<PricingBreakdownViewModel>
                      >(
                        bloc: _pricingController,
                        builder: (context, pricingState) {
                          final breakdown =
                              pricingState
                                  is AsyncSuccess<PricingBreakdownViewModel>
                              ? pricingState.data
                              : emptyBreakdown;
                          final requiresApproval =
                              breakdown.requiresDiscountApproval;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (pricingState
                                  is AsyncLoading<PricingBreakdownViewModel>)
                                const LinearProgressIndicator(),
                              if (pricingState
                                  is AsyncFailure<PricingBreakdownViewModel>)
                                Padding(
                                  padding: EdgeInsets.only(
                                    bottom: tokens.spacing.small,
                                  ),
                                  child: SalesStatusBadge(
                                    label: pricingState.error.message,
                                    tone: SalesStatusTone.danger,
                                    icon: Icons.error_outline,
                                  ),
                                ),
                              if (requiresApproval)
                                Padding(
                                  padding: EdgeInsets.only(
                                    bottom: tokens.spacing.small,
                                  ),
                                  child: SalesStatusBadge(
                                    label: isArabic
                                        ? 'RequiresDiscountApproval — يتطلب اعتماد الخصم'
                                        : 'RequiresDiscountApproval',
                                    tone: SalesStatusTone.warning,
                                    icon: Icons.approval_outlined,
                                  ),
                                ),
                              Expanded(
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    if (constraints.maxWidth < 900) {
                                      return ListView(
                                        children: [
                                          PricingLineGrid(
                                            lines: _lines,
                                            currency: _currency,
                                            onAdd: _addLine,
                                            onRemove: _removeLine,
                                            onUpdate: _updateLine,
                                          ),
                                          SizedBox(
                                            height: tokens.spacing.small,
                                          ),
                                          PricingSummaryCard(
                                            breakdown: breakdown,
                                            currency: _currency,
                                          ),
                                        ],
                                      );
                                    }
                                    return Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: PricingLineGrid(
                                            lines: _lines,
                                            currency: _currency,
                                            onAdd: _addLine,
                                            onRemove: _removeLine,
                                            onUpdate: _updateLine,
                                          ),
                                        ),
                                        SizedBox(width: tokens.spacing.medium),
                                        SizedBox(
                                          width: 300,
                                          child: PricingSummaryCard(
                                            breakdown: breakdown,
                                            currency: _currency,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                ),
                SizedBox(height: tokens.spacing.small),
                Wrap(
                  alignment: WrapAlignment.end,
                  runAlignment: WrapAlignment.end,
                  spacing: tokens.spacing.small,
                  runSpacing: tokens.spacing.small,
                  children: [
                    FilledButton.icon(
                      onPressed: _lines.isEmpty ? null : _calculate,
                      icon: const Icon(Icons.calculate_outlined),
                      label: Text(isArabic ? 'اعتماد الحساب' : 'Calculate'),
                    ),
                    SizedBox(width: tokens.spacing.small),
                    OutlinedButton(
                      onPressed: () => context.go('/quotations'),
                      child: Text(
                        isArabic ? 'إنشاء عرض سعر' : 'Create quotation',
                      ),
                    ),
                    SizedBox(width: tokens.spacing.small),
                    FilledButton(
                      onPressed: () => context.go('/orders'),
                      child: Text(
                        isArabic ? 'متابعة إلى الأمر' : 'Continue to order',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
