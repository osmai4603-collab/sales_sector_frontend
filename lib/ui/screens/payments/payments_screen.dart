import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_api/sales_api.dart' hide PaymentType;
import 'package:sales_api/sales_api.dart' as api;

import '../../../core/themes/design_tokens.dart';
import '../../../core/utils/currency_places.dart';
import '../../../core/utils/decimal_money.dart';
import '../../../core/di/injection.dart';
import '../../../core/widgets/sales_action_button.dart';
import '../../../core/widgets/sales_notice_banner.dart';
import '../../../core/widgets/sales_numeric_text.dart';
import '../../../core/widgets/sales_status_badge.dart';
import '../../../core/widgets/sales_monetary_field.dart';
import '../../../application/core/application_core.dart';
import '../../../application/features/customers/customers_controller.dart';
import '../../../application/features/features.dart';
import '../../../application/mappers/mappers.dart';
import '../../../application/models/models.dart';
import '../../widgets/dirty_form_guard.dart';
import 'payment_form_card.dart';
import 'refund_panel.dart';

class PaymentRecord {
  const PaymentRecord({
    this.id = '',
    required this.reference,
    required this.customerName,
    this.customerId = '',
    required this.type,
    required this.amount,
    required this.refundableBalance,
    this.unallocatedBalance,
    required this.currency,
    required this.receivedAt,
    required this.idempotencyKey,
    this.refunds = const [],
  });

  final String id;
  final String reference;
  final String customerName;
  final String customerId;
  final PaymentType type;
  final DecimalMoney amount;
  final DecimalMoney refundableBalance;
  final DecimalMoney? unallocatedBalance;
  final String currency;
  final DateTime receivedAt;
  final String idempotencyKey;
  final List<PaymentRefund> refunds;

  DecimalMoney get allocationAvailableBalance =>
      unallocatedBalance ?? refundableBalance;

  PaymentRecord copyWith({
    DecimalMoney? refundableBalance,
    DecimalMoney? unallocatedBalance,
    List<PaymentRefund>? refunds,
  }) => PaymentRecord(
    id: id,
    reference: reference,
    customerName: customerName,
    customerId: customerId,
    type: type,
    amount: amount,
    refundableBalance: refundableBalance ?? this.refundableBalance,
    unallocatedBalance: unallocatedBalance ?? this.unallocatedBalance,
    currency: currency,
    receivedAt: receivedAt,
    idempotencyKey: idempotencyKey,
    refunds: refunds ?? this.refunds,
  );
}

class PaymentRefund {
  const PaymentRefund({required this.amount, required this.reason});

  final DecimalMoney amount;
  final String reason;
}

enum _PaymentsTab { record, allocate, refund }

bool _isUuid(String value) => RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
).hasMatch(value);

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({
    super.key,
    this.initialPayments,
    this.canModifySales = true,
    this.dirtyFormGuard,
    this.paymentsController,
    this.customersController,
  });

  final List<PaymentRecord>? initialPayments;
  final bool canModifySales;
  final DirtyFormGuard? dirtyFormGuard;
  final PaymentsController? paymentsController;
  final CustomersController? customersController;

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  late List<PaymentRecord> _payments;
  late String? _selectedPaymentReference;
  late final DirtyFormGuard _dirtyFormGuard;
  late final bool _ownsDirtyFormGuard;
  PaymentsController? _controller;
  bool _ownsController = false;
  CustomersController? _customersController;
  bool _ownsCustomersController = false;
  _PaymentsTab _activeTab = _PaymentsTab.record;
  bool _isSubmitting = false;

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';

  PaymentRecord? get _selectedPayment {
    for (final payment in _payments) {
      if (payment.reference == _selectedPaymentReference) return payment;
    }
    return null;
  }

  List<CustomerViewModel> get _currentCustomers {
    final state = _customersController?.state;
    return switch (state) {
      PagedSuccess<CustomerViewModel>(:final items) => items,
      PagedLoadingNextPage<CustomerViewModel>(:final items) => items,
      PagedRefreshing<CustomerViewModel>(:final items) => items,
      PagedFailure<CustomerViewModel>(previousData: final previous)
          when previous is PagedSuccess<CustomerViewModel> =>
        previous.items,
      _ => const <CustomerViewModel>[],
    };
  }

  @override
  void initState() {
    super.initState();
    _ownsDirtyFormGuard = widget.dirtyFormGuard == null;
    _dirtyFormGuard = widget.dirtyFormGuard ?? DirtyFormGuard();
    _ownsController =
        widget.initialPayments == null && widget.paymentsController == null;
    _controller =
        widget.paymentsController ??
        (widget.initialPayments == null ? sl<PaymentsController>() : null);
    _ownsCustomersController =
        widget.customersController == null && widget.initialPayments == null;
    _customersController =
        widget.customersController ??
        (widget.initialPayments == null ? sl<CustomersController>() : null);
    _payments = List.of(widget.initialPayments ?? const []);
    _selectedPaymentReference = _payments.isEmpty
        ? null
        : _payments.first.reference;
    if (widget.initialPayments == null) _controller?.load();
    if (widget.initialPayments == null) {
      _customersController?.load(pageSize: 100);
    }
  }

  @override
  void dispose() {
    _dirtyFormGuard.markDirty(false);
    if (_ownsDirtyFormGuard) _dirtyFormGuard.dispose();
    if (_ownsController) _controller?.close();
    if (_ownsCustomersController) _customersController?.close();
    super.dispose();
  }

  void _setDirty(bool dirty) {
    _dirtyFormGuard.markDirty(dirty);
    if (mounted) setState(() {});
  }

  Future<String?> _recordPayment(
    PaymentType type,
    CustomerViewModel customer,
    DecimalMoney amount,
    String idempotencyKey,
  ) async {
    if (!widget.canModifySales) {
      return _isArabic
          ? 'ليست لديك صلاحية تسجيل المدفوعات.'
          : 'You are not authorized to record payments.';
    }
    if (_controller == null) {
      return _isArabic
          ? 'تعذر تسجيل الدفعة: موصل المدفوعات غير متاح.'
          : 'Payment not recorded: payments controller is unavailable.';
    }
    if (_isSubmitting) {
      return _isArabic
          ? 'تم إرسال العملية بالفعل. تحقق من سجل المدفوعات قبل إعادة المحاولة.'
          : 'This operation is already being sent. Check the payment history before retrying.';
    }
    setState(() => _isSubmitting = true);
    final input = PaymentViewModel(
      id: '',
      customerId: customer.id,
      paymentType: type == PaymentType.advance
          ? api.PaymentType.advance
          : api.PaymentType.payment,
      amount: amount,
      currency: customer.defaultCurrency.trim().toUpperCase(),
      idempotencyKey: idempotencyKey,
      allocations: const [],
    );
    final context = RequestContext(idempotencyKey: idempotencyKey);
    final result = type == PaymentType.advance
        ? await _controller!.recordAdvance(input, context: context)
        : await _controller!.record(input, context: context);
    if (!mounted) return null;
    setState(() => _isSubmitting = false);
    if (result is CommandSuccess<PaymentViewModel>) {
      final places = CurrencyPlaces.placesFor(result.result.currency);
      final returnedCustomerId = result.result.customerId;
      var returnedCustomerName = returnedCustomerId;
      for (final loadedCustomer in _currentCustomers) {
        if (loadedCustomer.id == returnedCustomerId) {
          returnedCustomerName = loadedCustomer.name;
          break;
        }
      }
      if (returnedCustomerId == customer.id) {
        returnedCustomerName = customer.name;
      }
      final record = PaymentRecord(
        id: result.result.id,
        reference: result.result.id.isNotEmpty
            ? result.result.id
            : 'PAY-${DateTime.now().millisecondsSinceEpoch}',
        customerName: returnedCustomerName,
        customerId: returnedCustomerId,
        type: type,
        amount: result.result.amount.roundToPlaces(places),
        refundableBalance: result.result.amount.roundToPlaces(places),
        currency: result.result.currency,
        receivedAt: DateTime.now(),
        idempotencyKey: idempotencyKey,
      );
      setState(() {
        _payments = [record, ..._payments];
        _selectedPaymentReference = record.reference;
      });
      return null;
    }
    if (result is CommandFailure<PaymentViewModel>) {
      return _formatPaymentError(result.error);
    }
    return _isArabic
        ? 'تعذر تأكيد تسجيل الدفعة. تحقق من سجل المدفوعات قبل إعادة المحاولة.'
        : 'Payment recording was not confirmed. Verify the payment history before retrying.';
  }

  Future<String?> _issueRefund(DecimalMoney amount, String reason) async {
    final selected = _selectedPayment;
    if (selected == null) {
      return _isArabic
          ? 'اختر دفعة قبل إصدار الاسترداد.'
          : 'Select a payment before issuing a refund.';
    }
    final exceedsBalance =
        !(amount < selected.refundableBalance) &&
        amount != selected.refundableBalance;
    if (!widget.canModifySales ||
        selected.customerId.isEmpty ||
        selected.id.isEmpty ||
        amount.isZero ||
        amount.isNegative ||
        exceedsBalance ||
        _controller == null) {
      return _isArabic
          ? 'تعذر إصدار الاسترداد. تحقق من الرصيد والبيانات.'
          : 'Unable to issue refund. Verify the balance and data.';
    }
    if (_isSubmitting) {
      return _isArabic
          ? 'الاسترداد قيد الإرسال. تحقق من القائمة قبل إعادة المحاولة.'
          : 'Refund is already being sent. Check the list before retrying.';
    }
    setState(() => _isSubmitting = true);
    final idempotencyKey = _newIdempotencyKey();
    final input = RefundViewModel(
      id: '',
      customerId: selected.customerId,
      paymentId: selected.id,
      amount: amount,
      reason: reason,
    );
    final result = await _controller!.recordRefund(
      input,
      context: RequestContext(idempotencyKey: idempotencyKey),
    );
    if (!mounted) return null;
    setState(() => _isSubmitting = false);
    if (result is CommandSuccess<Refund>) {
      setState(() {
        _payments = [
          for (final payment in _payments)
            if (payment.reference == selected.reference)
              payment.copyWith(
                refundableBalance: (payment.refundableBalance - amount)
                    .maxZero(),
                refunds: [
                  ...payment.refunds,
                  PaymentRefund(amount: amount, reason: reason),
                ],
              )
            else
              payment,
        ];
      });
      return null;
    }
    if (result is CommandFailure<Refund>) {
      return _formatPaymentError(result.error);
    }
    return _isArabic
        ? 'تعذر تأكيد الاسترداد. تحقق من سجل المدفوعات قبل إعادة المحاولة.'
        : 'Refund was not confirmed. Verify the payment history before retrying.';
  }

  Future<String?> _allocatePayment(
    String invoiceId,
    DecimalMoney amount,
  ) async {
    final selected = _selectedPayment;
    if (_isSubmitting) {
      return _isArabic
          ? 'العملية قيد الإرسال. تحقق من القائمة قبل إعادة المحاولة.'
          : 'The operation is already being sent. Verify the list before retrying.';
    }
    final trimmedInvoiceId = invoiceId.trim();
    if (trimmedInvoiceId.isEmpty) {
      return _isArabic ? 'أدخل معرّف الفاتورة.' : 'Enter the invoice ID.';
    }
    if (!_isUuid(trimmedInvoiceId)) {
      return _isArabic
          ? 'أدخل معرّف فاتورة صالحًا.'
          : 'Enter a valid invoice ID.';
    }

    if (!widget.canModifySales ||
        selected == null ||
        selected.id.isEmpty ||
        _controller == null) {
      return _isArabic
          ? 'تعذر التخصيص. اختر دفعة وفاتورة ومبلغًا صالحًا.'
          : 'Unable to allocate. Select a payment, invoice, and valid amount.';
    }
    if (amount.isZero || amount.isNegative) {
      return _isArabic
          ? 'أدخل مبلغًا أكبر من صفر.'
          : 'Enter an amount greater than zero.';
    }
    final available = selected.allocationAvailableBalance;
    final exceedsBalance = !(amount < available) && amount != available;
    if (exceedsBalance) {
      return _isArabic
          ? 'لا يمكن أن يتجاوز التخصيص الرصيد المتاح.'
          : 'Allocation cannot exceed the available balance.';
    }
    final key = _newIdempotencyKey();
    final request = PaymentsMapper.allocateToRequest(
      invoiceId: trimmedInvoiceId,
      decimalAmount: amount,
    );
    setState(() => _isSubmitting = true);
    final result = await _controller!.allocate(
      paymentId: selected.id,
      request: request,
      context: RequestContext(idempotencyKey: key),
    );
    if (mounted) setState(() => _isSubmitting = false);
    if (result is CommandSuccess<PaymentViewModel>) {
      setState(() {
        _payments = [
          for (final payment in _payments)
            if (payment.reference == selected.reference)
              payment.copyWith(
                unallocatedBalance:
                    (payment.allocationAvailableBalance - amount).maxZero(),
              )
            else
              payment,
        ];
      });
      return null;
    }
    if (result is CommandFailure<PaymentViewModel>) {
      return _formatPaymentError(result.error);
    }
    return _isArabic
        ? 'تعذر تأكيد تخصيص الدفعة. لم يحدث تخصيص مؤكد، تحقق من سجل المدفوعات.'
        : 'Unable to confirm payment allocation. No allocation success was confirmed; verify the payment history.';
  }

  String _newIdempotencyKey() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }

  String _formatPaymentError(ApiError error) {
    final isUncertain =
        error is UncertainResultError ||
        error is NetworkError ||
        error is TimeoutError;
    final verification = isUncertain
        ? (_isArabic
              ? ' النتيجة غير مؤكدة. تحقق من سجل المدفوعات قبل إعادة الإرسال.'
              : ' The result is uncertain. Verify the payment list before retrying.')
        : '';
    final prefix = [
      if (error.statusCode != null) error.statusCode.toString(),
      if (error.code != null) error.code.toString(),
    ].join(' ').trim();
    final correlation = error.correlationId;
    return [
      if (prefix.isNotEmpty) prefix,
      error.message,
      verification.trim(),
      if (correlation != null && correlation.isNotEmpty)
        '${_isArabic ? 'معرّف الارتباط' : 'Correlation ID'}: $correlation',
    ].join(' ').trim();
  }

  PaymentRecord _paymentFromViewModel(PaymentViewModel payment) {
    final places = CurrencyPlaces.placesFor(payment.currency);
    final allocated = payment.allocations.fold<DecimalMoney>(
      DecimalMoney.zero(places: places),
      (total, allocation) => total + allocation.allocatedAmount,
    );
    final amount = payment.amount.roundToPlaces(places);
    var customerName = payment.customerId;
    for (final customer in _currentCustomers) {
      if (customer.id == payment.customerId) {
        customerName = customer.name;
        break;
      }
    }
    return PaymentRecord(
      id: payment.id,
      reference: payment.id.isNotEmpty
          ? payment.id
          : 'PAY-${payment.customerId}',
      customerName: customerName,
      customerId: payment.customerId,
      type: payment.paymentType == api.PaymentType.advance
          ? PaymentType.advance
          : PaymentType.payment,
      amount: amount,
      refundableBalance: (amount - allocated).maxZero(),
      unallocatedBalance: (amount - allocated).maxZero(),
      currency: payment.currency,
      receivedAt: DateTime.now(),
      idempotencyKey: payment.idempotencyKey ?? '',
    );
  }

  String _tabLabel(_PaymentsTab tab) {
    if (_isArabic) {
      return switch (tab) {
        _PaymentsTab.record => 'تسجيل دفعة',
        _PaymentsTab.allocate => 'التخصيص',
        _PaymentsTab.refund => 'استرداد',
      };
    }
    return switch (tab) {
      _PaymentsTab.record => 'Record payment',
      _PaymentsTab.allocate => 'Allocation',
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
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: tokens.spacing.small,
                    children: [
                      Text(
                        isArabic
                            ? 'المدفوعات والاسترداد'
                            : 'Payments & refunds',
                        style: Theme.of(context).textTheme.headlineSmall,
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
                  if (widget.initialPayments == null && _controller != null)
                    BlocBuilder<
                      PaymentsController,
                      PagedState<PaymentViewModel>
                    >(
                      bloc: _controller,
                      builder: (context, state) {
                        if (state is PagedLoadingFirstPage<PaymentViewModel>) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        if (state is PagedFailure<PaymentViewModel>) {
                          return SalesNoticeBanner(
                            title: isArabic
                                ? 'تعذر تحميل المدفوعات'
                                : 'Unable to load payments',
                            message: _formatPaymentError(state.error),
                            correlationId: state.error.correlationId,
                            tone: SalesStatusTone.danger,
                          );
                        }
                        final payments = switch (state) {
                          PagedSuccess<PaymentViewModel>(:final items) =>
                            _payments.isNotEmpty
                                ? _payments
                                : items
                                      .map<PaymentRecord>(_paymentFromViewModel)
                                      .toList(),
                          PagedEmpty<PaymentViewModel>() =>
                            const <PaymentRecord>[],
                          PagedRefreshing<PaymentViewModel>(:final items) =>
                            items
                                .map<PaymentRecord>(_paymentFromViewModel)
                                .toList(),
                          PagedLoadingNextPage<PaymentViewModel>(
                            :final items,
                          ) =>
                            items
                                .map<PaymentRecord>(_paymentFromViewModel)
                                .toList(),
                          _ => _payments,
                        };
                        if (_selectedPaymentReference == null &&
                            payments.isNotEmpty) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (!mounted) return;
                            setState(() {
                              _payments = payments;
                              _selectedPaymentReference =
                                  payments.first.reference;
                            });
                          });
                        }
                        return _PaymentHistory(
                          payments: payments,
                          selectedReference: _selectedPaymentReference,
                          isArabic: isArabic,
                          onSelected: (payment) => setState(() {
                            _selectedPaymentReference = payment.reference;
                          }),
                        );
                      },
                    )
                  else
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
                      customersController: _customersController,
                      onDirtyChanged: _setDirty,
                      enabled: widget.canModifySales,
                      isArabic: isArabic,
                    ),
                    _PaymentsTab.allocate =>
                      selected == null
                          ? _EmptyAllocationPanel(isArabic: isArabic)
                          : _AllocationPanel(
                              paymentReference: selected.reference,
                              customerName: selected.customerName,
                              currency: selected.currency,
                              refundableBalance:
                                  selected.allocationAvailableBalance,
                              enabled: widget.canModifySales,
                              isArabic: isArabic,
                              onSubmit: _allocatePayment,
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
          payment.amount
              .roundToPlaces(CurrencyPlaces.placesFor(payment.currency))
              .toPlainString(),
          currency: payment.currency,
        ),
        SalesNumericText(
          '${isArabic ? 'قابل للاسترداد' : 'Refundable'}: ${payment.refundableBalance.roundToPlaces(CurrencyPlaces.placesFor(payment.currency)).toPlainString()}',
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

class _AllocationPanel extends StatefulWidget {
  const _AllocationPanel({
    required this.paymentReference,
    required this.customerName,
    required this.currency,
    required this.refundableBalance,
    required this.enabled,
    required this.isArabic,
    required this.onSubmit,
  });

  final String paymentReference;
  final String customerName;
  final String currency;
  final DecimalMoney refundableBalance;
  final bool enabled;
  final bool isArabic;
  final Future<String?> Function(String invoiceId, DecimalMoney amount)
  onSubmit;

  @override
  State<_AllocationPanel> createState() => _AllocationPanelState();
}

class _AllocationPanelState extends State<_AllocationPanel> {
  final _formKey = GlobalKey<FormState>();
  final _invoiceController = TextEditingController();
  final _amountController = TextEditingController();
  bool _isSubmitting = false;
  String? _feedback;

  @override
  void dispose() {
    _invoiceController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!widget.enabled ||
        _isSubmitting ||
        !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final amount = DecimalMoney.parse(
      _amountController.text,
      places: CurrencyPlaces.placesFor(widget.currency),
    );
    setState(() {
      _isSubmitting = true;
      _feedback = null;
    });
    String? error;
    try {
      error = await widget.onSubmit(_invoiceController.text, amount);
    } catch (exception) {
      error = widget.isArabic
          ? 'تعذر تخصيص الدفعة: $exception'
          : 'Unable to allocate payment: $exception';
    }
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _feedback =
          error ??
          (widget.isArabic
              ? 'تم تخصيص الدفعة بنجاح.'
              : 'Payment allocated successfully.');
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    return Container(
      key: const ValueKey('allocation-gap009-notice'),
      padding: EdgeInsets.all(tokens.spacing.medium),
      decoration: BoxDecoration(
        color: tokens.colors.bgSurface,
        border: Border.all(color: tokens.colors.borderDefault),
        borderRadius: tokens.radii.controlRadius,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.isArabic ? 'تخصيص على الفواتير' : 'Allocate to invoices',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: tokens.spacing.small),
            Text(
              '${widget.isArabic ? 'الدفعة' : 'Payment'}: ${widget.paymentReference} · ${widget.customerName}',
            ),
            SizedBox(height: tokens.spacing.medium),
            TextFormField(
              key: const ValueKey('payment-allocation-invoice'),
              controller: _invoiceController,
              enabled: widget.enabled && !_isSubmitting,
              decoration: InputDecoration(
                labelText: widget.isArabic ? 'معرّف الفاتورة' : 'Invoice ID',
              ),
              validator: (value) {
                final invoiceId = (value ?? '').trim();
                if (invoiceId.isEmpty) {
                  return widget.isArabic
                      ? 'أدخل معرّف الفاتورة.'
                      : 'Enter the invoice ID.';
                }
                if (!_isUuid(invoiceId)) {
                  return widget.isArabic
                      ? 'أدخل معرّف فاتورة صالحًا.'
                      : 'Enter a valid invoice ID.';
                }
                return null;
              },
            ),
            SizedBox(height: tokens.spacing.medium),
            SalesMonetaryField(
              key: const ValueKey('payment-allocation-amount'),
              controller: _amountController,
              label: widget.isArabic ? 'مبلغ التخصيص' : 'Allocation amount',
              currency: widget.currency,
              enabled: widget.enabled && !_isSubmitting,
              isRequired: true,
              validator: (value) {
                DecimalMoney amount;
                try {
                  amount = DecimalMoney.parse(
                    value ?? '',
                    places: CurrencyPlaces.placesFor(widget.currency),
                  );
                } catch (_) {
                  return widget.isArabic
                      ? 'أدخل مبلغًا صالحًا.'
                      : 'Enter a valid amount.';
                }
                if (amount.isZero || amount.isNegative) {
                  return widget.isArabic
                      ? 'أدخل مبلغًا أكبر من صفر.'
                      : 'Enter an amount greater than zero.';
                }
                if (!(amount < widget.refundableBalance) &&
                    amount != widget.refundableBalance) {
                  return widget.isArabic
                      ? 'لا يمكن أن يتجاوز التخصيص الرصيد المتاح.'
                      : 'Allocation cannot exceed the available balance.';
                }
                return null;
              },
            ),
            SizedBox(height: tokens.spacing.medium),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: SalesActionButton(
                key: const ValueKey('payment-allocation-action'),
                label: widget.isArabic ? 'تخصيص الدفعة' : 'Allocate payment',
                loading: _isSubmitting,
                onPressed: widget.enabled && !_isSubmitting ? _submit : null,
                disabledReason: widget.enabled
                    ? null
                    : (widget.isArabic
                          ? 'يتطلب هذا الإجراء صلاحية sales.modify.'
                          : 'This action requires the sales.modify permission.'),
              ),
            ),
            if (_feedback != null) ...[
              SizedBox(height: tokens.spacing.small),
              Text(_feedback!),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyAllocationPanel extends StatelessWidget {
  const _EmptyAllocationPanel({required this.isArabic});

  final bool isArabic;

  @override
  Widget build(BuildContext context) => SalesNoticeBanner(
    message: isArabic
        ? 'سجّل دفعة أو مقدمة قبل تخصيصها على الفواتير.'
        : 'Record a payment or advance before allocating it.',
    tone: SalesStatusTone.info,
  );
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
