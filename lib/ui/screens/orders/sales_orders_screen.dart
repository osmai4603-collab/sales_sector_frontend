import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:sales_api/sales_api.dart';

import '../../../application/core/application_core.dart';
import '../../../application/features/features.dart';
import '../../../application/models/models.dart';
import '../../../core/di/injection.dart';
import '../../../core/themes/design_tokens.dart';
import '../../../core/utils/currency_places.dart';
import '../../../core/utils/decimal_money.dart';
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
    this.currentUserId = '',
    this.controller,
    this.onApprove,
    this.onConfirm,
    this.onCancel,
  });

  /// Optional `order_id` query parameter to select an order when routing here.
  final String? initialOrderId;
  final SalesOrderData? order;
  final String currentUserId;
  final OrdersController? controller;
  final SalesOrderApprovalHandler? onApprove;
  final SalesOrderActionHandler? onConfirm;
  final SalesOrderActionHandler? onCancel;

  @override
  State<SalesOrdersScreen> createState() => _SalesOrdersScreenState();
}

class _SalesOrdersScreenState extends State<SalesOrdersScreen> {
  SalesOrderData? _order;
  late final OrdersController _controller;
  late final bool _ownsController;
  String? _actionFeedback;
  bool? _actionSucceeded;
  bool _commandInProgress = false;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? sl<OrdersController>();
    if (widget.order == null) _controller.load();
  }

  @override
  void didUpdateWidget(covariant SalesOrdersScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.order != widget.order ||
        oldWidget.initialOrderId != widget.initialOrderId) {
      _order = widget.order;
      _actionFeedback = null;
      _actionSucceeded = null;
    }
  }

  @override
  void dispose() {
    if (_ownsController) _controller.close();
    super.dispose();
  }

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';

  Future<void> _approve(
    SalesOrderData order,
    SalesOrderApprovalData approval,
  ) async {
    if (widget.onApprove != null) {
      widget.onApprove!(order, approval);
      return;
    }
    await _runCommand(
      () => _controller.approve(
        id: order.id,
        approvalType: approval.type == OrderApprovalType.credit
            ? 'CREDIT'
            : 'DISCOUNT',
        requestedBy: approval.requestedBy,
        decidedBy: widget.currentUserId,
        context: RequestContext(idempotencyKey: generateIdempotencyKey()),
      ),
    );
  }

  Future<void> _confirmOrder(SalesOrderData order) async {
    if (widget.onConfirm != null) {
      widget.onConfirm!(order);
      return;
    }
    await _runCommand(
      () => _controller.confirm(
        order.id,
        context: RequestContext(idempotencyKey: generateIdempotencyKey()),
      ),
    );
  }

  Future<void> _cancelOrder(SalesOrderData order) async {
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
          order.orderNumber,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
    if (!confirmed || !mounted) return;
    if (widget.onCancel != null) {
      widget.onCancel!(order);
      return;
    }
    await _runCommand(
      () => _controller.cancel(
        order.id,
        context: RequestContext(idempotencyKey: generateIdempotencyKey()),
      ),
    );
  }

  Future<void> _runCommand(
    Future<CommandState<SalesOrderViewModel>> Function() action,
  ) async {
    if (_commandInProgress) return;
    setState(() => _commandInProgress = true);
    final result = await action();
    if (!mounted) return;
    setState(() => _commandInProgress = false);
    if (result is CommandSuccess<SalesOrderViewModel>) {
      setState(() {
        _actionFeedback = _isArabic
            ? 'تمت العملية بنجاح.'
            : 'Operation completed successfully.';
        _actionSucceeded = true;
      });
    } else if (result is CommandFailure<SalesOrderViewModel>) {
      setState(() {
        _actionFeedback = _formatError(result.error);
        _actionSucceeded = false;
      });
    }
  }

  Future<void> _createOrder() async {
    final input = await showDialog<SalesOrderViewModel>(
      context: context,
      builder: (dialogContext) => const _CreateOrderDialog(),
    );
    if (input == null) return;
    await _runCommand(
      () => _controller.create(
        input,
        context: RequestContext(idempotencyKey: generateIdempotencyKey()),
      ),
    );
  }

  String _formatError(ApiError error) {
    final code = error.code?.toString();
    final status = error.statusCode;
    final correlation = error.correlationId;
    final prefix = status != null || (code != null && code.isNotEmpty)
        ? '${status ?? ''}${status != null && code != null ? ' ' : ''}${code ?? ''}'
        : '';
    return [
      if (prefix.trim().isNotEmpty) prefix.trim(),
      error.message,
      if (correlation != null && correlation.isNotEmpty)
        '${_isArabic ? 'معرّف الارتباط' : 'Correlation ID'}: $correlation',
    ].join(' ');
  }

  SalesOrderData _fromViewModel(SalesOrderViewModel order) {
    final places = CurrencyPlaces.placesFor(order.currency);
    OrderApprovalStatus approvalStatus(String status) =>
        switch (status.toLowerCase()) {
          'approved' => OrderApprovalStatus.approved,
          'rejected' => OrderApprovalStatus.rejected,
          _ => OrderApprovalStatus.pending,
        };
    return SalesOrderData(
      id: order.id,
      orderNumber: order.orderNumber.isEmpty ? order.id : order.orderNumber,
      customerNameEn: order.customerId,
      customerNameAr: order.customerId,
      orderStatus: order.orderStatus,
      fulfillmentStatus: order.fulfillmentStatus,
      invoicingStatus: order.invoicingStatus,
      paymentStatus: order.paymentStatus,
      invoicingPolicy: order.invoicingPolicy,
      version: order.version,
      currency: order.currency,
      subtotal: order.subtotal.roundToPlaces(places),
      taxTotal: order.taxTotal.roundToPlaces(places),
      total: order.total.roundToPlaces(places),
      creditBlocked: order.approvals.any(
        (approval) =>
            approval.approvalType.toUpperCase() == 'CREDIT' &&
            approvalStatus(approval.status) == OrderApprovalStatus.pending,
      ),
      lines: order.lines
          .map(
            (line) => SalesOrderLineData(
              sku: line.productId,
              nameEn: line.productId,
              nameAr: line.productId,
              quantity:
                  int.tryParse(
                    line.orderedQuantity
                        .roundToPlaces(0)
                        .toPlainString()
                        .split('.')
                        .first,
                  ) ??
                  0,
              unitPrice: line.unitPrice.roundToPlaces(places),
              taxAmount: line.netAmount
                  .multiply(line.taxRate)
                  .roundToPlaces(places),
              lineTotal: line.netAmount.roundToPlaces(places),
            ),
          )
          .toList(growable: false),
      approvals: order.approvals
          .map(
            (approval) => SalesOrderApprovalData(
              id: approval.id ?? '',
              type: approval.approvalType.toUpperCase() == 'CREDIT'
                  ? OrderApprovalType.credit
                  : OrderApprovalType.discount,
              status: approvalStatus(approval.status),
              requestedBy: approval.requestedBy,
              requesterNameEn: approval.requestedBy,
              requesterNameAr: approval.requestedBy,
              requestedAt: '-',
              titleEn: '${approval.approvalType} approval',
              titleAr: 'اعتماد ${approval.approvalType}',
            ),
          )
          .toList(growable: false),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = _isArabic;
    return BlocBuilder<OrdersController, PagedState<SalesOrderViewModel>>(
      bloc: _controller,
      builder: (context, state) {
        SalesOrderData? order = _order;
        if (order == null && state is PagedSuccess<SalesOrderViewModel>) {
          final items = state.items;
          final selected = widget.initialOrderId == null
              ? (items.isEmpty ? null : items.first)
              : items.cast<SalesOrderViewModel?>().firstWhere(
                  (item) => item?.id == widget.initialOrderId,
                  orElse: () => items.isEmpty ? null : items.first,
                );
          if (selected != null) order = _fromViewModel(selected);
        }

        if (order == null) {
          return SafeArea(
            child: Center(
              child: state is PagedLoadingFirstPage
                  ? const CircularProgressIndicator()
                  : state is PagedFailure
                  ? SalesNoticeBanner(
                      title: isArabic
                          ? 'تعذر تحميل أوامر البيع'
                          : 'Unable to load sales orders',
                      message: _formatError(
                        (state as PagedFailure<SalesOrderViewModel>).error,
                      ),
                      tone: SalesStatusTone.danger,
                    )
                  : Text(
                      isArabic ? 'لا توجد أوامر بيع' : 'No sales orders found',
                    ),
            ),
          );
        }

        final displayOrder = order;
        final isWide = MediaQuery.sizeOf(context).width >= 1000;
        final detailContent = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OrderLinesTable(
              lines: displayOrder.lines,
              currency: displayOrder.currency,
            ),
            SizedBox(height: tokens.spacing.medium),
            OrderApprovalsPanel(
              approvals: displayOrder.approvals,
              currentUserId: widget.currentUserId,
              onApprove: (approval) => _approve(displayOrder, approval),
            ),
          ],
        );
        return SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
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
                        _ScreenHeading(
                          isArabic: isArabic,
                          onCreate: _createOrder,
                        ),
                        SizedBox(height: tokens.spacing.medium),
                        OrderStatusStrip(order: displayOrder),
                        if (displayOrder.creditBlocked) ...[
                          SizedBox(height: tokens.spacing.medium),
                          SalesNoticeBanner(
                            title: isArabic
                                ? 'الحجز الائتماني متوقف'
                                : 'Credit blocked',
                            message: isArabic
                                ? 'تعذر المتابعة لأن الاعتماد الائتماني ما زال معلّقًا.'
                                : 'Cannot proceed while the credit approval is pending.',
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
                                  order: displayOrder,
                                  onConfirm: () => _confirmOrder(displayOrder),
                                  onCancel: () => _cancelOrder(displayOrder),
                                  onDelivery: () =>
                                      _goToDelivery(context, displayOrder),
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
                                order: displayOrder,
                                onConfirm: () => _confirmOrder(displayOrder),
                                onCancel: () => _cancelOrder(displayOrder),
                                onDelivery: () =>
                                    _goToDelivery(context, displayOrder),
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
      },
    );
  }

  void _goToDelivery(BuildContext context, SalesOrderData order) {
    final uri = Uri(
      path: '/deliveries/new',
      queryParameters: {'order_id': order.id},
    );
    context.go(uri.toString());
  }
}

class _ScreenHeading extends StatelessWidget {
  const _ScreenHeading({required this.isArabic, required this.onCreate});

  final bool isArabic;
  final VoidCallback onCreate;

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
        Wrap(
          spacing: SalesThemeTokens.of(context).spacing.small,
          children: [
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: Text(isArabic ? 'إنشاء أمر' : 'Create order'),
            ),
            SalesStatusBadge(
              label: isArabic
                  ? 'متصل بخادم المبيعات'
                  : 'Connected to sales API',
              tone: SalesStatusTone.info,
              dense: true,
            ),
          ],
        ),
      ],
    );
  }
}

class _CreateOrderDialog extends StatefulWidget {
  const _CreateOrderDialog();

  @override
  State<_CreateOrderDialog> createState() => _CreateOrderDialogState();
}

class _CreateOrderDialogState extends State<_CreateOrderDialog> {
  final _customerId = TextEditingController(text: 'customer-001');
  final _productId = TextEditingController(text: 'SKU-1042');
  final _quantity = TextEditingController(text: '1');
  final _unitPrice = TextEditingController(text: '100');
  final _currency = TextEditingController(text: 'YER');

  @override
  void dispose() {
    _customerId.dispose();
    _productId.dispose();
    _quantity.dispose();
    _unitPrice.dispose();
    _currency.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return AlertDialog(
      title: Text(isArabic ? 'إنشاء أمر بيع' : 'Create sales order'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const ValueKey('order-create-customer'),
                controller: _customerId,
                decoration: const InputDecoration(labelText: 'Customer ID'),
              ),
              TextField(
                key: const ValueKey('order-create-product'),
                controller: _productId,
                decoration: const InputDecoration(labelText: 'Product ID'),
              ),
              TextField(
                key: const ValueKey('order-create-currency'),
                controller: _currency,
                decoration: const InputDecoration(labelText: 'Currency'),
              ),
              TextField(
                key: const ValueKey('order-create-quantity'),
                controller: _quantity,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Quantity'),
              ),
              TextField(
                key: const ValueKey('order-create-unit-price'),
                controller: _unitPrice,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Unit price'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(isArabic ? 'إلغاء' : 'Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final currency = _currency.text.trim().toUpperCase();
            final places = CurrencyPlaces.placesFor(currency);
            final quantity = DecimalMoney.parse(_quantity.text, places: places);
            final unitPrice = DecimalMoney.parse(
              _unitPrice.text,
              places: places,
            );
            final netAmount = quantity
                .multiply(unitPrice)
                .roundToPlaces(places);
            final line = OrderLineViewModel(
              productId: _productId.text.trim(),
              orderedQuantity: quantity,
              deliveredQuantity: DecimalMoney.zero(places: places),
              invoicedQuantity: DecimalMoney.zero(places: places),
              unitPrice: unitPrice,
              lineDiscountPct: DecimalMoney.zero(places: places),
              taxRate: DecimalMoney.zero(places: places),
              netAmount: netAmount,
            );
            Navigator.of(context).pop(
              SalesOrderViewModel(
                id: '',
                customerId: _customerId.text.trim(),
                orderNumber: '',
                currency: currency,
                orderStatus: OrderStatus.draft,
                fulfillmentStatus: FulfillmentStatus.notStarted,
                invoicingStatus: InvoicingStatus.notInvoiced,
                paymentStatus: PaymentStatus.unpaid,
                invoicingPolicy: InvoicingPolicy.delivered,
                version: 1,
                subtotal: netAmount,
                discountTotal: DecimalMoney.zero(places: places),
                taxTotal: DecimalMoney.zero(places: places),
                total: netAmount,
                lines: [line],
                approvals: const [],
                snapshotLocked: false,
              ),
            );
          },
          child: Text(isArabic ? 'إنشاء' : 'Create'),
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
  final DecimalMoney amount;
  final String currency;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final style = emphasize
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.bodyMedium;
    final value =
        NumberFormat.currency(
          name: currency,
          decimalDigits: CurrencyPlaces.placesFor(currency),
        ).format(
          double.parse(
            amount
                .roundToPlaces(CurrencyPlaces.placesFor(currency))
                .toPlainString(),
          ),
        );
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
