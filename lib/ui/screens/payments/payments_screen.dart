import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/themes/design_tokens.dart';
import '../../../core/widgets/sales_action_button.dart';
import '../../../core/widgets/sales_notice_banner.dart';
import '../../../core/widgets/sales_numeric_text.dart';
import '../../../core/widgets/sales_status_badge.dart';
import '../../widgets/dirty_form_guard.dart';
import 'payment_form_card.dart';
import 'refund_panel.dart';

class PaymentRecord {
  const PaymentRecord({
    required this.reference,
    required this.customerName,
    required this.type,
    required this.amount,
    required this.refundableBalance,
    required this.currency,
    required this.receivedAt,
    required this.idempotencyKey,
    this.refunds = const [],
  });

  final String reference;
  final String customerName;
  final PaymentType type;
  final double amount;
  final double refundableBalance;
  final String currency;
  final DateTime receivedAt;
  final String idempotencyKey;
  final List<PaymentRefund> refunds;

  PaymentRecord copyWith({
    double? refundableBalance,
    List<PaymentRefund>? refunds,
  }) => PaymentRecord(
    reference: reference,
    customerName: customerName,
    type: type,
    amount: amount,
    refundableBalance: refundableBalance ?? this.refundableBalance,
    currency: currency,
    receivedAt: receivedAt,
    idempotencyKey: idempotencyKey,
    refunds: refunds ?? this.refunds,
  );
}

class PaymentRefund {
  const PaymentRefund({required this.amount, required this.reason});

  final double amount;
  final String reason;
}

enum _PaymentsTab { record, allocate, refund }

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({
    super.key,
    this.initialPayments,
    this.canModifySales = true,
    this.dirtyFormGuard,
  });

  final List<PaymentRecord>? initialPayments;
  final bool canModifySales;
  final DirtyFormGuard? dirtyFormGuard;

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  late List<PaymentRecord> _payments;
  late String? _selectedPaymentReference;
  late final DirtyFormGuard _dirtyFormGuard;
  late final bool _ownsDirtyFormGuard;
  _PaymentsTab _activeTab = _PaymentsTab.record;
  int _paymentSequence = 0;

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';

  PaymentRecord? get _selectedPayment {
    for (final payment in _payments) {
      if (payment.reference == _selectedPaymentReference) return payment;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _ownsDirtyFormGuard = widget.dirtyFormGuard == null;
    _dirtyFormGuard = widget.dirtyFormGuard ?? DirtyFormGuard();
    _payments = widget.initialPayments ?? _samplePayments;
    _selectedPaymentReference = _payments.isEmpty
        ? null
        : _payments.first.reference;
  }

  @override
  void dispose() {
    _dirtyFormGuard.markDirty(false);
    if (_ownsDirtyFormGuard) _dirtyFormGuard.dispose();
    super.dispose();
  }

  void _setDirty(bool dirty) {
    _dirtyFormGuard.markDirty(dirty);
    if (mounted) setState(() {});
  }

  static final _samplePayments = [
    PaymentRecord(
      reference: 'PAY-2026-00318',
      customerName: 'Al-Ufuq Industrial Supplies Est.',
      type: PaymentType.payment,
      amount: 250,
      refundableBalance: 125,
      currency: 'YER',
      receivedAt: DateTime(2026, 12, 10),
      idempotencyKey: 'sample-key-00318',
    ),
    PaymentRecord(
      reference: 'PAY-2026-00317',
      customerName: 'Al-Nukhba Trading & Contracting Co.',
      type: PaymentType.advance,
      amount: 150,
      refundableBalance: 150,
      currency: 'YER',
      receivedAt: DateTime(2026, 12, 9),
      idempotencyKey: 'sample-key-00317',
    ),
  ];

  Future<void> _recordPayment(
    PaymentType type,
    String customer,
    double amount,
    String idempotencyKey,
  ) async {
    if (!widget.canModifySales) return;
    final reference =
        'PAY-${DateTime.now().year}-${(++_paymentSequence).toString().padLeft(5, '0')}';
    setState(() {
      _payments = [
        PaymentRecord(
          reference: reference,
          customerName: customer,
          type: type,
          amount: amount,
          refundableBalance: amount,
          currency: 'YER',
          receivedAt: DateTime.now(),
          idempotencyKey: idempotencyKey,
        ),
        ..._payments,
      ];
      _selectedPaymentReference = reference;
    });
  }

  void _issueRefund(double amount, String reason) {
    final selected = _selectedPayment;
    if (!widget.canModifySales ||
        selected == null ||
        amount <= 0 ||
        amount > selected.refundableBalance) {
      return;
    }
    setState(() {
      _payments = [
        for (final payment in _payments)
          if (payment.reference == selected.reference)
            payment.copyWith(
              refundableBalance: payment.refundableBalance - amount,
              refunds: [
                ...payment.refunds,
                PaymentRefund(amount: amount, reason: reason),
              ],
            )
          else
            payment,
      ];
    });
  }

  String _tabLabel(_PaymentsTab tab) {
    if (_isArabic) {
      return switch (tab) {
        _PaymentsTab.record => 'تسجيل دفعة',
        _PaymentsTab.allocate => 'التخصيص (محظور)',
        _PaymentsTab.refund => 'استرداد',
      };
    }
    return switch (tab) {
      _PaymentsTab.record => 'Record payment',
      _PaymentsTab.allocate => 'Allocation (blocked)',
      _PaymentsTab.refund => 'Refund',
    };
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final selected = _selectedPayment;
    final isArabic = _isArabic;

    return PopScope(
      canPop: !_dirtyFormGuard.isDirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || !_dirtyFormGuard.isDirty) return;
        if (await _dirtyFormGuard.confirmExit(context)) {
          _dirtyFormGuard.markDirty(false);
          if (context.mounted) Navigator.of(context).pop(result);
        }
      },
      child: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: SalesLayout.maxContentWidth,
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(tokens.spacing.medium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isArabic
                            ? 'المدفوعات والاسترداد'
                            : 'Payments & refunds',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    TextButton.icon(
                      key: const ValueKey('payments-back-to-invoices'),
                      onPressed: () => context.go('/invoices'),
                      icon: const Icon(Icons.arrow_back),
                      label: Text(isArabic ? 'الفواتير' : 'Invoices'),
                    ),
                  ],
                ),
                SizedBox(height: tokens.spacing.small),
                SalesNoticeBanner(
                  key: const ValueKey('cashier-gap015-notice'),
                  title: isArabic
                      ? 'قيد صلاحية أمين الصندوق — GAP-015'
                      : 'Cashier permission limitation — GAP-015',
                  message: widget.canModifySales
                      ? (isArabic
                            ? 'يمكن للمستخدمين المخولين بصلاحية sales.modify تسجيل الدفعات والاسترداد. يظل وصول أمين الصندوق مقيدًا حتى حسم GAP-015.'
                            : 'Users with sales.modify can record payments and refunds. Cashier-role access remains restricted until GAP-015 is resolved.')
                      : (isArabic
                            ? 'لا تملك صلاحية sales.modify، لذلك تم تعطيل تسجيل الدفعات والاسترداد. يظل وصول أمين الصندوق مقيدًا حتى حسم GAP-015.'
                            : 'You do not have sales.modify, so payment and refund actions are disabled. Cashier-role access remains restricted until GAP-015 is resolved.'),
                  tone: SalesStatusTone.warning,
                ),
                SizedBox(height: tokens.spacing.medium),
                _PaymentHistory(
                  payments: _payments,
                  selectedReference: _selectedPaymentReference,
                  isArabic: isArabic,
                  onSelected: (payment) => setState(() {
                    _selectedPaymentReference = payment.reference;
                  }),
                ),
                SizedBox(height: tokens.spacing.medium),
                Wrap(
                  spacing: tokens.spacing.small,
                  runSpacing: tokens.spacing.small,
                  children: [
                    for (final tab in _PaymentsTab.values)
                      _TabButton(
                        key: ValueKey('payments-tab-${tab.name}'),
                        label: _tabLabel(tab),
                        selected: _activeTab == tab,
                        onPressed: () => setState(() => _activeTab = tab),
                      ),
                  ],
                ),
                SizedBox(height: tokens.spacing.medium),
                switch (_activeTab) {
                  _PaymentsTab.record => PaymentFormCard(
                    onSubmit: _recordPayment,
                    onDirtyChanged: _setDirty,
                    enabled: widget.canModifySales,
                    isArabic: isArabic,
                  ),
                  _PaymentsTab.allocate => _AllocationBlockedPanel(
                    isArabic: isArabic,
                  ),
                  _PaymentsTab.refund =>
                    selected == null
                        ? _EmptyRefundPanel(isArabic: isArabic)
                        : RefundPanel(
                            paymentReference: selected.reference,
                            customerName: selected.customerName,
                            refundableBalance: selected.refundableBalance,
                            currency: selected.currency,
                            onSubmit: _issueRefund,
                            onDirtyChanged: _setDirty,
                            enabled: widget.canModifySales,
                            isArabic: isArabic,
                          ),
                },
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}

class _PaymentHistory extends StatelessWidget {
  const _PaymentHistory({
    required this.payments,
    required this.selectedReference,
    required this.isArabic,
    required this.onSelected,
  });

  final List<PaymentRecord> payments;
  final String? selectedReference;
  final bool isArabic;
  final ValueChanged<PaymentRecord> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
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
          Text(
            isArabic ? 'سجل المدفوعات' : 'Payment history',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: tokens.spacing.small),
          if (payments.isEmpty)
            Text(
              isArabic ? 'لا توجد مدفوعات بعد.' : 'No payments recorded yet.',
              style: Theme.of(context).textTheme.bodyMedium,
            )
          else
            for (final payment in payments)
              _PaymentHistoryItem(
                payment: payment,
                selected: payment.reference == selectedReference,
                isArabic: isArabic,
                onSelected: () => onSelected(payment),
              ),
        ],
      ),
    );
  }
}

class _PaymentHistoryItem extends StatelessWidget {
  const _PaymentHistoryItem({
    required this.payment,
    required this.selected,
    required this.isArabic,
    required this.onSelected,
  });

  final PaymentRecord payment;
  final bool selected;
  final bool isArabic;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final theme = Theme.of(context);
    final reference = Directionality(
      textDirection: TextDirection.ltr,
      child: Text(
        payment.reference,
        style: tokens.numericStyle.copyWith(fontWeight: FontWeight.w600),
      ),
    );
    final customer = Text(
      payment.customerName,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodySmall,
    );
    final badge = SalesStatusBadge(
      label: payment.type == PaymentType.advance
          ? (isArabic ? 'مقدمة' : 'ADVANCE')
          : (isArabic ? 'دفعة' : 'PAYMENT'),
      dense: true,
      tone: SalesStatusTone.info,
    );
    final amounts = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SalesNumericText(
          payment.amount.toStringAsFixed(2),
          currency: payment.currency,
        ),
        SalesNumericText(
          '${isArabic ? 'قابل للاسترداد' : 'Refundable'}: ${payment.refundableBalance.toStringAsFixed(2)}',
          currency: payment.currency,
          style: theme.textTheme.bodySmall,
        ),
        if (payment.refunds.isNotEmpty)
          Text(
            isArabic
                ? 'استردادات: ${payment.refunds.length}'
                : 'Refunds: ${payment.refunds.length}',
            style: theme.textTheme.bodySmall,
          ),
        if (payment.refunds.isNotEmpty)
          SizedBox(
            width: 220,
            child: Text(
              '${isArabic ? 'آخر سبب' : 'Last reason'}: ${payment.refunds.last.reason}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ),
      ],
    );

    return Padding(
      padding: EdgeInsets.only(bottom: tokens.spacing.extraSmall),
      child: Material(
        color: selected ? tokens.colors.infoBg : tokens.colors.bgSurface,
        borderRadius: tokens.radii.controlRadius,
        child: InkWell(
          key: ValueKey('payment-row-${payment.reference}'),
          borderRadius: tokens.radii.controlRadius,
          onTap: onSelected,
          child: Padding(
            padding: EdgeInsets.all(tokens.spacing.small),
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 640) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(child: reference),
                          SizedBox(width: tokens.spacing.small),
                          badge,
                        ],
                      ),
                      SizedBox(height: tokens.spacing.extraSmall),
                      Row(
                        children: [
                          Expanded(child: customer),
                          SizedBox(width: tokens.spacing.small),
                          amounts,
                        ],
                      ),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          reference,
                          SizedBox(height: tokens.spacing.extraSmall),
                          customer,
                        ],
                      ),
                    ),
                    SizedBox(width: tokens.spacing.small),
                    badge,
                    SizedBox(width: tokens.spacing.small),
                    amounts,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return selected
        ? FilledButton.tonal(onPressed: onPressed, child: Text(label))
        : OutlinedButton(onPressed: onPressed, child: Text(label));
  }
}

class _AllocationBlockedPanel extends StatelessWidget {
  const _AllocationBlockedPanel({required this.isArabic});

  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final message = isArabic
        ? 'تخصيص الدفعات معطّل حتى اكتمال عقد API الخاص بـ GAP-009. لم يتم إرسال أي طلب.'
        : 'Payment allocation is disabled until the GAP-009 API contract is complete. No request has been sent.';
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
          Text(
            isArabic ? 'تخصيص على الفواتير' : 'Allocate to invoices',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: tokens.spacing.small),
          SalesNoticeBanner(
            key: const ValueKey('allocation-gap009-notice'),
            title: isArabic ? 'محظور — GAP-009' : 'Blocked — GAP-009',
            message: message,
            tone: SalesStatusTone.warning,
          ),
          SizedBox(height: tokens.spacing.medium),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SalesActionButton(
              key: const ValueKey('payment-allocation-action'),
              label: isArabic ? 'تخصيص الدفعة' : 'Allocate payment',
              onPressed: null,
              disabledReason: message,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyRefundPanel extends StatelessWidget {
  const _EmptyRefundPanel({required this.isArabic});

  final bool isArabic;

  @override
  Widget build(BuildContext context) => SalesNoticeBanner(
    message: isArabic
        ? 'سجّل دفعة أو مقدمة قبل إصدار استرداد.'
        : 'Record a payment or advance before issuing a refund.',
    tone: SalesStatusTone.info,
  );
}
