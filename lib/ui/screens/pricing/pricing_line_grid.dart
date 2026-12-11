import 'package:flutter/material.dart';

import '../../../core/themes/design_tokens.dart';
import '../../../core/widgets/sales_widgets.dart';
import 'pricing_simulator_screen.dart';

class PricingLineGrid extends StatefulWidget {
  const PricingLineGrid({
    super.key,
    required this.lines,
    required this.onAdd,
    required this.onRemove,
    required this.onUpdate,
  });

  final List<PricingLine> lines;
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

  @override
  void didUpdateWidget(covariant PricingLineGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    for (final line in widget.lines) {
      _quantity.putIfAbsent(
        line.id,
        () => TextEditingController(text: line.quantity.toStringAsFixed(2)),
      );
      _price.putIfAbsent(
        line.id,
        () => TextEditingController(text: line.unitPrice.toStringAsFixed(2)),
      );
      _discount.putIfAbsent(
        line.id,
        () => TextEditingController(text: line.discount.toStringAsFixed(2)),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    for (final line in widget.lines) {
      _quantity[line.id] = TextEditingController(
        text: line.quantity.toStringAsFixed(2),
      );
      _price[line.id] = TextEditingController(
        text: line.unitPrice.toStringAsFixed(2),
      );
      _discount[line.id] = TextEditingController(
        text: line.discount.toStringAsFixed(2),
      );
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

  double _parse(TextEditingController controller) =>
      double.tryParse(controller.text) ?? 0;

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
                TextButton.icon(
                  onPressed: widget.onAdd,
                  icon: const Icon(Icons.add),
                  label: Text(isArabic ? 'إضافة سطر' : 'Add line'),
                ),
              ],
            ),
            if (widget.lines.isEmpty)
              Padding(
                padding: EdgeInsets.all(tokens.spacing.medium),
                child: Text(
                  isArabic ? 'لا توجد سطور تسعير' : 'No pricing lines',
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
                        final quantityField = SalesMonetaryField(
                          controller: _quantity.putIfAbsent(
                            line.id,
                            () => TextEditingController(
                              text: line.quantity.toStringAsFixed(2),
                            ),
                          ),
                          label: isArabic ? 'الكمية' : 'Quantity',
                          decimalPlaces: 2,
                          onChanged: (_) => widget.onUpdate(
                            PricingLine(
                              id: line.id,
                              sku: line.sku,
                              name: line.name,
                              quantity: _parse(_quantity[line.id]!),
                              unitPrice: _parse(_price[line.id]!),
                              discount: _parse(_discount[line.id]!),
                            ),
                          ),
                        );
                        final priceField = SalesMonetaryField(
                          controller: _price.putIfAbsent(
                            line.id,
                            () => TextEditingController(
                              text: line.unitPrice.toStringAsFixed(2),
                            ),
                          ),
                          label: isArabic ? 'سعر الوحدة' : 'Unit price',
                          currency: 'YER',
                          decimalPlaces: 2,
                          onChanged: (_) => widget.onUpdate(
                            PricingLine(
                              id: line.id,
                              sku: line.sku,
                              name: line.name,
                              quantity: _parse(_quantity[line.id]!),
                              unitPrice: _parse(_price[line.id]!),
                              discount: _parse(_discount[line.id]!),
                            ),
                          ),
                        );
                        final discountField = SalesMonetaryField(
                          controller: _discount.putIfAbsent(
                            line.id,
                            () => TextEditingController(
                              text: line.discount.toStringAsFixed(2),
                            ),
                          ),
                          label: isArabic ? 'الخصم' : 'Discount',
                          currency: 'YER',
                          decimalPlaces: 2,
                          onChanged: (_) => widget.onUpdate(
                            PricingLine(
                              id: line.id,
                              sku: line.sku,
                              name: line.name,
                              quantity: _parse(_quantity[line.id]!),
                              unitPrice: _parse(_price[line.id]!),
                              discount: _parse(_discount[line.id]!),
                            ),
                          ),
                        );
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
                                  child: quantityField,
                                ),
                                SizedBox(width: fieldWidth, child: priceField),
                                SizedBox(
                                  width: fieldWidth,
                                  child: discountField,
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
