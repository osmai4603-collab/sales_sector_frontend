import 'package:flutter/material.dart';

import '../../../core/themes/design_tokens.dart';
import '../../../core/utils/currency_places.dart';
import '../../../core/utils/decimal_money.dart';
import '../../../core/widgets/sales_widgets.dart';
import 'pricing_simulator_screen.dart';

class PricingLineGrid extends StatefulWidget {
  const PricingLineGrid({
    super.key,
    required this.lines,
    required this.currency,
    required this.onAdd,
    required this.onRemove,
    required this.onUpdate,
  });

  final List<PricingLine> lines;
  final String currency;
  final VoidCallback onAdd;
  final ValueChanged<String> onRemove;
  final ValueChanged<PricingLine> onUpdate;

  @override
  State<PricingLineGrid> createState() => _PricingLineGridState();
}

class _PricingLineGridState extends State<PricingLineGrid> {
  final Map<String, TextEditingController> _quantity = {};
  final Map<String, TextEditingController> _price = {};
  final Map<String, TextEditingController> _discount = {};

  int get _places => CurrencyPlaces.placesFor(widget.currency);

  void _syncController(
    Map<String, TextEditingController> controllers,
    String id,
    String text,
  ) {
    final controller = controllers[id];
    if (controller == null) {
      controllers[id] = TextEditingController(text: text);
    } else if (controller.text != text) {
      controller.text = text;
    }
  }

  @override
  void didUpdateWidget(covariant PricingLineGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    for (final line in widget.lines) {
      _syncController(_quantity, line.id, line.quantity.toPlainString());
      _syncController(_price, line.id, line.unitPrice.toPlainString());
      _syncController(_discount, line.id, line.lineDiscountPct.toPlainString());
    }
  }

  @override
  void initState() {
    super.initState();
    for (final line in widget.lines) {
      _syncController(_quantity, line.id, line.quantity.toPlainString());
      _syncController(_price, line.id, line.unitPrice.toPlainString());
      _syncController(_discount, line.id, line.lineDiscountPct.toPlainString());
    }
  }

  @override
  void dispose() {
    for (final controllers in [_quantity, _price, _discount]) {
      for (final controller in controllers.values) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  DecimalMoney _parse(TextEditingController controller) {
    try {
      return DecimalMoney.parse(controller.text, places: _places);
    } on FormatException {
      return DecimalMoney.zero(places: _places);
    }
  }

  void _update(PricingLine line) {
    widget.onUpdate(
      PricingLine(
        id: line.id,
        sku: line.sku,
        name: line.name,
        productId: line.productId,
        quantity: _parse(_quantity[line.id]!),
        unitPrice: _parse(_price[line.id]!),
        lineDiscountPct: _parse(_discount[line.id]!),
        taxRate: line.taxRate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.small),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    isArabic ? 'سطور التسعير' : 'Pricing lines',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            if (widget.lines.isEmpty)
              Padding(
                padding: EdgeInsets.all(tokens.spacing.medium),
                child: Text(
                  isArabic
                      ? 'اختر صنفاً لإضافة سطر'
                      : 'Select a product to add a line',
                ),
              )
            else
              for (final line in widget.lines)
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(tokens.spacing.small),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final fieldWidth = constraints.maxWidth < 700
                            ? constraints.maxWidth
                            : (constraints.maxWidth -
                                      tokens.spacing.small * 2) /
                                  3;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        line.sku,
                                        style: tokens.numericStyle,
                                      ),
                                      Text(line.name),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: isArabic ? 'حذف' : 'Delete',
                                  onPressed: () => widget.onRemove(line.id),
                                  icon: const Icon(Icons.delete_outline),
                                ),
                              ],
                            ),
                            SizedBox(height: tokens.spacing.small),
                            Wrap(
                              spacing: tokens.spacing.small,
                              runSpacing: tokens.spacing.small,
                              children: [
                                SizedBox(
                                  width: fieldWidth,
                                  child: SalesMonetaryField(
                                    controller: _quantity.putIfAbsent(
                                      line.id,
                                      () => TextEditingController(
                                        text: line.quantity.toPlainString(),
                                      ),
                                    ),
                                    label: isArabic ? 'الكمية' : 'Quantity',
                                    decimalPlaces: _places,
                                    onChanged: (_) => _update(line),
                                  ),
                                ),
                                SizedBox(
                                  width: fieldWidth,
                                  child: SalesMonetaryField(
                                    controller: _price.putIfAbsent(
                                      line.id,
                                      () => TextEditingController(
                                        text: line.unitPrice.toPlainString(),
                                      ),
                                    ),
                                    label: isArabic
                                        ? 'سعر الوحدة'
                                        : 'Unit price',
                                    currency: widget.currency,
                                    currencyCode: widget.currency,
                                    onChanged: (_) => _update(line),
                                  ),
                                ),
                                SizedBox(
                                  width: fieldWidth,
                                  child: SalesMonetaryField(
                                    controller: _discount.putIfAbsent(
                                      line.id,
                                      () => TextEditingController(
                                        text: line.lineDiscountPct
                                            .toPlainString(),
                                      ),
                                    ),
                                    label: isArabic ? 'الخصم %' : 'Discount %',
                                    decimalPlaces: _places,
                                    onChanged: (_) => _update(line),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
