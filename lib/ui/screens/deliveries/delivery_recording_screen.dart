import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_api/sales_api.dart';

import '../../../application/core/application_core.dart';
import '../../../application/features/features.dart';
import '../../../application/models/models.dart';
import '../../../core/di/injection.dart';
import '../../../core/themes/design_tokens.dart';
import '../../../core/utils/decimal_money.dart';
import '../../../core/widgets/sales_confirm_dialog.dart';
import '../../../core/widgets/sales_notice_banner.dart';
import '../../../core/widgets/sales_status_badge.dart';
import '../../routes/app_routes.dart';

String _formatQuantity(DecimalMoney quantity) {
  var value = quantity.toPlainString();
  if (value.contains('.')) {
    value = value.replaceFirst(RegExp(r'0+$'), '');
    value = value.replaceFirst(RegExp(r'\.$'), '');
  }
  return value;
}

class DeliveryLineData {
  const DeliveryLineData({
    required this.sku,
    this.orderLineId,
    required this.nameEn,
    required this.nameAr,
    required this.orderedQuantity,
    required this.deliveredQuantity,
    required this.deliverNowQuantity,
  });

  final String sku;
  final String? orderLineId;
  final String nameEn;
  final String nameAr;
  final DecimalMoney orderedQuantity;
  final DecimalMoney deliveredQuantity;
  final DecimalMoney deliverNowQuantity;

  DecimalMoney get remainingQuantity =>
      (orderedQuantity - deliveredQuantity).maxZero();

  /// Zero leaves a line unselected; every selected quantity must fit in the
  /// remaining order quantity.
  bool get isQuantityValid =>
      deliverNowQuantity.isZero ||
      (!deliverNowQuantity.isNegative &&
          (deliverNowQuantity < remainingQuantity ||
              deliverNowQuantity == remainingQuantity));

  String name(bool isArabic) => isArabic ? nameAr : nameEn;

  DeliveryLineData copyWith({
    DecimalMoney? deliveredQuantity,
    DecimalMoney? deliverNowQuantity,
  }) {
    return DeliveryLineData(
      sku: sku,
      orderLineId: orderLineId,
      nameEn: nameEn,
      nameAr: nameAr,
      orderedQuantity: orderedQuantity,
      deliveredQuantity: deliveredQuantity ?? this.deliveredQuantity,
      deliverNowQuantity: deliverNowQuantity ?? this.deliverNowQuantity,
    );
  }
}

class DeliveryOrderData {
  const DeliveryOrderData({
    required this.id,
    required this.orderNumber,
    required this.customerNameEn,
    required this.customerNameAr,
    required this.isConfirmed,
    required this.lines,
  });

  final String id;
  final String orderNumber;
  final String customerNameEn;
  final String customerNameAr;
  final bool isConfirmed;
  final List<DeliveryLineData> lines;

  String customerName(bool isArabic) =>
      isArabic ? customerNameAr : customerNameEn;

  bool get hasSelectedQuantity => lines.any(
    (line) =>
        !line.deliverNowQuantity.isZero && !line.deliverNowQuantity.isNegative,
  );

  bool get allQuantitiesValid => lines.every((line) => line.isQuantityValid);

  bool get canSubmit =>
      isConfirmed &&
      lines.isNotEmpty &&
      allQuantitiesValid &&
      hasSelectedQuantity;

  DeliveryOrderData copyWith({List<DeliveryLineData>? lines}) {
    return DeliveryOrderData(
      id: id,
      orderNumber: orderNumber,
      customerNameEn: customerNameEn,
      customerNameAr: customerNameAr,
      isConfirmed: isConfirmed,
      lines: lines ?? this.lines,
    );
  }
}

class DeliveryRecordingScreen extends StatefulWidget {
  const DeliveryRecordingScreen({
    super.key,
    this.initialOrderId,
    this.order,
    this.ordersController,
    this.fulfillmentController,
  });

  /// Order ID supplied from `/deliveries/new?order_id=...`.
  final String? initialOrderId;
  final DeliveryOrderData? order;
  final OrdersController? ordersController;
  final FulfillmentController? fulfillmentController;

  @override
  State<DeliveryRecordingScreen> createState() =>
      _DeliveryRecordingScreenState();
}

class _DeliveryRecordingScreenState extends State<DeliveryRecordingScreen> {
  DeliveryOrderData? _order;
  late final TextEditingController _orderIdController;
  late final TextEditingController _dateController;
  Map<String, TextEditingController> _quantityControllers = {};
  OrdersController? _ordersController;
  late final FulfillmentController _fulfillmentController;
  late final bool _ownsOrdersController;
  late final bool _ownsFulfillmentController;
  String? _recordedDeliveryNumber;
  String? _recordedDeliveryId;
  String? _actionError;
  bool _commandInProgress = false;

  @override
  void initState() {
    super.initState();
    _ownsOrdersController =
        widget.order == null && widget.ordersController == null;
    _ownsFulfillmentController = widget.fulfillmentController == null;
    if (widget.order == null) {
      _ordersController = widget.ordersController ?? sl<OrdersController>();
    }
    _fulfillmentController =
        widget.fulfillmentController ?? sl<FulfillmentController>();
    _initializeOrder();
    _orderIdController = TextEditingController(
      text: widget.initialOrderId ?? _order?.id ?? '',
    );
    _dateController = TextEditingController(text: '2026-12-10');
    if (widget.order == null) {
      _ordersController!.load(page: 1, pageSize: 100);
    }
  }

  @override
  void didUpdateWidget(covariant DeliveryRecordingScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialOrderId != widget.initialOrderId ||
        oldWidget.order != widget.order) {
      _resetOrder();
    }
  }

  void _initializeOrder() {
    _order = null;
    final providedOrder = widget.order;
    if (providedOrder != null &&
        (widget.initialOrderId == null ||
            providedOrder.id == widget.initialOrderId)) {
      _order = providedOrder;
    }
    final order = _order;
    if (order == null) return;
    _initializeQuantityControllers(order);
  }

  void _initializeQuantityControllers(DeliveryOrderData order) {
    _quantityControllers = {
      for (final line in order.lines)
        line.sku: TextEditingController(
          text: line.deliverNowQuantity.toPlainString(),
        ),
    };
  }

  void _resetOrder() {
    for (final controller in _quantityControllers.values) {
      controller.dispose();
    }
    _quantityControllers = {};
    _order = null;
    _initializeOrder();
    _orderIdController.text = widget.initialOrderId ?? _order?.id ?? '';
    _recordedDeliveryNumber = null;
    _recordedDeliveryId = null;
    setState(() {});
  }

  @override
  void dispose() {
    _orderIdController.dispose();
    _dateController.dispose();
    for (final controller in _quantityControllers.values) {
      controller.dispose();
    }
    if (_ownsOrdersController) _ordersController?.close();
    if (_ownsFulfillmentController) _fulfillmentController.close();
    super.dispose();
  }

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';

  bool _matchesRequestedOrder(DeliveryOrderData? order) =>
      order != null &&
      order.id.trim().isNotEmpty &&
      (widget.initialOrderId == null || order.id == widget.initialOrderId);

  void _reloadOrders() {
    _ordersController?.load(page: 1, pageSize: 100);
  }

  void _updateQuantity(DeliveryLineData line, String value) {
    final order = _order;
    if (order == null) return;
    DecimalMoney quantity;
    try {
      quantity = DecimalMoney.parse(
        value.trim().isEmpty ? '0' : value,
        places: 6,
      );
    } catch (_) {
      quantity = DecimalMoney.parse('-1', places: 6);
    }
    final updatedLines = [
      for (final current in order.lines)
        if (current.sku == line.sku)
          current.copyWith(deliverNowQuantity: quantity)
        else
          current,
    ];
    setState(() {
      _order = order.copyWith(lines: updatedLines);
      _recordedDeliveryNumber = null;
      _recordedDeliveryId = null;
      _actionError = null;
    });
  }

  Future<void> _recordDelivery() async {
    final order = _order;
    if (order == null ||
        !_matchesRequestedOrder(order) ||
        !order.canSubmit ||
        _commandInProgress) {
      return;
    }
    final orderId = widget.initialOrderId ?? order.id;

    final isArabic = _isArabic;
    final selectedLines = order.lines
        .where(
          (line) =>
              !line.deliverNowQuantity.isZero &&
              !line.deliverNowQuantity.isNegative,
        )
        .toList();
    final confirmed = await SalesConfirmDialog.show(
      context,
      title: isArabic
          ? 'تأكيد تسجيل التسليم النهائي'
          : 'Confirm final delivery',
      message: isArabic
          ? 'سيُسجّل هذا التسليم نهائيًا ولا يمكن تعديله أو التراجع عنه. هل تريد المتابعة؟'
          : 'This delivery will be recorded permanently and cannot be changed or undone. Continue?',
      confirmLabel: isArabic
          ? 'تسجيل التسليم نهائيًا'
          : 'Record delivery permanently',
      cancelLabel: isArabic ? 'عودة' : 'Go back',
      tone: SalesStatusTone.danger,
      details: Directionality(
        textDirection: ui.TextDirection.ltr,
        child: Text(
          '${order.id} · ${selectedLines.length} ${isArabic ? 'بنود' : 'lines'}',
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ),
    );
    if (!confirmed || !mounted) return;

    setState(() {
      _commandInProgress = true;
      _actionError = null;
    });
    final input = DeliveryViewModel(
      orderId: orderId,
      lines: [
        for (final line in selectedLines)
          DeliveryLineViewModel(
            orderLineId: line.orderLineId ?? line.sku,
            quantity: line.deliverNowQuantity,
          ),
      ],
    );
    final result = await _fulfillmentController.record(
      orderId,
      input,
      context: RequestContext(idempotencyKey: generateIdempotencyKey()),
    );
    if (!mounted) return;
    setState(() => _commandInProgress = false);
    if (result is CommandSuccess<DeliveryViewModel>) {
      final delivery = result.result;
      setState(() {
        _order = order.copyWith(
          lines: [
            for (final line in order.lines)
              line.copyWith(
                deliveredQuantity:
                    line.deliveredQuantity + line.deliverNowQuantity,
                deliverNowQuantity: DecimalMoney.zero(places: 6),
              ),
          ],
        );
        for (final controller in _quantityControllers.values) {
          controller.text = '0';
        }
        _recordedDeliveryNumber =
            delivery.deliveryNumber ?? delivery.id ?? 'recorded';
        _recordedDeliveryId = delivery.id;
      });
    } else if (result is CommandFailure<DeliveryViewModel>) {
      setState(() => _actionError = _formatError(result.error));
    }
  }

  String _formatError(ApiError error) {
    final status = error.statusCode;
    final code = error.code?.toString();
    final prefix = [
      if (status != null) status.toString(),
      if (code != null && code.isNotEmpty) code,
    ].join(' ');
    return [
      if (prefix.isNotEmpty) prefix,
      error.message,
      if (error.correlationId != null && error.correlationId!.isNotEmpty)
        '${_isArabic ? 'معرّف الارتباط' : 'Correlation ID'}: ${error.correlationId}',
    ].join(' ');
  }

  DeliveryOrderData _fromViewModel(SalesOrderViewModel order) {
    return DeliveryOrderData(
      id: order.id,
      orderNumber: order.orderNumber,
      customerNameEn: order.customerId,
      customerNameAr: order.customerId,
      isConfirmed: order.orderStatus == OrderStatus.confirmed,
      lines: order.lines
          .map(
            (line) => DeliveryLineData(
              sku: line.id ?? line.productId,
              orderLineId: line.id,
              nameEn: line.productId,
              nameAr: line.productId,
              orderedQuantity: line.orderedQuantity.roundToPlaces(6),
              deliveredQuantity: line.deliveredQuantity.roundToPlaces(6),
              deliverNowQuantity: DecimalMoney.zero(places: 6),
            ),
          )
          .toList(growable: false),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.order == null) {
      return BlocBuilder<OrdersController, PagedState<SalesOrderViewModel>>(
        bloc: _ordersController!,
        builder: (context, state) {
          if (_order == null && state is PagedSuccess<SalesOrderViewModel>) {
            final selected = widget.initialOrderId == null
                ? (state.items.isEmpty ? null : state.items.first)
                : state.items.cast<SalesOrderViewModel?>().firstWhere(
                    (item) => item?.id == widget.initialOrderId,
                    orElse: () => null,
                  );
            if (selected != null) {
              _order = _fromViewModel(selected);
              _initializeQuantityControllers(_order!);
              _orderIdController.text = selected.id;
            }
          }
          final order = _order;
          if (order == null) {
            return SafeArea(
              child: Center(
                child: state is PagedLoadingFirstPage
                    ? const CircularProgressIndicator()
                    : state is PagedFailure
                    ? _buildOrderUnavailable(
                        context,
                        title: 'Unable to load sales orders',
                        message: _formatError(
                          (state as PagedFailure<SalesOrderViewModel>).error,
                        ),
                        onReload: _reloadOrders,
                        tone: SalesStatusTone.danger,
                      )
                    : _buildOrderUnavailable(
                        context,
                        title: widget.initialOrderId == null
                            ? 'No sales orders found'
                            : 'Sales order not found',
                        message: widget.initialOrderId == null
                            ? 'No sales orders are available.'
                            : 'No sales order was found for ID "${widget.initialOrderId}". No delivery was recorded.',
                        onReload: _reloadOrders,
                      ),
              ),
            );
          }
          return _buildOrderContent(context, order);
        },
      );
    }
    final order = _order;
    if (!_matchesRequestedOrder(order)) {
      return SafeArea(
        child: Center(
          child: _buildOrderUnavailable(
            context,
            title: 'Sales order not found',
            message:
                'No sales order was found for ID "${widget.initialOrderId}". No delivery was recorded.',
          ),
        ),
      );
    }
    return _buildOrderContent(context, order!);
  }

  Widget _buildOrderUnavailable(
    BuildContext context, {
    required String title,
    required String message,
    VoidCallback? onReload,
    SalesStatusTone tone = SalesStatusTone.warning,
  }) {
    final tokens = SalesThemeTokens.of(context);
    return Padding(
      padding: EdgeInsets.all(tokens.spacing.medium),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SalesNoticeBanner(title: title, message: message, tone: tone),
          SizedBox(height: tokens.spacing.medium),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: tokens.spacing.small,
            runSpacing: tokens.spacing.small,
            children: [
              if (onReload != null)
                OutlinedButton.icon(
                  key: const ValueKey('delivery-orders-reload'),
                  onPressed: onReload,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reload orders'),
                ),
              OutlinedButton.icon(
                key: const ValueKey('delivery-not-found-orders-navigation'),
                onPressed: () => context.go('/orders'),
                icon: const Icon(Icons.shopping_cart_outlined),
                label: const Text('Sales orders'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderContent(BuildContext context, DeliveryOrderData order) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = _isArabic;
    final canSubmit = _matchesRequestedOrder(order) && order.canSubmit;

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: SalesLayout.maxContentWidth,
            ),
            child: SingleChildScrollView(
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
                            isArabic ? 'تسجيل التسليم' : 'Delivery recording',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          SizedBox(height: tokens.spacing.extraSmall),
                          Text(
                            isArabic
                                ? 'تسجيل تسليم جزئي أو كامل لأمر بيع مؤكد.'
                                : 'Record a partial or full delivery for a confirmed sales order.',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: tokens.colors.textSecondary),
                          ),
                        ],
                      ),
                      SalesStatusBadge(
                        label: _commandInProgress
                            ? (isArabic ? 'جارٍ التسجيل' : 'Recording')
                            : (isArabic
                                  ? 'خادم التسليم'
                                  : 'Server fulfillment'),
                        tone: _commandInProgress
                            ? SalesStatusTone.info
                            : SalesStatusTone.success,
                        dense: true,
                      ),
                    ],
                  ),
                  SizedBox(height: tokens.spacing.medium),
                  if (_recordedDeliveryNumber != null) ...[
                    SalesNoticeBanner(
                      key: const ValueKey('delivery-recorded'),
                      message: isArabic
                          ? 'تم تسجيل التسليم $_recordedDeliveryNumber بنجاح.'
                          : 'Delivery $_recordedDeliveryNumber was recorded successfully.',
                      tone: SalesStatusTone.success,
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: OutlinedButton.icon(
                        key: const ValueKey('delivery-view-details'),
                        onPressed: () {
                          final order = Uri.encodeQueryComponent(
                            _order?.id ?? '',
                          );
                          final path = _recordedDeliveryId == null
                              ? AppRoutes.deliveries
                              : '${AppRoutes.deliveries}/${Uri.encodeComponent(_recordedDeliveryId!)}';
                          context.go('$path?order_id=$order');
                        },
                        icon: const Icon(Icons.open_in_new),
                        label: Text(
                          isArabic ? 'عرض سجل التسليم' : 'View delivery record',
                        ),
                      ),
                    ),
                    SizedBox(height: tokens.spacing.medium),
                  ],
                  if (_actionError != null) ...[
                    SalesNoticeBanner(
                      key: const ValueKey('delivery-error'),
                      message: _actionError!,
                      tone: SalesStatusTone.danger,
                    ),
                    SizedBox(height: tokens.spacing.medium),
                  ],
                  _OrderContextCard(
                    order: order,
                    orderIdController: _orderIdController,
                    dateController: _dateController,
                    isArabic: isArabic,
                  ),
                  SizedBox(height: tokens.spacing.medium),
                  SalesNoticeBanner(
                    title: isArabic
                        ? 'التسليمات غير قابلة للتعديل'
                        : 'Deliveries are immutable',
                    message: isArabic
                        ? 'تأكد من الكميات قبل المتابعة. لا يمكن تعديل سجل التسليم أو التراجع عنه بعد تأكيده.'
                        : 'Review quantities before continuing. A confirmed delivery record cannot be edited or reversed.',
                    tone: SalesStatusTone.warning,
                  ),
                  SizedBox(height: tokens.spacing.medium),
                  _DeliveryLinesTable(
                    order: order,
                    controllers: _quantityControllers,
                    isArabic: isArabic,
                    onQuantityChanged: _updateQuantity,
                  ),
                  SizedBox(height: tokens.spacing.small),
                  Text(
                    isArabic
                        ? 'الكمية ٠ تعني عدم اختيار البند. أدخل كمية من ١ إلى المتبقي للتسليم.'
                        : 'Quantity 0 leaves a line unselected. Enter a value from 1 through the remaining quantity to deliver it.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: tokens.colors.textSecondary,
                    ),
                  ),
                  SizedBox(height: tokens.spacing.medium),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: tokens.spacing.small,
                    runSpacing: tokens.spacing.small,
                    children: [
                      Wrap(
                        spacing: tokens.spacing.small,
                        runSpacing: tokens.spacing.small,
                        children: [
                          OutlinedButton.icon(
                            key: const ValueKey('orders-navigation'),
                            onPressed: () => context.go('/orders'),
                            icon: const Icon(Icons.shopping_cart_outlined),
                            label: Text(
                              isArabic ? 'أوامر البيع' : 'Sales orders',
                            ),
                          ),
                          TextButton.icon(
                            key: const ValueKey('invoices-navigation'),
                            onPressed: () => context.go('/invoices'),
                            icon: const Icon(Icons.receipt_long_outlined),
                            label: Text(isArabic ? 'الفواتير' : 'Invoices'),
                          ),
                        ],
                      ),
                      FilledButton.icon(
                        key: const ValueKey('delivery-submit'),
                        onPressed: canSubmit && !_commandInProgress
                            ? _recordDelivery
                            : null,
                        icon: const Icon(Icons.local_shipping_outlined),
                        label: Text(
                          isArabic ? 'تسجيل التسليم' : 'Record delivery',
                        ),
                      ),
                    ],
                  ),
                  if (!order.isConfirmed) ...[
                    SizedBox(height: tokens.spacing.small),
                    Text(
                      isArabic
                          ? 'لا يمكن تسجيل التسليم إلا لأمر بيع مؤكد.'
                          : 'Delivery can only be recorded for a confirmed sales order.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: tokens.statusForeground(SalesStatusTone.danger),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderContextCard extends StatelessWidget {
  const _OrderContextCard({
    required this.order,
    required this.orderIdController,
    required this.dateController,
    required this.isArabic,
  });

  final DeliveryOrderData order;
  final TextEditingController orderIdController;
  final TextEditingController dateController;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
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
            spacing: tokens.spacing.small,
            runSpacing: tokens.spacing.small,
            children: [
              Text(
                isArabic ? 'بيانات أمر البيع' : 'Sales order context',
                style: textTheme.titleMedium,
              ),
              SalesStatusBadge(
                label: isArabic
                    ? (order.isConfirmed ? 'مؤكد' : 'غير مؤكد')
                    : (order.isConfirmed ? 'Confirmed' : 'Not confirmed'),
                tone: order.isConfirmed
                    ? SalesStatusTone.success
                    : SalesStatusTone.warning,
              ),
            ],
          ),
          SizedBox(height: tokens.spacing.medium),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 700;
              final fieldWidth = wide
                  ? (constraints.maxWidth - tokens.spacing.medium) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: tokens.spacing.medium,
                runSpacing: tokens.spacing.medium,
                children: [
                  SizedBox(
                    width: fieldWidth,
                    child: TextField(
                      key: const ValueKey('delivery-order-id'),
                      controller: orderIdController,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: isArabic ? 'معرّف الأمر' : 'Order ID',
                        prefixIcon: const Icon(Icons.tag_outlined),
                      ),
                      style: textTheme.bodyMedium?.copyWith(
                        fontFamilyFallback: SalesFonts.numeric,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: fieldWidth,
                    child: TextField(
                      key: const ValueKey('delivery-date'),
                      controller: dateController,
                      decoration: InputDecoration(
                        labelText: isArabic ? 'تاريخ التسليم' : 'Delivery date',
                        prefixIcon: const Icon(Icons.calendar_today_outlined),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: fieldWidth,
                    child: _ContextValue(
                      label: isArabic ? 'رقم الأمر' : 'Order number',
                      value: order.orderNumber,
                    ),
                  ),
                  SizedBox(
                    width: fieldWidth,
                    child: _ContextValue(
                      label: isArabic ? 'العميل' : 'Customer',
                      value: order.customerName(isArabic),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ContextValue extends StatelessWidget {
  const _ContextValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: tokens.radii.controlRadius),
        enabledBorder: OutlineInputBorder(
          borderRadius: tokens.radii.controlRadius,
          borderSide: BorderSide(color: tokens.colors.borderControl),
        ),
      ),
      child: Text(value),
    );
  }
}

class _DeliveryLinesTable extends StatelessWidget {
  const _DeliveryLinesTable({
    required this.order,
    required this.controllers,
    required this.isArabic,
    required this.onQuantityChanged,
  });

  final DeliveryOrderData order;
  final Map<String, TextEditingController> controllers;
  final bool isArabic;
  final void Function(DeliveryLineData line, String value) onQuantityChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final table = DataTable(
      headingRowColor: WidgetStatePropertyAll(tokens.colors.bgSubtle),
      columnSpacing: tokens.spacing.medium,
      columns: [
        DataColumn(label: Text(isArabic ? 'الصنف' : 'Item')),
        DataColumn(
          label: Text(isArabic ? 'المطلوب' : 'Ordered'),
          numeric: true,
        ),
        DataColumn(
          label: Text(isArabic ? 'تم تسليمه' : 'Delivered'),
          numeric: true,
        ),
        DataColumn(
          label: Text(isArabic ? 'المتبقي' : 'Remaining'),
          numeric: true,
        ),
        DataColumn(label: Text(isArabic ? 'للتسليم الآن' : 'Deliver now')),
      ],
      rows: [
        for (final line in order.lines)
          DataRow(
            key: ValueKey('delivery-line-${line.sku}'),
            cells: [
              DataCell(
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 180),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(line.name(isArabic)),
                      Directionality(
                        textDirection: ui.TextDirection.ltr,
                        child: Text(
                          line.sku,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: tokens.colors.textSecondary,
                                fontFamilyFallback: SalesFonts.numeric,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              DataCell(_quantity(line.orderedQuantity)),
              DataCell(_quantity(line.deliveredQuantity)),
              DataCell(_quantity(line.remainingQuantity)),
              DataCell(
                SizedBox(
                  width: 120,
                  child: TextField(
                    key: ValueKey('delivery-qty-${line.sku}'),
                    controller: controllers[line.sku],
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,٠-٩٫]')),
                    ],
                    onChanged: (value) => onQuantityChanged(line, value),
                    decoration: InputDecoration(
                      labelText: isArabic ? 'الكمية' : 'Quantity',
                      errorText: line.isQuantityValid
                          ? null
                          : (isArabic
                                ? 'الحد الأقصى ${_formatQuantity(line.remainingQuantity)}'
                                : 'Maximum ${_formatQuantity(line.remainingQuantity)}'),
                      isDense: true,
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );

    return Container(
      decoration: BoxDecoration(
        color: tokens.colors.bgSurface,
        border: Border.all(color: tokens.colors.borderDefault),
        borderRadius: tokens.radii.controlRadius,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.all(tokens.spacing.medium),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    isArabic ? 'كميات بنود التسليم' : 'Delivery quantities',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  isArabic
                      ? '${order.lines.length} بنود'
                      : '${order.lines.length} lines',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: tokens.colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: tokens.colors.borderDefault),
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: table),
        ],
      ),
    );
  }

  Widget _quantity(DecimalMoney value) => Directionality(
    textDirection: ui.TextDirection.ltr,
    child: Text(_formatQuantity(value), textAlign: TextAlign.end),
  );
}
