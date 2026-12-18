import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_sector_frontend/core/themes/design_tokens.dart';

import '../../../application/core/application_core.dart';
import '../../../application/features/features.dart';
import '../../../application/models/models.dart';
import '../../../core/di/injection.dart';
import '../../../core/utils/decimal_money.dart';
import '../../../core/widgets/sales_status_badge.dart';
import '../../routes/app_routes.dart';

String _formatDeliveryQuantity(DecimalMoney quantity) {
  var value = quantity.toPlainString();
  if (value.contains('.')) {
    value = value.replaceFirst(RegExp(r'0+$'), '');
    value = value.replaceFirst(RegExp(r'\.$'), '');
  }
  return value;
}

class DeliveryHistoryScreen extends StatefulWidget {
  const DeliveryHistoryScreen({
    super.key,
    this.initialOrderId,
    this.initialQuery,
    this.controller,
  });

  final String? initialOrderId;
  final String? initialQuery;
  final FulfillmentController? controller;

  @override
  State<DeliveryHistoryScreen> createState() => _DeliveryHistoryScreenState();
}

class _DeliveryHistoryScreenState extends State<DeliveryHistoryScreen> {
  late final FulfillmentController _controller;
  late final bool _ownsController;
  late final TextEditingController _searchController;
  late final TextEditingController _orderIdController;
  Timer? _searchDebounce;
  String _searchQuery = '';
  String? _appliedOrderId;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? sl<FulfillmentController>();
    _ownsController = widget.controller == null;
    _searchController = TextEditingController(text: widget.initialQuery ?? '');
    _searchQuery = widget.initialQuery?.trim().toLowerCase() ?? '';
    _orderIdController = TextEditingController(
      text: widget.initialOrderId ?? '',
    );
    _appliedOrderId = _cleanOrderId(widget.initialOrderId);
    _controller.load(pageSize: 20, orderId: _appliedOrderId);
  }

  @override
  void didUpdateWidget(covariant DeliveryHistoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialOrderId != widget.initialOrderId) {
      _orderIdController.text = widget.initialOrderId ?? '';
      _appliedOrderId = _cleanOrderId(widget.initialOrderId);
      _controller.load(pageSize: 20, orderId: _appliedOrderId);
    }
    if (oldWidget.initialQuery != widget.initialQuery) {
      _searchDebounce?.cancel();
      _searchController.text = widget.initialQuery ?? '';
      _searchQuery = widget.initialQuery?.trim().toLowerCase() ?? '';
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _orderIdController.dispose();
    if (_ownsController) _controller.close();
    super.dispose();
  }

  String? _cleanOrderId(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  void _applyOrderFilter() {
    setState(() {
      _appliedOrderId = _cleanOrderId(_orderIdController.text);
    });
    _controller.load(pageSize: 20, orderId: _appliedOrderId);
  }

  void _scheduleSearch(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() => _searchQuery = value.trim().toLowerCase());
    });
  }

  void _resetFilters() {
    _searchDebounce?.cancel();
    _searchController.clear();
    _orderIdController.clear();
    setState(() {
      _searchQuery = '';
      _appliedOrderId = null;
    });
    _controller.load(pageSize: 20);
  }

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';

  @override
  Widget build(BuildContext context) {
    final isArabic = _isArabic;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  isArabic ? 'سجل التسليمات' : 'Delivery history',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              IconButton(
                key: const ValueKey('deliveries-refresh'),
                tooltip: isArabic ? 'تحديث' : 'Refresh',
                onPressed: () => _controller.refresh(),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 320,
                child: TextField(
                  key: const ValueKey('deliveries-search'),
                  controller: _searchController,
                  onChanged: _scheduleSearch,
                  decoration: InputDecoration(
                    labelText: isArabic
                        ? 'بحث برقم التسليم'
                        : 'Search delivery number',
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
              ),
              SizedBox(
                width: 320,
                child: TextField(
                  key: const ValueKey('deliveries-order-filter'),
                  controller: _orderIdController,
                  onSubmitted: (_) => _applyOrderFilter(),
                  decoration: InputDecoration(
                    labelText: isArabic ? 'معرّف أمر البيع' : 'Order ID',
                    prefixIcon: const Icon(Icons.filter_list),
                  ),
                ),
              ),
              FilledButton.tonal(
                key: const ValueKey('deliveries-apply-order-filter'),
                onPressed: _applyOrderFilter,
                child: Text(isArabic ? 'تصفية' : 'Apply filter'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: BlocBuilder<FulfillmentController, PagedState<DeliveryViewModel>>(
            bloc: _controller,
            builder: (context, state) {
              if (state is PagedLoadingFirstPage<DeliveryViewModel> ||
                  state is PagedInitial<DeliveryViewModel>) {
                return const Center(
                  child: CircularProgressIndicator(
                    key: ValueKey('deliveries-loading'),
                  ),
                );
              }
              if (state is PagedFailure<DeliveryViewModel> &&
                  state.previousData == null) {
                return _messageState(
                  title: isArabic
                      ? 'تعذر تحميل التسليمات'
                      : 'Could not load deliveries',
                  detail: state.error.message,
                  actionLabel: isArabic ? 'إعادة المحاولة' : 'Retry',
                  onAction: () =>
                      _controller.load(pageSize: 20, orderId: _appliedOrderId),
                  key: const ValueKey('deliveries-error'),
                );
              }

              final records = switch (state) {
                PagedSuccess<DeliveryViewModel>() => state.items,
                PagedLoadingNextPage<DeliveryViewModel>() => state.items,
                PagedFailure<DeliveryViewModel>() =>
                  state.previousData?.items ?? const <DeliveryViewModel>[],
                _ => const <DeliveryViewModel>[],
              };
              final filtered = _searchQuery.isEmpty
                  ? records
                  : records
                        .where(
                          (delivery) =>
                              (delivery.deliveryNumber ?? delivery.id ?? '')
                                  .toLowerCase()
                                  .contains(_searchQuery),
                        )
                        .toList(growable: false);

              if (filtered.isEmpty) {
                final hasFilters =
                    _searchQuery.isNotEmpty || _appliedOrderId != null;
                return _messageState(
                  title: hasFilters
                      ? (isArabic
                            ? 'لا توجد تسليمات مطابقة'
                            : 'No matching deliveries')
                      : (isArabic
                            ? 'لا توجد تسليمات بعد'
                            : 'No deliveries yet'),
                  detail: hasFilters
                      ? (isArabic
                            ? 'جرّب تغيير البحث أو أعد تعيين عوامل التصفية.'
                            : 'Try another search or reset the filters.')
                      : (isArabic
                            ? 'ستظهر التسليمات المسجلة هنا.'
                            : 'Recorded deliveries will appear here.'),
                  actionLabel: hasFilters
                      ? (isArabic
                            ? 'إعادة تعيين عوامل التصفية'
                            : 'Reset filters')
                      : null,
                  actionKey: hasFilters
                      ? const ValueKey('deliveries-reset-filters')
                      : null,
                  onAction: hasFilters ? _resetFilters : null,
                  key: ValueKey(
                    hasFilters ? 'deliveries-no-results' : 'deliveries-empty',
                  ),
                );
              }

              final canLoadMore = switch (state) {
                PagedSuccess<DeliveryViewModel>() =>
                  state.items.length < state.total,
                PagedFailure<DeliveryViewModel>() =>
                  state.previousData != null &&
                      state.previousData!.items.length <
                          state.previousData!.total,
                _ => false,
              };
              return ListView(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                children: [
                  if (state is PagedFailure<DeliveryViewModel>)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        children: [
                          Text(
                            state.error.message,
                            key: const ValueKey('deliveries-next-page-error'),
                          ),
                          if (state.previousData != null)
                            TextButton(
                              onPressed: _controller.loadNextPage,
                              child: Text(
                                isArabic ? 'إعادة المحاولة' : 'Retry',
                              ),
                            ),
                        ],
                      ),
                    ),
                  for (final delivery in filtered)
                    _DeliveryListCard(
                      delivery: delivery,
                      isArabic: isArabic,
                      onOpen: delivery.id == null
                          ? null
                          : () {
                              final query = <String, String>{
                                'order_id': ?_appliedOrderId,
                                if (_searchQuery.isNotEmpty)
                                  'q': _searchQuery,
                              };
                              final suffix = query.isEmpty
                                  ? ''
                                  : '?${Uri(queryParameters: query).query}';
                              context.go(
                                '${AppRoutes.deliveries}/${Uri.encodeComponent(delivery.id!)}$suffix',
                              );
                            },
                    ),
                  if (state is PagedSuccess<DeliveryViewModel>)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        isArabic
                            ? 'صفحة ${state.page} · حجم الصفحة ${state.pageSize} · الإجمالي ${state.total}'
                            : 'Page ${state.page} · Page size ${state.pageSize} · Total ${state.total}',
                        key: const ValueKey('deliveries-page-indicator'),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  if (state is PagedLoadingNextPage<DeliveryViewModel>)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (canLoadMore)
                    Center(
                      child: OutlinedButton(
                        key: const ValueKey('deliveries-load-more'),
                        onPressed: _controller.loadNextPage,
                        child: Text(isArabic ? 'تحميل المزيد' : 'Load more'),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _messageState({
    required String title,
    required String detail,
    required Key key,
    String? actionLabel,
    Key? actionKey,
    VoidCallback? onAction,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          key: key,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(detail, textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                key: actionKey,
                onPressed: onAction,
                child: Text(actionLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DeliveryListCard extends StatelessWidget {
  const _DeliveryListCard({
    required this.delivery,
    required this.isArabic,
    required this.onOpen,
  });

  final DeliveryViewModel delivery;
  final bool isArabic;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final displayNumber = delivery.deliveryNumber?.isNotEmpty == true
        ? delivery.deliveryNumber!
        : (delivery.id ?? '—');
    final status = delivery.status?.isNotEmpty == true
        ? delivery.status!
        : (isArabic ? 'غير محدد' : 'Unknown');
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        key: ValueKey('delivery-${delivery.id ?? displayNumber}'),
        title: Text(
          displayNumber,
          textDirection: TextDirection.ltr,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Wrap(
            spacing: 20,
            runSpacing: 8,
            children: [
              _DeliveryFact(
                label: isArabic ? 'أمر البيع' : 'Order ID',
                value: delivery.orderId,
                ltr: true,
              ),
              _DeliveryFact(
                label: isArabic ? 'التاريخ' : 'Delivered at',
                value: '—',
              ),
              _DeliveryFact(
                label: isArabic ? 'عدد السطور' : 'Lines',
                value: delivery.lines.length.toString(),
              ),
              SalesStatusBadge(
                label: status,
                tone: SalesStatusTone.info,
                dense: true,
              ),
            ],
          ),
        ),
        trailing: IconButton(
          key: ValueKey('delivery-open-${delivery.id ?? displayNumber}'),
          tooltip: isArabic ? 'عرض التفاصيل' : 'View details',
          onPressed: onOpen,
          icon: const Icon(Icons.open_in_new),
        ),
        onTap: onOpen,
      ),
    );
  }
}

class _DeliveryFact extends StatelessWidget {
  const _DeliveryFact({
    required this.label,
    required this.value,
    this.ltr = false,
  });

  final String label;
  final String value;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label: ',
            style: Theme.of(context).textTheme.labelMedium,
          ),
          TextSpan(text: value, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
      textDirection: ltr ? TextDirection.ltr : null,
    );
  }
}

class DeliveryDetailScreen extends StatefulWidget {
  const DeliveryDetailScreen({
    super.key,
    required this.deliveryId,
    this.initialOrderId,
    this.initialQuery,
    this.controller,
  });

  final String deliveryId;
  final String? initialOrderId;
  final String? initialQuery;
  final FulfillmentController? controller;

  @override
  State<DeliveryDetailScreen> createState() => _DeliveryDetailScreenState();
}

class _DeliveryDetailScreenState extends State<DeliveryDetailScreen> {
  late final FulfillmentController _controller;
  late final bool _ownsController;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? sl<FulfillmentController>();
    _ownsController = widget.controller == null;
    _load();
  }

  Future<void> _load() async {
    await _controller.get(widget.deliveryId);
    if (mounted) setState(() => _loading = false);
  }

  @override
  void didUpdateWidget(covariant DeliveryDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.deliveryId != widget.deliveryId) {
      setState(() {
        _loading = true;
        _controller.detailState = const AsyncInitial<DeliveryViewModel>();
      });
      _load();
    }
  }

  @override
  void dispose() {
    if (_ownsController) _controller.close();
    super.dispose();
  }

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';

  @override
  Widget build(BuildContext context) {
    final isArabic = _isArabic;
    final state = _controller.detailState;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 8,
            children: [
              Text(
                isArabic ? 'تفاصيل التسليم' : 'Delivery details',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              OutlinedButton.icon(
                key: const ValueKey('delivery-detail-back'),
                onPressed: () {
                  final order = widget.initialOrderId?.trim();
                  final search = widget.initialQuery?.trim();
                  final queryParameters = <String, String>{
                    if (order != null && order.isNotEmpty) 'order_id': order,
                    if (search != null && search.isNotEmpty) 'q': search,
                  };
                  final suffix = queryParameters.isEmpty
                      ? ''
                      : '?${Uri(queryParameters: queryParameters).query}';
                  context.go('${AppRoutes.deliveries}$suffix');
                },
                icon: const Icon(Icons.arrow_back),
                label: Text(isArabic ? 'سجل التسليمات' : 'Delivery history'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(
                      key: ValueKey('delivery-detail-loading'),
                    ),
                  )
                : switch (state) {
                    AsyncSuccess<DeliveryViewModel>() => _buildDetails(
                      context,
                      state.data,
                      isArabic,
                    ),
                    AsyncFailure<DeliveryViewModel>() => Center(
                      child: Column(
                        key: const ValueKey('delivery-detail-error'),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isArabic
                                ? 'تعذر تحميل تفاصيل التسليم'
                                : 'Could not load delivery details',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(state.error.message),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            key: const ValueKey('delivery-detail-retry'),
                            onPressed: () {
                              setState(() => _loading = true);
                              _load();
                            },
                            child: Text(isArabic ? 'إعادة المحاولة' : 'Retry'),
                          ),
                        ],
                      ),
                    ),
                    _ => const SizedBox.shrink(),
                  },
          ),
        ],
      ),
    );
  }

  Widget _buildDetails(
    BuildContext context,
    DeliveryViewModel delivery,
    bool isArabic,
  ) {
    final displayNumber = delivery.deliveryNumber?.isNotEmpty == true
        ? delivery.deliveryNumber!
        : (delivery.id ?? '—');
    final status = delivery.status?.isNotEmpty == true
        ? delivery.status!
        : (isArabic ? 'غير محدد' : 'Unknown');
    return ListView(
      key: const ValueKey('delivery-detail-content'),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Wrap(
              spacing: 32,
              runSpacing: 16,
              children: [
                _DeliveryFact(
                  label: isArabic ? 'رقم التسليم' : 'Delivery number',
                  value: displayNumber,
                  ltr: true,
                ),
                _DeliveryFact(
                  label: isArabic ? 'أمر البيع' : 'Order ID',
                  value: delivery.orderId,
                  ltr: true,
                ),
                _DeliveryFact(
                  label: isArabic ? 'التاريخ' : 'Delivered at',
                  value: '—',
                ),
                _DeliveryFact(
                  label: isArabic ? 'عدد السطور' : 'Lines',
                  value: delivery.lines.length.toString(),
                ),
                SalesStatusBadge(label: status, tone: SalesStatusTone.info),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          isArabic ? 'سطور التسليم' : 'Delivery lines',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (delivery.lines.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              isArabic ? 'لا توجد سطور' : 'No delivery lines',
              key: const ValueKey('delivery-detail-no-lines'),
            ),
          )
        else
          for (var index = 0; index < delivery.lines.length; index++)
            Card(
              key: ValueKey('delivery-line-$index'),
              child: ListTile(
                title: Text(
                  delivery.lines[index].orderLineId,
                  textDirection: TextDirection.ltr,
                ),
                subtitle: Text(isArabic ? 'الكمية' : 'Quantity'),
                trailing: Text(
                  _formatDeliveryQuantity(delivery.lines[index].quantity),
                  key: ValueKey('delivery-line-quantity-$index'),
                  textDirection: TextDirection.ltr,
                ),
              ),
            ),
      ],
    );
  }
}
