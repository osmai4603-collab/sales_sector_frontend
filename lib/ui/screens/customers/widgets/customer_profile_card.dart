import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/themes/design_tokens.dart';
import '../../../../core/widgets/sales_widgets.dart';
import '../customers_screen.dart';

class CustomerProfileCard extends StatelessWidget {
  const CustomerProfileCard({
    super.key,
    required this.customer,
    required this.isArabic,
    required this.onStatusSelected,
    this.canChangeStatus = true,
  });

  final Customer customer;
  final bool isArabic;
  final ValueChanged<CustomerStatus> onStatusSelected;
  final bool canChangeStatus;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final eligible = customer.isBillingEligible;
    final billingTone = eligible
        ? SalesStatusTone.success
        : SalesStatusTone.warning;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: tokens.spacing.medium,
              runSpacing: tokens.spacing.small,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer.localizedName(isArabic),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    SizedBox(height: tokens.spacing.extraSmall),
                    Text(
                      customer.code,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                if (canChangeStatus)
                  PopupMenuButton<CustomerStatus>(
                    tooltip: isArabic ? 'تغيير الحالة' : 'Change status',
                    onSelected: onStatusSelected,
                    itemBuilder: (context) => [
                      for (final status in CustomerStatus.values)
                        PopupMenuItem(
                          value: status,
                          child: Text(_statusLabel(status)),
                        ),
                    ],
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: tokens.spacing.smallMedium,
                        vertical: tokens.spacing.small,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: tokens.colors.borderControl),
                        borderRadius: tokens.radii.controlRadius,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.manage_accounts_outlined, size: 18),
                          SizedBox(width: tokens.spacing.small),
                          Text(isArabic ? 'تغيير الحالة' : 'Change status'),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: tokens.spacing.medium),
            _StatusBadge(status: customer.status, isArabic: isArabic),
            SizedBox(height: tokens.spacing.medium),
            Wrap(
              spacing: tokens.spacing.largeMedium,
              runSpacing: tokens.spacing.medium,
              children: [
                _Metric(
                  label: isArabic ? 'العملة الافتراضية' : 'Default currency',
                  value: customer.currency,
                ),
                _Metric(
                  label: isArabic ? 'أيام السداد' : 'Payment days',
                  value: customer.paymentDays.toString(),
                ),
                _Metric(
                  label: isArabic ? 'تاريخ الإنشاء' : 'Created date',
                  value: customer.createdDate,
                ),
              ],
            ),
            SizedBox(height: tokens.spacing.medium),
            Directionality(
              textDirection: TextDirection.ltr,
              child: SelectableText(customer.uuid, style: tokens.numericStyle),
            ),
            SizedBox(height: tokens.spacing.medium),
            SalesNoticeBanner(
              title: isArabic ? 'أهلية الفوترة' : 'Billing eligibility',
              message: eligible
                  ? (isArabic
                        ? 'مؤهل للفوترة: يوجد عنوان افتراضي للفوترة (IsBillingDefault) ضمن Addresses[].'
                        : 'Eligible for billing: an address in Addresses[] is marked IsBillingDefault.')
                  : (isArabic
                        ? 'غير مؤهل للفوترة: لا يوجد عنوان افتراضي للفوترة (IsBillingDefault) ضمن Addresses[].'
                        : 'Not eligible for billing: no address in Addresses[] is marked IsBillingDefault.'),
              tone: billingTone,
            ),
            SizedBox(height: tokens.spacing.medium),
            Text(
              isArabic ? 'العناوين المسجلة' : 'Registered addresses',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: tokens.spacing.small),
            if (customer.addresses.isEmpty)
              Text(
                isArabic ? 'لا توجد عناوين مسجلة.' : 'No registered addresses.',
              )
            else
              for (final address in customer.addresses)
                Padding(
                  padding: EdgeInsets.only(bottom: tokens.spacing.small),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(tokens.spacing.smallMedium),
                    decoration: BoxDecoration(
                      color: tokens.colors.bgSubtle,
                      borderRadius: tokens.radii.controlRadius,
                      border: Border.all(color: tokens.colors.borderDefault),
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: tokens.spacing.small,
                      runSpacing: tokens.spacing.extraSmall,
                      children: [
                        Text(address.localized(isArabic)),
                        if (address.isBillingDefault)
                          Chip(
                            avatar: const Icon(
                              Icons.verified_outlined,
                              size: 16,
                            ),
                            label: Text(
                              isArabic
                                  ? 'عنوان الفوترة الافتراضي'
                                  : 'Billing default',
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                  ),
                ),
            SizedBox(height: tokens.spacing.medium),
            Wrap(
              spacing: tokens.spacing.small,
              runSpacing: tokens.spacing.small,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => context.go(
                    Uri(
                      path: '/quotations',
                      queryParameters: {'customer_id': customer.uuid},
                    ).toString(),
                  ),
                  icon: const Icon(Icons.request_quote_outlined),
                  label: Text(isArabic ? 'إنشاء عرض سعر' : 'Create quotation'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => context.go(
                    Uri(
                      path: '/orders',
                      queryParameters: {'customer_id': customer.uuid},
                    ).toString(),
                  ),
                  icon: const Icon(Icons.shopping_cart_outlined),
                  label: Text(
                    isArabic ? 'إنشاء أمر بيع' : 'Create sales order',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(CustomerStatus status) => switch (status) {
    CustomerStatus.active => isArabic ? 'نشط' : 'Active',
    CustomerStatus.suspended => isArabic ? 'موقوف' : 'Suspended',
    CustomerStatus.blocked => isArabic ? 'محظور' : 'Blocked',
  };
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 120, maxWidth: 220),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status, required this.isArabic});

  final CustomerStatus status;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final tone = switch (status) {
      CustomerStatus.active => SalesStatusTone.success,
      CustomerStatus.suspended => SalesStatusTone.warning,
      CustomerStatus.blocked => SalesStatusTone.danger,
    };
    final icon = switch (status) {
      CustomerStatus.active => Icons.check_circle_outline,
      CustomerStatus.suspended => Icons.pause_circle_outline,
      CustomerStatus.blocked => Icons.block,
    };
    final label = switch (status) {
      CustomerStatus.active => isArabic ? 'نشط' : 'Active',
      CustomerStatus.suspended => isArabic ? 'موقوف' : 'Suspended',
      CustomerStatus.blocked => isArabic ? 'محظور' : 'Blocked',
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: tokens.statusForeground(tone)),
        SizedBox(width: tokens.spacing.extraSmall),
        Text(label, style: Theme.of(context).textTheme.labelLarge),
      ],
    );
  }
}
