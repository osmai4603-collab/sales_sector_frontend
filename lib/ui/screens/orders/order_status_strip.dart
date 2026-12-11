import 'package:flutter/material.dart';

import '../../../core/themes/design_tokens.dart';
import '../../../core/widgets/sales_status_badge.dart';
import 'order_models.dart';

class OrderStatusStrip extends StatelessWidget {
  const OrderStatusStrip({super.key, required this.order});

  final SalesOrderData order;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final dimensions = [
      _OrderStatusDimension(
        label: isArabic ? 'حالة الأمر' : 'Order status',
        value: order.orderStatus,
        tone: _statusTone(order.orderStatus),
      ),
      _OrderStatusDimension(
        label: isArabic ? 'حالة التنفيذ' : 'Fulfillment status',
        value: order.fulfillmentStatus,
        tone: _statusTone(order.fulfillmentStatus),
      ),
      _OrderStatusDimension(
        label: isArabic ? 'حالة الفوترة' : 'Invoicing status',
        value: order.invoicingStatus,
        tone: _statusTone(order.invoicingStatus),
      ),
      _OrderStatusDimension(
        label: isArabic ? 'حالة الدفع' : 'Payment status',
        value: order.paymentStatus,
        tone: _statusTone(order.paymentStatus),
      ),
    ];

    return Container(
      padding: EdgeInsets.all(tokens.spacing.medium),
      decoration: BoxDecoration(
        color: tokens.colors.bgSurface,
        border: Border.all(color: tokens.colors.borderDefault),
        borderRadius: tokens.radii.controlRadius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: tokens.spacing.medium,
            runSpacing: tokens.spacing.small,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: tokens.spacing.small,
                children: [
                  Text(
                    isArabic ? 'أمر البيع' : 'Sales order',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: SelectableText(
                      order.orderNumber,
                      style: tokens.numericStyle.copyWith(
                        color: tokens.colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: tokens.spacing.medium,
                runSpacing: tokens.spacing.small,
                children: [
                  _MetadataValue(
                    label: isArabic ? 'العميل' : 'Customer',
                    value: order.customerName(isArabic),
                  ),
                  _MetadataValue(
                    label: isArabic ? 'سياسة الفوترة' : 'Invoicing policy',
                    value: order.invoicingPolicy,
                    ltr: true,
                  ),
                  _MetadataValue(
                    label: isArabic ? 'الإصدار' : 'Version',
                    value: 'v${order.version}',
                    ltr: true,
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: tokens.spacing.medium),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final count = width >= 1000 ? 4 : (width >= 520 ? 2 : 1);
              final gap = tokens.spacing.small;
              final itemWidth = count == 1
                  ? width
                  : (width - (gap * (count - 1))) / count;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final dimension in dimensions)
                    SizedBox(
                      width: itemWidth,
                      child: _StatusCell(dimension: dimension),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  SalesStatusTone _statusTone(String status) {
    final value = status.toLowerCase();
    if (value.contains('cancel') || value.contains('reject')) {
      return SalesStatusTone.danger;
    }
    if (value.contains('confirm') ||
        value.contains('complete') ||
        value == 'paid' ||
        value.contains('invoiced')) {
      return SalesStatusTone.success;
    }
    if (value.contains('pending') || value.contains('partial')) {
      return SalesStatusTone.warning;
    }
    return SalesStatusTone.neutral;
  }
}

class _OrderStatusDimension {
  const _OrderStatusDimension({
    required this.label,
    required this.value,
    required this.tone,
  });

  final String label;
  final String value;
  final SalesStatusTone tone;
}

class _StatusCell extends StatelessWidget {
  const _StatusCell({required this.dimension});

  final _OrderStatusDimension dimension;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    return Container(
      padding: EdgeInsets.all(tokens.spacing.small),
      decoration: BoxDecoration(
        color: tokens.colors.bgSubtle,
        borderRadius: tokens.radii.controlRadius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dimension.label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: tokens.colors.textSecondary,
            ),
          ),
          SizedBox(height: tokens.spacing.extraSmall),
          SalesStatusBadge(
            label: dimension.value,
            tone: dimension.tone,
            dense: true,
          ),
        ],
      ),
    );
  }
}

class _MetadataValue extends StatelessWidget {
  const _MetadataValue({
    required this.label,
    required this.value,
    this.ltr = false,
  });

  final String label;
  final String value;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final valueText = Text(
      value,
      style: Theme.of(context).textTheme.bodyMedium,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: tokens.colors.textSecondary,
          ),
        ),
        ltr
            ? Directionality(textDirection: TextDirection.ltr, child: valueText)
            : valueText,
      ],
    );
  }
}
