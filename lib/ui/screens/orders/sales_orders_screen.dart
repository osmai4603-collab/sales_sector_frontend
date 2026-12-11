import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/themes/design_tokens.dart';
import '../../../core/widgets/sales_confirm_dialog.dart';
import '../../../core/widgets/sales_notice_banner.dart';
import '../../../core/widgets/sales_status_badge.dart';
import 'order_approvals_panel.dart';
import 'order_lines_table.dart';
import 'order_models.dart';
import 'order_status_strip.dart';

typedef SalesOrderApprovalHandler =
    void Function(SalesOrderData order, SalesOrderApprovalData approval);
typedef SalesOrderActionHandler = void Function(SalesOrderData order);

class SalesOrdersScreen extends StatefulWidget {
  const SalesOrdersScreen({
    super.key,
    this.initialOrderId,
    this.order,
    this.currentUserId = 'user-01',
    this.onApprove,
    this.onConfirm,
    this.onCancel,
  });

  /// Optional `order_id` query parameter to select an order when routing here.
  final String? initialOrderId;
  final SalesOrderData? order;
  final String currentUserId;
  final SalesOrderApprovalHandler? onApprove;
  final SalesOrderActionHandler? onConfirm;
  final SalesOrderActionHandler? onCancel;

  @override
  State<SalesOrdersScreen> createState() => _SalesOrdersScreenState();
}

class _SalesOrdersScreenState extends State<SalesOrdersScreen> {
  late SalesOrderData _order;
  String? _actionFeedback;
  bool? _actionSucceeded;

  @override
  void initState() {
    super.initState();
    _order =
        widget.order ?? SalesOrderData.sample(id: widget.initialOrderId);
  }

  @override
  void didUpdateWidget(covariant SalesOrdersScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.order != widget.order ||
        oldWidget.initialOrderId != widget.initialOrderId) {
      _order =
          widget.order ?? SalesOrderData.sample(id: widget.initialOrderId);
      _actionFeedback = null;
      _actionSucceeded = null;
    }
  }

  bool get _isArabic =>
      Localizations.localeOf(context).languageCode == 'ar';

  void _approve(SalesOrderApprovalData approval) {
    if (widget.onApprove != null) {
      widget.onApprove!(_order, approval);
      return;
    }
    setState(() {
      _order = _order.copyWith(
        version: _order.version + 1,
        approvals: [
          for (final current in _order.approvals)
            if (current.id == approval.id)
              current.copyWith(status: OrderApprovalStatus.approved)
            else
              current,
        ],
      );
      _actionFeedback = _isArabic
          ? 'تم تحديث حالة الاعتماد محليًا للعرض فقط.'
          : 'Approval state updated locally for this preview only.';
      _actionSucceeded = true;
    });
  }

  void _confirmOrder() {
    if (widget.onConfirm != null) {
      widget.onConfirm!(_order);
      return;
    }
    setState(() {
      _order = _order.copyWith(
        orderStatus: 'Confirmed',
        version: _order.version + 1,
      );
      _actionFeedback = _isArabic
          ? 'تم تحديث حالة الأمر محليًا للعرض فقط.'
          : 'Order state updated locally for this preview only.';
      _actionSucceeded = true;
    });
  }

  Future<void> _cancelOrder() async {
    final confirmed = await SalesConfirmDialog.show(
      context,
      title: _isArabic ? 'تأكيد إلغاء أمر البيع' : 'Confirm order cancellation',
      message: _isArabic
          ? 'إلغاء هذا الأمر نهائي ولا يمكن التراجع عنه. هل تريد المتابعة؟'
          : 'Cancelling this order is irreversible and cannot be undone. Continue?',
      confirmLabel: _isArabic
          ? 'إلغاء الأمر نهائيًا'
          : 'Cancel order permanently',
      cancelLabel: _isArabic ? 'عودة' : 'Go back',
      tone: SalesStatusTone.danger,
      details: Directionality(
        textDirection: ui.TextDirection.ltr,
        child: Text(
          _order.orderNumber,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
    if (!confirmed || !mounted) return;
    if (widget.onCancel != null) {
      widget.onCancel!(_order);
      return;
    }
    setState(() {
      _order = _order.copyWith(
        orderStatus: 'Cancelled',
        version: _order.version + 1,
      );
      _actionFeedback = _isArabic
          ? 'تم تحديث حالة الإلغاء محليًا للعرض فقط.'
          : 'Cancellation state updated locally for this preview only.';
      _actionSucceeded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = _isArabic;

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 1000;
          final detailContent = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OrderLinesTable(
                lines: _order.lines,
                currency: _order.currency,
              ),
              SizedBox(height: tokens.spacing.medium),
              OrderApprovalsPanel(
                approvals: _order.approvals,
                currentUserId: widget.currentUserId,
                onApprove: _approve,
              ),
            ],
          );
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: SalesLayout.maxContentWidth,
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.all(tokens.spacing.medium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ScreenHeading(isArabic: isArabic),
                    SizedBox(height: tokens.spacing.medium),
                    OrderStatusStrip(order: _order),
                    if (_order.creditBlocked) ...[
                      SizedBox(height: tokens.spacing.medium),
                      SalesNoticeBanner(
                        title: '409 credit_blocked',
                        message: isArabic
                            ? 'تعذر المتابعة لأن العميل محظور ائتمانيًا أو تجاوز حد الائتمان.'
                            : 'Cannot proceed because the customer is credit-blocked or has exceeded the credit limit.',
                        tone: SalesStatusTone.danger,
                      ),
                    ],
                    if (_actionFeedback != null) ...[
                      SizedBox(height: tokens.spacing.medium),
                      SalesNoticeBanner(
                        message: _actionFeedback!,
                        tone: _actionSucceeded == true
                            ? SalesStatusTone.success
                            : SalesStatusTone.warning,
                      ),
                    ],
                    SizedBox(height: tokens.spacing.medium),
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 7, child: detailContent),
                          SizedBox(width: tokens.spacing.medium),
                          SizedBox(
                            width: 320,
                            child: _OrderActionsPanel(
                              order: _order,
                              onConfirm: _confirmOrder,
                              onCancel: _cancelOrder,
                              onDelivery: () => _goToDelivery(context),
                              onInvoices: () => context.go('/invoices'),
                            ),
                          ),
                        ],
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          detailContent,
                          SizedBox(height: tokens.spacing.medium),
                          _OrderActionsPanel(
                            order: _order,
                            onConfirm: _confirmOrder,
                            onCancel: _cancelOrder,
                            onDelivery: () => _goToDelivery(context),
                            onInvoices: () => context.go('/invoices'),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _goToDelivery(BuildContext context) {
    final uri = Uri(
      path: '/deliveries/new',
      queryParameters: {'order_id': _order.id},
    );
    context.go(uri.toString());
  }
}

class _ScreenHeading extends StatelessWidget {
  const _ScreenHeading({required this.isArabic});

  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: tokens.spacing.medium,
      runSpacing: tokens.spacing.small,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isArabic ? 'أوامر البيع والاعتمادات' : 'Sales orders & approvals',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: tokens.spacing.extraSmall),
            Text(
              isArabic
                  ? 'مراجعة حالات التنفيذ والفوترة والدفع والاعتمادات.'
                  : 'Review order, fulfillment, invoicing, payment, and approvals.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: tokens.colors.textSecondary,
              ),
            ),
          ],
        ),
        SalesStatusBadge(
          label: isArabic
              ? 'معاينة واجهة · بلا استدعاءات API'
              : 'UI preview · no API calls',
          tone: SalesStatusTone.info,
          dense: true,
        ),
      ],
    );
  }
}

class _OrderActionsPanel extends StatelessWidget {
  const _OrderActionsPanel({
    required this.order,
    required this.onConfirm,
    required this.onCancel,
    required this.onDelivery,
    required this.onInvoices,
  });

  final SalesOrderData order;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  final VoidCallback onDelivery;
  final VoidCallback onInvoices;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final canCancel = order.canCancel;
    final cancelReason = isArabic
        ? 'لا يمكن إلغاء أمر بدأ تنفيذه أو فوترته أو دفعه.'
        : 'Orders with fulfillment, invoicing, or payment activity cannot be cancelled.';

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
            isArabic ? 'ملخص وإجراءات الأمر' : 'Order summary & actions',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: tokens.spacing.medium),
          _SummaryRow(
            label: isArabic ? 'المجموع الفرعي' : 'Subtotal',
            amount: order.subtotal,
            currency: order.currency,
          ),
          SizedBox(height: tokens.spacing.small),
          _SummaryRow(
            label: isArabic ? 'إجمالي الضريبة' : 'Total tax',
            amount: order.taxTotal,
            currency: order.currency,
          ),
          Divider(height: tokens.spacing.largeMedium),
          _SummaryRow(
            label: isArabic ? 'الإجمالي' : 'Total',
            amount: order.total,
            currency: order.currency,
            emphasize: true,
          ),
          SizedBox(height: tokens.spacing.medium),
          FilledButton.icon(
            onPressed: order.canConfirm ? onConfirm : null,
            icon: const Icon(Icons.verified_outlined),
            label: Text(isArabic ? 'تأكيد الأمر' : 'Confirm order'),
          ),
          SizedBox(height: tokens.spacing.small),
          Tooltip(
            message: canCancel ? '' : cancelReason,
            child: OutlinedButton.icon(
              onPressed: canCancel ? onCancel : null,
              icon: const Icon(Icons.cancel_outlined),
              label: Text(isArabic ? 'إلغاء الأمر' : 'Cancel order'),
              style: OutlinedButton.styleFrom(
                foregroundColor: tokens.statusForeground(
                  SalesStatusTone.danger,
                ),
              ),
            ),
          ),
          SizedBox(height: tokens.spacing.medium),
          OutlinedButton.icon(
            onPressed: onDelivery,
            icon: const Icon(Icons.local_shipping_outlined),
            label: Text(isArabic ? 'تسجيل التسليم' : 'Record delivery'),
          ),
          TextButton.icon(
            onPressed: onInvoices,
            icon: const Icon(Icons.receipt_long_outlined),
            label: Text(isArabic ? 'عرض الفواتير' : 'View invoices'),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.amount,
    required this.currency,
    this.emphasize = false,
  });

  final String label;
  final double amount;
  final String currency;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final style = emphasize
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.bodyMedium;
    final value = NumberFormat.currency(
      name: currency,
      decimalDigits: currency == 'YER' ? 3 : 2,
    ).format(amount);
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Directionality(
          textDirection: ui.TextDirection.ltr,
          child: SelectableText(value, style: style),
        ),
      ],
    );
  }
}
