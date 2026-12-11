import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/themes/design_tokens.dart';
import '../../../core/widgets/sales_confirm_dialog.dart';
import '../../../core/widgets/sales_notice_banner.dart';
import '../../../core/widgets/sales_status_badge.dart';

class DeliveryLineData {
  const DeliveryLineData({
    required this.sku,
    required this.nameEn,
    required this.nameAr,
    required this.orderedQuantity,
    required this.deliveredQuantity,
    this.deliverNowQuantity = 0,
  });

  final String sku;
  final String nameEn;
  final String nameAr;
  final int orderedQuantity;
  final int deliveredQuantity;
  final int deliverNowQuantity;

  int get remainingQuantity => orderedQuantity - deliveredQuantity;

  /// Zero leaves a line unselected; every selected quantity must fit in the
  /// remaining order quantity.
  bool get isQuantityValid =>
      deliverNowQuantity == 0 ||
      (deliverNowQuantity > 0 && deliverNowQuantity <= remainingQuantity);

  String name(bool isArabic) => isArabic ? nameAr : nameEn;

  DeliveryLineData copyWith({
    int? deliveredQuantity,
    int? deliverNowQuantity,
  }) {
    return DeliveryLineData(
      sku: sku,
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

  bool get hasSelectedQuantity =>
      lines.any((line) => line.deliverNowQuantity > 0);

  bool get allQuantitiesValid =>
      lines.every((line) => line.isQuantityValid);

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

  factory DeliveryOrderData.sample({String? id}) => DeliveryOrderData(
    id: id?.trim().isNotEmpty == true ? id!.trim() : 'order-00181',
    orderNumber: 'SO-2026-00181',
    customerNameEn: 'Al-Ufuq Industrial Supplies Est.',
    customerNameAr: 'مؤسسة الأفق للتوريدات الصناعية',
    isConfirmed: true,
    lines: const [
      DeliveryLineData(
        sku: 'SKU-1042',
        nameEn: 'Standard Industrial Controller',
        nameAr: 'وحدة تحكم صناعية قياسية',
        orderedQuantity: 10,
        deliveredQuantity: 6,
      ),
      DeliveryLineData(
        sku: 'SKU-3018',
        nameEn: 'Three-Phase Circuit Breaker',
        nameAr: 'قاطع كهربائي ثلاثي الطور',
        orderedQuantity: 20,
        deliveredQuantity: 12,
      ),
    ],
  );
}

class DeliveryRecordingScreen extends StatefulWidget {
  const DeliveryRecordingScreen({super.key, this.initialOrderId, this.order});

  /// Order ID supplied from `/deliveries/new?order_id=...`.
  final String? initialOrderId;
  final DeliveryOrderData? order;

  @override
  State<DeliveryRecordingScreen> createState() =>
      _DeliveryRecordingScreenState();
}

class _DeliveryRecordingScreenState extends State<DeliveryRecordingScreen> {
  late DeliveryOrderData _order;
  late final TextEditingController _orderIdController;
  late final TextEditingController _dateController;
  late Map<String, TextEditingController> _quantityControllers;
  String? _recordedDeliveryNumber;
  int _nextDeliveryNumber = 95;

  @override
  void initState() {
    super.initState();
    _initializeOrder();
    _orderIdController = TextEditingController(text: _order.id);
    _dateController = TextEditingController(text: '2026-12-10');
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
    _order =
        widget.order ?? DeliveryOrderData.sample(id: widget.initialOrderId);
    _quantityControllers = {
      for (final line in _order.lines)
        line.sku: TextEditingController(
          text: line.deliverNowQuantity.toString(),
        ),
    };
  }

  void _resetOrder() {
    for (final controller in _quantityControllers.values) {
      controller.dispose();
    }
    _initializeOrder();
    _orderIdController.text = _order.id;
    _recordedDeliveryNumber = null;
    setState(() {});
  }

  @override
  void dispose() {
    _orderIdController.dispose();
    _dateController.dispose();
    for (final controller in _quantityControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  bool get _isArabic =>
      Localizations.localeOf(context).languageCode == 'ar';

  void _updateQuantity(DeliveryLineData line, String value) {
    final quantity = int.tryParse(value.trim()) ?? 0;
    final updatedLines = [
      for (final current in _order.lines)
        if (current.sku == line.sku)
          current.copyWith(deliverNowQuantity: quantity)
        else
          current,
    ];
    setState(() {
      _order = _order.copyWith(lines: updatedLines);
      _recordedDeliveryNumber = null;
    });
  }

  Future<void> _recordDelivery() async {
    if (!_order.canSubmit) return;

    final isArabic = _isArabic;
    final selectedLines = _order.lines
        .where((line) => line.deliverNowQuantity > 0)
        .toList();
    final confirmed = await SalesConfirmDialog.show(
      context,
      title: isArabic ? 'تأكيد تسجيل التسليم النهائي' : 'Confirm final delivery',
      message: isArabic
          ? 'سيُسجّل هذا التسليم نهائيًا ولا يمكن تعديله أو التراجع عنه. هل تريد المتابعة؟'
          : 'This delivery will be recorded permanently and cannot be changed or undone. Continue?',
      confirmLabel: isArabic ? 'تسجيل التسليم نهائيًا' : 'Record delivery permanently',
      cancelLabel: isArabic ? 'عودة' : 'Go back',
      tone: SalesStatusTone.danger,
      details: Directionality(
        textDirection: ui.TextDirection.ltr,
        child: Text(
          '${_order.id} · ${selectedLines.length} ${isArabic ? 'بنود' : 'lines'}',
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ),
    );
    if (!confirmed || !mounted) return;

    final recordNumber =
        'DEL-2026-${_nextDeliveryNumber.toString().padLeft(5, '0')}';
    _nextDeliveryNumber++;
    setState(() {
      _order = _order.copyWith(
        lines: [
          for (final line in _order.lines)
            line.copyWith(
              deliveredQuantity:
                  line.deliveredQuantity + line.deliverNowQuantity,
              deliverNowQuantity: 0,
            ),
        ],
      );
      for (final controller in _quantityControllers.values) {
        controller.text = '0';
      }
      _recordedDeliveryNumber = recordNumber;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = _isArabic;
    final canSubmit = _order.canSubmit;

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
                                ?.copyWith(
                                  color: tokens.colors.textSecondary,
                                ),
                          ),
                        ],
                      ),
                      const SalesStatusBadge(
                        label: 'UI preview · no API calls',
                        tone: SalesStatusTone.info,
                        dense: true,
                      ),
                    ],
                  ),
                  SizedBox(height: tokens.spacing.medium),
                  if (_recordedDeliveryNumber != null) ...[
                    SalesNoticeBanner(
                      key: const ValueKey('delivery-recorded'),
                      message: isArabic
                          ? 'تم تسجيل التسليم $_recordedDeliveryNumber محليًا للمعاينة فقط.'
                          : 'Delivery $_recordedDeliveryNumber was recorded locally for this preview only.',
                      tone: SalesStatusTone.success,
                    ),
                    SizedBox(height: tokens.spacing.medium),
                  ],
                  _OrderContextCard(
                    order: _order,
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
                    order: _order,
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
                            label: Text(isArabic ? 'أوامر البيع' : 'Sales orders'),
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
                        onPressed: canSubmit ? _recordDelivery : null,
                        icon: const Icon(Icons.local_shipping_outlined),
                        label: Text(
                          isArabic ? 'تسجيل التسليم' : 'Record delivery',
                        ),
                      ),
                    ],
                  ),
                  if (!_order.isConfirmed) ...[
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
        border: OutlineInputBorder(
          borderRadius: tokens.radii.controlRadius,
        ),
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
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (value) => onQuantityChanged(line, value),
                    decoration: InputDecoration(
                      labelText: isArabic ? 'الكمية' : 'Quantity',
                      errorText: line.isQuantityValid
                          ? null
                          : (isArabic
                                ? 'الحد الأقصى ${line.remainingQuantity}'
                                : 'Maximum ${line.remainingQuantity}'),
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
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: table,
          ),
        ],
      ),
    );
  }

  Widget _quantity(int value) => Directionality(
    textDirection: ui.TextDirection.ltr,
    child: Text(value.toString(), textAlign: TextAlign.end),
  );
}
