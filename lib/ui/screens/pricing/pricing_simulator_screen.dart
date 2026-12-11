import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/themes/design_tokens.dart';
import '../../../core/widgets/sales_widgets.dart';
import 'pricing_line_grid.dart';
import 'pricing_summary_card.dart';

class PricingLine {
  const PricingLine({
    required this.id,
    required this.sku,
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.discount,
  });

  final String id;
  final String sku;
  final String name;
  final double quantity;
  final double unitPrice;
  final double discount;
}

class PricingSimulatorScreen extends StatefulWidget {
  const PricingSimulatorScreen({super.key});

  @override
  State<PricingSimulatorScreen> createState() => _PricingSimulatorScreenState();
}

class _PricingSimulatorScreenState extends State<PricingSimulatorScreen> {
  List<PricingLine> _lines = const [
    PricingLine(
      id: '1',
      sku: 'SKU-CEMENT-01',
      name: 'أسمنت بورتلاندي',
      quantity: 10,
      unitPrice: 12500,
      discount: 0,
    ),
  ];
  final double _discountThreshold = 0.15;

  void _reset() {
    setState(() {
      _lines = const [
        PricingLine(
          id: '1',
          sku: 'SKU-CEMENT-01',
          name: 'أسمنت بورتلاندي',
          quantity: 10,
          unitPrice: 12500,
          discount: 0,
        ),
      ];
    });
  }

  void _addLine() {
    setState(() {
      _lines = [
        ..._lines,
        PricingLine(
          id: '${_lines.length + 1}',
          sku: 'SKU-NEW-${_lines.length + 1}',
          name: 'منتج جديد',
          quantity: 1,
          unitPrice: 0,
          discount: 0,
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

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    var subtotal = 0.0;
    var discountTotal = 0.0;
    for (final line in _lines) {
      subtotal += line.quantity * line.unitPrice;
      discountTotal += line.discount;
    }
    final net = subtotal - discountTotal < 0 ? 0.0 : subtotal - discountTotal;
    final tax = net * 0.05;
    final total = net + tax;
    final discountRatio = subtotal == 0 ? 0.0 : discountTotal / subtotal;
    final requiresApproval = discountRatio > _discountThreshold;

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
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isArabic ? 'حاسبة التسعير' : 'Pricing Simulator',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _reset,
                      icon: const Icon(Icons.restore),
                      label: Text(isArabic ? 'إعادة الضبط' : 'Reset'),
                    ),
                  ],
                ),
                if (requiresApproval)
                  Padding(
                    padding: EdgeInsets.only(
                      top: tokens.spacing.small,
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
                              onAdd: _addLine,
                              onRemove: _removeLine,
                              onUpdate: _updateLine,
                            ),
                            SizedBox(height: tokens.spacing.small),
                            PricingSummaryCard(
                              subtotal: subtotal,
                              discount: discountTotal,
                              tax: tax,
                              total: total,
                            ),
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: PricingLineGrid(
                              lines: _lines,
                              onAdd: _addLine,
                              onRemove: _removeLine,
                              onUpdate: _updateLine,
                            ),
                          ),
                          SizedBox(width: tokens.spacing.medium),
                          SizedBox(
                            width: 300,
                            child: PricingSummaryCard(
                              subtotal: subtotal,
                              discount: discountTotal,
                              tax: tax,
                              total: total,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                SizedBox(height: tokens.spacing.small),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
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
