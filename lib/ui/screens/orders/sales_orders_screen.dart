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
import '../pricing/pricing_draft_context.dart';

typedef SalesOrderApprovalHandler =
    void Function(SalesOrderData order, SalesOrderApprovalData approval);
typedef SalesOrderActionHandler = void Function(SalesOrderData order);

class SalesOrdersScreen extends StatefulWidget {
  const SalesOrdersScreen({
    super.key,
    this.initialOrderId,
    this.initialCustomerId,
    this.initialDraft,
    this.order,
    this.currentUserId = '',
    this.controller,
    this.onApprove,
    this.onConfirm,
    this.onCancel,
  });

  /// Optional `order_id` query parameter to select an order when routing here.
  final String? initialOrderId;

  /// Optional `customer_id` query parameter used as context/prefill.
  final String? initialCustomerId;

  /// Optional in-memory pricing draft passed via router extra.
  final PricingDraftContext? initialDraft;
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

  late final TextEditingController _searchController;
  int _pageSize = 20;
  String? _statusFilter;
  String _searchQuery = '';
  bool _loadingRequestedOrder = false;
  bool _initialOrderMissing = false;
  String? _initialOrderError;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? sl<OrdersController>();
    _searchController = TextEditingController();
    if (widget.order == null) {
      _loadOrderPage();
      _loadRequestedOrder(widget.initialOrderId);
    }
  }

  @override
  void didUpdateWidget(covariant SalesOrdersScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.order != widget.order ||
        oldWidget.initialOrderId != widget.initialOrderId) {
      _order = widget.order;
      _actionFeedback = null;
      _actionSucceeded = null;
      _initialOrderMissing = false;
      _initialOrderError = null;
      if (widget.order == null) {
        _loadOrderPage();
        _loadRequestedOrder(widget.initialOrderId);
      }
    }
  }

  Future<void> _loadRequestedOrder(String? value) async {
    final requestedId = value?.trim();
    if (requestedId == null || requestedId.isEmpty) {
      setState(() {
        _loadingRequestedOrder = false;
        _initialOrderMissing = false;
        _initialOrderError = null;
      });
      return;
    }

    setState(() {
      _loadingRequestedOrder = true;
      _initialOrderMissing = false;
      _initialOrderError = null;
      _order = null;
    });
    await _controller.get(requestedId);
    if (!mounted) return;
    final detail = _controller.detailState;
    setState(() {
      _loadingRequestedOrder = false;
      if (detail is AsyncSuccess<SalesOrderViewModel> &&
          detail.data.id.toLowerCase() == requestedId.toLowerCase()) {
        _order = _fromViewModel(detail.data);
      } else if (detail is AsyncFailure<SalesOrderViewModel> &&
          detail.error.statusCode == 404) {
        _initialOrderMissing = true;
      } else if (detail is AsyncFailure<SalesOrderViewModel>) {
        _initialOrderError = _formatError(detail.error);
      } else {
        _initialOrderMissing = true;
      }
    });
  }

  void _loadOrderPage() {
    _controller.load(page: 1, pageSize: _pageSize, status: _statusFilter);
  }

  void _selectOrder(SalesOrderViewModel order) {
    if (GoRouter.maybeOf(context) != null) {
      final customerId = widget.initialCustomerId?.trim();
      context.go(
        Uri(
          path: '/orders',
          queryParameters: {
            'order_id': order.id,
            if (customerId != null && customerId.isNotEmpty)
              'customer_id': customerId,
          },
        ).toString(),
      );
      return;
    }
    setState(() {
      _order = _fromViewModel(order);
      _initialOrderMissing = false;
      _initialOrderError = null;
    });
  }

  List<SalesOrderViewModel> _visibleOrders(
    PagedState<SalesOrderViewModel> state,
  ) {
    final items = switch (state) {
      PagedSuccess<SalesOrderViewModel>() => state.items,
      PagedLoadingNextPage<SalesOrderViewModel>() => state.items,
      PagedFailure<SalesOrderViewModel>(:final previousData) =>
        previousData?.items ?? const <SalesOrderViewModel>[],
      _ => const <SalesOrderViewModel>[],
    };
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return items;
    return items
        .where(
          (item) =>
              item.orderNumber.toLowerCase().contains(query) ||
              item.id.toLowerCase().contains(query),
        )
        .toList(growable: false);
  }

  @override
  void dispose() {
    _searchController.dispose();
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
    final draft = widget.initialDraft;
    final initialCustomerId = (widget.initialCustomerId ?? draft?.customerId)
        ?.trim();
    final initialLines = draft?.lines ?? const <PricingDraftLine>[];
    final input = await showDialog<SalesOrderViewModel>(
      context: context,
      builder: (dialogContext) => _CreateOrderDialog(
        initialCustomerId:
            (initialCustomerId == null || initialCustomerId.isEmpty)
            ? null
            : initialCustomerId,
        initialCurrency: draft?.currency,
        initialLines: initialLines,
        pricingResult: draft?.result,
      ),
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
        final requestedId = widget.initialOrderId?.trim();
        SalesOrderData? order = _order;
        if (order == null &&
            (requestedId == null || requestedId.isEmpty) &&
            state is PagedSuccess<SalesOrderViewModel>) {
          final items = state.items;
          final selected = items.isEmpty ? null : items.first;
          if (selected != null) order = _fromViewModel(selected);
        }

        if (_initialOrderMissing &&
            requestedId != null &&
            requestedId.isNotEmpty) {
          return SafeArea(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(tokens.spacing.large),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(tokens.spacing.medium),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SalesNoticeBanner(
                            title: isArabic
                                ? 'أمر البيع غير موجود'
                                : 'Sales order not found',
                            message: isArabic
                                ? 'لم يتم العثور على أمر البيع المطلوب.\nالمعرّف: $requestedId'
                                : 'The requested sales order was not found.\nID: $requestedId',
                            tone: SalesStatusTone.warning,
                          ),
                          SizedBox(height: tokens.spacing.medium),
                          Wrap(
                            spacing: tokens.spacing.small,
                            runSpacing: tokens.spacing.small,
                            children: [
                              FilledButton.icon(
                                key: const ValueKey(
                                  'orders-clear-missing-filter',
                                ),
                                onPressed: () {
                                  setState(() {
                                    _initialOrderMissing = false;
                                    _order = null;
                                  });
                                  if (GoRouter.maybeOf(context) != null) {
                                    final customerId = widget.initialCustomerId
                                        ?.trim();
                                    context.go(
                                      Uri(
                                        path: '/orders',
                                        queryParameters: {
                                          if (customerId != null &&
                                              customerId.isNotEmpty)
                                            'customer_id': customerId,
                                        },
                                      ).toString(),
                                    );
                                  } else {
                                    _loadOrderPage();
                                  }
                                },
                                icon: const Icon(Icons.list_alt_outlined),
                                label: Text(
                                  isArabic
                                      ? 'عرض قائمة الأوامر'
                                      : 'Back to orders list',
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: () {
                                  _loadRequestedOrder(widget.initialOrderId);
                                },
                                icon: const Icon(Icons.refresh),
                                label: Text(
                                  isArabic ? 'إعادة التحميل' : 'Reload',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        if (_initialOrderError != null &&
            requestedId != null &&
            requestedId.isNotEmpty) {
          return SafeArea(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(tokens.spacing.large),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SalesNoticeBanner(
                      title: isArabic
                          ? 'تعذر تحميل أمر البيع'
                          : 'Unable to load sales order',
                      message: _initialOrderError!,
                      tone: SalesStatusTone.danger,
                    ),
                    SizedBox(height: tokens.spacing.medium),
                    OutlinedButton(
                      key: const ValueKey('orders-retry-requested-order'),
                      onPressed: () =>
                          _loadRequestedOrder(widget.initialOrderId),
                      child: Text(isArabic ? 'إعادة المحاولة' : 'Retry'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (_loadingRequestedOrder) {
          return const SafeArea(
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (order == null) {
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.all(tokens.spacing.medium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ScreenHeading(
                    isArabic: isArabic,
                    onCreate: _createOrder,
                  ),
                  SizedBox(height: tokens.spacing.medium),
                  Expanded(
                    child: SingleChildScrollView(
                      child: _buildOrdersBrowser(state, '', isArabic),
                    ),
                  ),
                ],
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
                        if (widget.order == null)
                          _buildOrdersBrowser(
                            state,
                            displayOrder.id,
                            isArabic,
                          ),
                        if (widget.order == null)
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

  Widget _buildOrdersBrowser(
    PagedState<SalesOrderViewModel> state,
    String selectedId,
    bool isArabic,
  ) {
    final tokens = SalesThemeTokens.of(context);
    final visible = _visibleOrders(state);
    final pageInfo = switch (state) {
      PagedSuccess<SalesOrderViewModel>() => (
        page: state.page,
        pageSize: state.pageSize,
        total: state.total,
      ),
      PagedLoadingNextPage<SalesOrderViewModel>() => (
        page: state.page,
        pageSize: state.pageSize,
        total: state.total,
      ),
      PagedFailure<SalesOrderViewModel>(:final previousData)
        when previousData != null =>
        (
          page: previousData.page,
          pageSize: previousData.pageSize,
          total: previousData.total,
        ),
      _ => null,
    };
    final hasFilters = _searchQuery.trim().isNotEmpty || _statusFilter != null;
    final isLoading = state is PagedLoadingNextPage<SalesOrderViewModel>;
    final totalPages = pageInfo == null || pageInfo.total == 0
        ? 1
        : ((pageInfo.total - 1) ~/ pageInfo.pageSize) + 1;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isArabic ? 'أوامر البيع' : 'Sales orders',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: tokens.spacing.small),
            Wrap(
              spacing: tokens.spacing.small,
              runSpacing: tokens.spacing.small,
              children: [
                SizedBox(
                  width: 320,
                  child: TextField(
                    key: const ValueKey('orders-search'),
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                        if (_order != null &&
                            !value.isEmpty &&
                            !_order!.orderNumber.toLowerCase().contains(
                              value.trim().toLowerCase(),
                            ) &&
                            !_order!.id.toLowerCase().contains(
                              value.trim().toLowerCase(),
                            )) {
                          _order = null;
                        }
                      });
                    },
                    decoration: InputDecoration(
                      labelText: isArabic
                          ? 'بحث في الصفحة الحالية (رقم الأمر)'
                          : 'Search current page (order number)',
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                ),
                SizedBox(
                  width: 220,
                  child: DropdownButtonFormField<String>(
                    initialValue: _statusFilter ?? '',
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: isArabic ? 'الحالة' : 'Status',
                    ),
                    items: [
                      DropdownMenuItem(
                        value: '',
                        child: Text(isArabic ? 'كل الحالات' : 'All statuses'),
                      ),
                      for (final status in const [
                        'pending',
                        'confirmed',
                        'cancelled',
                      ])
                        DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _statusFilter = value == null || value.isEmpty
                            ? null
                            : value;
                        _order = null;
                      });
                      _loadOrderPage();
                    },
                  ),
                ),
                if (hasFilters)
                  TextButton(
                    key: const ValueKey('orders-reset-filters'),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _searchQuery = '';
                        _statusFilter = null;
                        _order = null;
                      });
                      _loadOrderPage();
                    },
                    child: Text(isArabic ? 'إعادة تعيين' : 'Reset filters'),
                  ),
              ],
            ),
            if (state is PagedFailure<SalesOrderViewModel> &&
                state.previousData != null)
              Padding(
                padding: EdgeInsets.only(top: tokens.spacing.small),
                child: SalesNoticeBanner(
                  title: isArabic
                      ? 'تعذر تحديث القائمة'
                      : 'Could not refresh orders',
                  message: _formatError(state.error),
                  tone: SalesStatusTone.danger,
                ),
              ),
            if (state is PagedLoadingFirstPage<SalesOrderViewModel>)
              const LinearProgressIndicator(
                key: ValueKey('orders-loading'),
              ),
            if (state is PagedFailure<SalesOrderViewModel> &&
                state.previousData == null)
              Padding(
                padding: EdgeInsets.only(top: tokens.spacing.small),
                child: SalesNoticeBanner(
                  title: isArabic
                      ? 'تعذر تحميل أوامر البيع'
                      : 'Unable to load sales orders',
                  message: _formatError(state.error),
                  tone: SalesStatusTone.danger,
                  action: TextButton(
                    key: const ValueKey('orders-retry-list'),
                    onPressed: _loadOrderPage,
                    child: Text(isArabic ? 'إعادة المحاولة' : 'Retry'),
                  ),
                ),
              ),
            if (visible.isEmpty)
              Padding(
                padding: EdgeInsets.all(tokens.spacing.medium),
                child: Text(
                  hasFilters
                      ? (isArabic
                            ? 'لا توجد أوامر مطابقة في الصفحة الحالية.'
                            : 'No orders match on the current page.')
                      : (isArabic
                            ? 'لا توجد أوامر بيع.'
                            : 'No sales orders.'),
                  key: ValueKey(
                    hasFilters ? 'orders-no-results' : 'orders-empty',
                  ),
                ),
              )
            else
              for (final item in visible)
                ListTile(
                  key: ValueKey('orders-list-${item.id}'),
                  selected: item.id == selectedId,
                  title: Text(
                    item.orderNumber.isEmpty ? item.id : item.orderNumber,
                    textDirection: ui.TextDirection.ltr,
                  ),
                  subtitle: Text('${item.customerId} · ${item.orderStatus}'),
                  onTap: () => _selectOrder(item),
                ),
            if (pageInfo != null)
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: tokens.spacing.small,
                runSpacing: tokens.spacing.small,
                children: [
                  Text(
                    isArabic
                        ? 'صفحة ${pageInfo.page} من $totalPages · الإجمالي ${pageInfo.total}'
                        : 'Page ${pageInfo.page} of $totalPages · Total ${pageInfo.total}',
                    key: const ValueKey('orders-page-indicator'),
                  ),
                  OutlinedButton(
                    key: const ValueKey('orders-previous-page'),
                    onPressed: pageInfo.page > 1 && !isLoading
                        ? _controller.loadPreviousPage
                        : null,
                    child: Text(isArabic ? 'السابق' : 'Previous'),
                  ),
                  OutlinedButton(
                    key: const ValueKey('orders-next-page'),
                    onPressed: pageInfo.page < totalPages && !isLoading
                        ? _controller.loadNextPage
                        : null,
                    child: Text(isArabic ? 'التالي' : 'Next'),
                  ),
                ],
              ),
          ],
        ),
      ),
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
  const _CreateOrderDialog({
    this.initialCustomerId,
    this.initialCurrency,
    this.initialLines = const [],
    this.pricingResult,
  });

  final String? initialCustomerId;
  final String? initialCurrency;
  final List<PricingDraftLine> initialLines;
  final PricingBreakdownViewModel? pricingResult;

  @override
  State<_CreateOrderDialog> createState() => _CreateOrderDialogState();
}

class _CreateOrderDialogState extends State<_CreateOrderDialog> {
  late final TextEditingController _customerId;
  late final TextEditingController _productId;
  late final TextEditingController _quantity;
  late final TextEditingController _unitPrice;
  late final TextEditingController _currency;

  @override
  void initState() {
    super.initState();
    final currency = (widget.initialCurrency ?? 'YER').trim().toUpperCase();
    final places = CurrencyPlaces.placesFor(
      currency.isEmpty ? 'YER' : currency,
    );
    _customerId = TextEditingController(
      text: widget.initialCustomerId ?? '',
    );
    final firstLine = widget.initialLines.isEmpty
        ? null
        : widget.initialLines.first;
    _productId = TextEditingController(
      text: firstLine?.productId ?? '',
    );
    _quantity = TextEditingController(
      text: (firstLine?.quantity ?? DecimalMoney.parse('1', places: places))
          .toPlainString(),
    );
    _unitPrice = TextEditingController(
      text:
          (firstLine?.unitPrice ?? DecimalMoney.zero(places: places))
              .toPlainString(),
    );
    _currency = TextEditingController(
      text: currency.isEmpty ? 'YER' : currency,
    );
  }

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
              if (widget.initialLines.length > 1)
                for (final line in widget.initialLines.skip(1))
                  ListTile(
                    dense: true,
                    title: Text(line.name.isEmpty ? line.productId : line.name),
                    subtitle: Text(
                      '${line.quantity.toPlainString()} × ${line.unitPrice.toPlainString()} ${_currency.text}',
                    ),
                    trailing: Text(
                      '${line.lineDiscountPct.toPlainString()}% / ${line.taxRate.toPlainString()}%',
                    ),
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
            final pricingResult = widget.pricingResult;
            var resultMatchesDraft =
                pricingResult != null &&
                widget.initialLines.isNotEmpty &&
                pricingResult.lines.length == widget.initialLines.length;
            if (resultMatchesDraft) {
              final pricedResult = pricingResult;
              for (var index = 0; index < widget.initialLines.length; index++) {
                final draftLine = widget.initialLines[index];
                final pricedLine = pricedResult.lines[index];
                final lineProductId = index == 0
                    ? _productId.text.trim()
                    : draftLine.productId;
                final lineQuantity = index == 0 ? quantity : draftLine.quantity;
                final linePrice = index == 0
                    ? unitPrice
                    : draftLine.unitPrice;
                if (pricedLine.productId != lineProductId ||
                    pricedLine.quantity != lineQuantity ||
                    pricedLine.unitPrice != linePrice) {
                  resultMatchesDraft = false;
                  break;
                }
              }
            }
            final line = OrderLineViewModel(
              productId: _productId.text.trim(),
              orderedQuantity: quantity,
              deliveredQuantity: DecimalMoney.zero(places: places),
              invoicedQuantity: DecimalMoney.zero(places: places),
              unitPrice: unitPrice,
              lineDiscountPct: widget.initialLines.isEmpty
                  ? DecimalMoney.zero(places: places)
                  : widget.initialLines.first.lineDiscountPct,
              taxRate: widget.initialLines.isEmpty
                  ? DecimalMoney.zero(places: places)
                  : widget.initialLines.first.taxRate,
              netAmount: resultMatchesDraft
                  ? pricingResult!.lines.first.net.roundToPlaces(places)
                  : netAmount,
            );
            final lines = <OrderLineViewModel>[line];
            for (var index = 1; index < widget.initialLines.length; index++) {
              final draftLine = widget.initialLines[index];
              final pricedLine = resultMatchesDraft
                  ? pricingResult!.lines[index]
                  : null;
              lines.add(
                OrderLineViewModel(
                  productId: draftLine.productId,
                  orderedQuantity: draftLine.quantity,
                  deliveredQuantity: DecimalMoney.zero(places: places),
                  invoicedQuantity: DecimalMoney.zero(places: places),
                  unitPrice: draftLine.unitPrice,
                  lineDiscountPct: draftLine.lineDiscountPct,
                  taxRate: draftLine.taxRate,
                  netAmount:
                      pricedLine?.net.roundToPlaces(places) ??
                      draftLine.quantity
                          .multiply(draftLine.unitPrice)
                          .roundToPlaces(places),
                ),
              );
            }
            final subtotal = resultMatchesDraft
                ? pricingResult!.subtotal.roundToPlaces(places)
                :
                lines.fold(
                  DecimalMoney.zero(places: places),
                  (total, item) => total + item.netAmount,
                );
            final discountTotal = resultMatchesDraft
                ? (pricingResult!.lineDiscountTotal +
                      pricingResult.documentDiscountTotal)
                    .roundToPlaces(places)
                : DecimalMoney.zero(places: places);
            final taxTotal = resultMatchesDraft
                ? pricingResult!.taxTotal.roundToPlaces(places)
                : DecimalMoney.zero(places: places);
            final total = resultMatchesDraft
                ? pricingResult!.total.roundToPlaces(places)
                : (subtotal - discountTotal + taxTotal).roundToPlaces(places);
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
                subtotal: subtotal,
                discountTotal: discountTotal,
                taxTotal: taxTotal,
                total: total,
                lines: lines,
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
