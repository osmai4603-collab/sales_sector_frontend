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

class InvoiceAllocationInput {
  const InvoiceAllocationInput({required this.invoiceId, required this.amount});

  final String invoiceId;
  final DecimalMoney amount;
}

enum _PaymentsTab { record, allocate, refund }

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({
    super.key,
    this.initialPayments,
    this.canRecordPayments = false,
    this.canRefundPayments = false,
    this.dirtyFormGuard,
    this.paymentsController,
    this.customersController,
    this.invoicingController,
  });

  final List<PaymentRecord>? initialPayments;
  final bool canRecordPayments;
  final bool canRefundPayments;
  final DirtyFormGuard? dirtyFormGuard;
  final PaymentsController? paymentsController;
  final CustomersController? customersController;
  final InvoicingController? invoicingController;

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  late List<PaymentRecord> _payments;
  final Map<String, PaymentRecord> _refundUpdates = {};
  late String? _selectedPaymentReference;
  late final DirtyFormGuard _dirtyFormGuard;
  late final bool _ownsDirtyFormGuard;
  PaymentsController? _controller;
  bool _ownsController = false;
  CustomersController? _customersController;
  bool _ownsCustomersController = false;
  InvoicingController? _invoicingController;
  bool _ownsInvoicingController = false;
  _PaymentsTab _activeTab = _PaymentsTab.record;
  bool _isSubmitting = false;
  bool _isLoadingInvoices = false;
  bool _invoiceLoadAttempted = false;
  ApiError? _invoiceLoadError;
  List<SalesInvoiceViewModel> _invoices = const [];
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _statusFilter;
  int _pageSize = 20;

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';

  bool get _hasActiveFilters =>
      _searchQuery.trim().isNotEmpty || (_statusFilter != null && _statusFilter!.isNotEmpty);

  List<PaymentRecord> _visiblePayments(List<PaymentRecord> source) {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return source;
    return source
        .where((p) => p.reference.toLowerCase().contains(q) || p.customerName.toLowerCase().contains(q))
        .toList(growable: false);
  }

  PaymentRecord? get _selectedPayment {
    for (final payment in _payments) {
      if (payment.reference == _selectedPaymentReference) return payment;
    }
    return null;
  }

  PaymentRecord _mergeRefundUpdate(PaymentRecord payment) {
    final update = _refundUpdates[payment.reference];
    if (update == null) return payment;
    return payment.copyWith(
      refundableBalance: update.refundableBalance,
      refunds: update.refunds,
    );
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
    _ownsInvoicingController =
        widget.invoicingController == null && widget.initialPayments == null;
    _invoicingController =
        widget.invoicingController ??
        (widget.initialPayments == null ? sl<InvoicingController>() : null);
    _payments = List.of(widget.initialPayments ?? const []);
    _selectedPaymentReference = _payments.isEmpty
        ? null
        : _payments.first.reference;
    if (widget.initialPayments == null) {
      _controller?.load(page: 1, pageSize: _pageSize, status: _statusFilter);
      _customersController?.load(pageSize: 100);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _dirtyFormGuard.markDirty(false);
    if (_ownsDirtyFormGuard) _dirtyFormGuard.dispose();
    if (_ownsController) _controller?.close();
    if (_ownsCustomersController) _customersController?.close();
    if (_ownsInvoicingController) _invoicingController?.close();
    super.dispose();
  }

  void _loadFirstPage() {
    _controller?.load(page: 1, pageSize: _pageSize, status: _statusFilter);
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _statusFilter = null;
      _selectedPaymentReference = null;
    });
    _loadFirstPage();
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
    if (!widget.canRecordPayments) {
      return _isArabic
          ? 'تتطلب هذه العملية صلاحية sales.payment.record.'
          : 'This action requires the sales.payment.record permission.';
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
    if (!widget.canRefundPayments ||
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
        final updatedPayment = selected.copyWith(
          refundableBalance: (selected.refundableBalance - amount).maxZero(),
          refunds: [
            ...selected.refunds,
            PaymentRefund(amount: amount, reason: reason),
          ],
        );
        _refundUpdates[selected.reference] = updatedPayment;
        _payments = [
          for (final payment in _payments)
            if (payment.reference == selected.reference) updatedPayment
            else payment,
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
    List<InvoiceAllocationInput> allocations,
  ) async {
    final selected = _selectedPayment;
    if (_isSubmitting) {
      return _isArabic
          ? 'العملية قيد الإرسال. تحقق من القائمة قبل إعادة المحاولة.'
          : 'The operation is already being sent. Verify the list before retrying.';
    }
    if (!widget.canRecordPayments ||
        selected == null ||
        selected.id.isEmpty ||
        _controller == null) {
      return _isArabic
          ? 'تعذر التخصيص. تحقق من صلاحية تسجيل الدفعات والدفعة المحددة.'
          : 'Unable to allocate. Check payment-record permission and the selected payment.';
    }
    if (allocations.isEmpty) {
      return _isArabic
          ? 'اختر فاتورة واحدة على الأقل وأدخل مبلغ التخصيص.'
          : 'Select at least one invoice and enter an allocation amount.';
    }
    final invoiceById = {
      for (final invoice in _eligibleInvoices) invoice.id: invoice,
    };
    var allocationTotal = DecimalMoney.zero(
      places: CurrencyPlaces.placesFor(selected.currency),
    );
    for (final allocation in allocations) {
      final invoice = invoiceById[allocation.invoiceId];
      if (invoice == null ||
          invoice.customerId != selected.customerId ||
          invoice.currency.toUpperCase() != selected.currency.toUpperCase() ||
          invoice.commercialStatus.toUpperCase() !=
              CommercialStatus.commercialPosted ||
          !{
            AccountingStatus.posted,
            AccountingStatus.partiallyPosted,
          }.contains(invoice.accountingStatus.toUpperCase())) {
        return _isArabic
            ? 'إحدى الفواتير لم تعد مؤهلة للتخصيص. أعد تحميل الفواتير.'
            : 'An invoice is no longer eligible for allocation. Reload invoices.';
      }
      if (allocation.amount.isZero || allocation.amount.isNegative) {
        return _isArabic
            ? 'يجب أن يكون مبلغ كل تخصيص أكبر من صفر.'
            : 'Each allocation amount must be greater than zero.';
      }
      if (invoice.total < allocation.amount) {
        return _isArabic
            ? 'لا يمكن أن يتجاوز التخصيص إجمالي الفاتورة.'
            : 'An allocation cannot exceed the invoice total.';
      }
      allocationTotal += allocation.amount;
    }
    final available = selected.allocationAvailableBalance;
    final exceedsBalance =
        !(allocationTotal < available) && allocationTotal != available;
    if (exceedsBalance) {
      return _isArabic
          ? 'لا يمكن أن يتجاوز التخصيص الرصيد المتاح.'
          : 'Allocation cannot exceed the available balance.';
    }
    setState(() => _isSubmitting = true);
    var completed = 0;
    try {
      for (final allocation in allocations) {
        final result = await _controller!.allocate(
          paymentId: selected.id,
          request: PaymentsMapper.allocateToRequest(
            invoiceId: allocation.invoiceId,
            decimalAmount: allocation.amount,
          ),
          context: RequestContext(idempotencyKey: _newIdempotencyKey()),
        );
        if (!mounted) return null;
        if (result is CommandSuccess<PaymentViewModel>) {
          completed++;
          if (mounted) {
            setState(() {
              _payments = [
                for (final payment in _payments)
                  if (payment.reference == selected.reference)
                    payment.copyWith(
                      unallocatedBalance:
                          (payment.allocationAvailableBalance -
                                  allocation.amount)
                              .maxZero(),
                    )
                  else
                    payment,
              ];
            });
          }
          continue;
        }
        if (result is CommandFailure<PaymentViewModel>) {
          final error = _formatPaymentError(result.error);
          if (completed > 0) {
            return _isArabic
                ? 'نجح تخصيص $completed من ${allocations.length}. أُوقفت بقية الطلبات بعد خطأ الخادم: $error تحقق من سجل الدفعة قبل إعادة المحاولة.'
                : 'Allocated $completed of ${allocations.length} invoices. Remaining requests stopped after a server error: $error. Verify payment history before retrying.';
          }
          return error;
        }
        if (completed > 0) {
          return _isArabic
              ? 'نجح تخصيص $completed من ${allocations.length}، لكن نتيجة الطلب التالي غير مؤكدة. تحقق من سجل الدفعة قبل إعادة المحاولة.'
              : 'Allocated $completed of ${allocations.length}, but the next result is unconfirmed. Verify payment history before retrying.';
        }
        return _isArabic
            ? 'نتيجة التخصيص غير مؤكدة. تحقق من سجل الدفعة قبل إعادة المحاولة.'
            : 'Allocation result is unconfirmed. Verify payment history before retrying.';
      }
      return null;
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  List<SalesInvoiceViewModel> get _eligibleInvoices {
    final payment = _selectedPayment;
    if (payment == null) return const [];
    return _invoices
        .where(
          (invoice) =>
              invoice.customerId == payment.customerId &&
              invoice.commercialStatus.toUpperCase() ==
                  CommercialStatus.commercialPosted &&
              {
                AccountingStatus.posted,
                AccountingStatus.partiallyPosted,
              }.contains(invoice.accountingStatus.toUpperCase()),
        )
        .toList(growable: false);
  }

  Future<void> _loadInvoices() async {
    final controller = _invoicingController;
    if (_invoiceLoadAttempted || _isLoadingInvoices || controller == null) {
      return;
    }
    setState(() {
      _isLoadingInvoices = true;
      _invoiceLoadError = null;
    });
    const pageSize = 200;
    var page = 1;
    var total = 0;
    final invoices = <SalesInvoiceViewModel>[];
    do {
      await controller.load(
        page: page,
        pageSize: pageSize,
        status: CommercialStatus.commercialPosted,
      );
      final state = controller.state;
      if (state is PagedSuccess<SalesInvoiceViewModel>) {
        invoices.addAll(state.items);
        total = state.total;
      } else if (state is PagedEmpty<SalesInvoiceViewModel>) {
        total = 0;
      } else if (state is PagedFailure<SalesInvoiceViewModel>) {
        if (mounted) {
          setState(() {
            _invoiceLoadError = state.error;
            _isLoadingInvoices = false;
            _invoiceLoadAttempted = false;
          });
        }
        return;
      } else {
        if (mounted) {
          setState(() {
            _isLoadingInvoices = false;
            _invoiceLoadAttempted = false;
          });
        }
        return;
      }
      page++;
    } while (invoices.length < total && page <= (total / pageSize).ceil());
    if (!mounted) return;
    setState(() {
      _invoices = invoices;
      _isLoadingInvoices = false;
      _invoiceLoadAttempted = true;
    });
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

  String _paymentPermissionMessage(bool isArabic) {
    if (widget.canRecordPayments && widget.canRefundPayments) {
      return isArabic
          ? 'يمكنك تسجيل الدفعات وتخصيصها وإصدار الاستردادات.'
          : 'You can record and allocate payments, and issue refunds.';
    }
    if (widget.canRecordPayments) {
      return isArabic
          ? 'يمكنك تسجيل الدفعات وتخصيصها. يتطلب الاسترداد صلاحية sales.modify.'
          : 'You can record and allocate payments. Refunds require sales.modify.';
    }
    if (widget.canRefundPayments) {
      return isArabic
          ? 'يمكنك إصدار الاستردادات. يتطلب التسجيل والتخصيص صلاحية sales.payment.record.'
          : 'You can issue refunds. Recording and allocation require sales.payment.record.';
    }
    return isArabic
        ? 'لا تملك صلاحية تسجيل الدفعات أو تخصيصها أو إصدار الاستردادات.'
        : 'You do not have permission to record, allocate, or refund payments.';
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
                    key: const ValueKey('payment-permissions-notice'),
                    title: isArabic
                        ? 'صلاحيات المدفوعات'
                        : 'Payment permissions',
                    message: _paymentPermissionMessage(isArabic),
                    tone: widget.canRecordPayments || widget.canRefundPayments
                        ? SalesStatusTone.info
                        : SalesStatusTone.warning,
                  ),
                  SizedBox(height: tokens.spacing.medium),
                  _PaymentsFiltersBar(
                    searchController: _searchController,
                    statusFilter: _statusFilter,
                    pageSize: _pageSize,
                    isArabic: isArabic,
                    onSearchChanged: (value) => setState(() {
                      _searchQuery = value;
                      _selectedPaymentReference = null;
                    }),
                    onStatusChanged: (value) {
                      setState(() {
                        _statusFilter = value;
                        _selectedPaymentReference = null;
                      });
                      _loadFirstPage();
                    },
                    onPageSizeChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _pageSize = value;
                        _selectedPaymentReference = null;
                      });
                      _loadFirstPage();
                    },
                    onReset: _resetFilters,
                  ),
                  SizedBox(height: tokens.spacing.small),
                  if (widget.initialPayments == null && _controller != null)
                    BlocBuilder<
                      PaymentsController,
                      PagedState<PaymentViewModel>
                    >(
                      bloc: _controller,
                      builder: (context, state) {
                        if (state is PagedLoadingFirstPage<PaymentViewModel>) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: CircularProgressIndicator(key: ValueKey('payments-loading')),
                            ),
                          );
                        }
                        if (state is PagedFailure<PaymentViewModel> && state.previousData == null) {
                          return SalesNoticeBanner(
                            key: const ValueKey('payments-error'),
                            title: isArabic
                                ? 'تعذر تحميل المدفوعات'
                                : 'Unable to load payments',
                            message: _formatPaymentError(state.error),
                            correlationId: state.error.correlationId,
                            tone: SalesStatusTone.danger,
                          );
                        }
                        final source = switch (state) {
                          PagedSuccess<PaymentViewModel>(:final items) =>
                            items
                                .map<PaymentRecord>(_paymentFromViewModel)
                                .toList(),
                          PagedEmpty<PaymentViewModel>() => const <PaymentRecord>[],
                          PagedRefreshing<PaymentViewModel>(:final items) =>
                            items.map<PaymentRecord>(_paymentFromViewModel).toList(),
                          PagedLoadingNextPage<PaymentViewModel>(:final items) =>
                            items.map<PaymentRecord>(_paymentFromViewModel).toList(),
                          PagedFailure<PaymentViewModel>(:final previousData) =>
                            previousData?.items.map<PaymentRecord>(_paymentFromViewModel).toList() ?? const <PaymentRecord>[],
                          _ => _payments,
                        };
                        final withRefunds = source
                            .map(_mergeRefundUpdate)
                            .toList(growable: false);
                        _payments = withRefunds;
                        final visible = _visiblePayments(withRefunds);
                        if ((_selectedPaymentReference == null ||
                                !visible.any(
                                  (payment) =>
                                      payment.reference ==
                                      _selectedPaymentReference,
                                )) &&
                            visible.isNotEmpty) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (!mounted) return;
                            setState(() {
                              _selectedPaymentReference = visible.first.reference;
                            });
                          });
                        }
                        final pageInfo = switch (state) {
                          PagedSuccess<PaymentViewModel>() => (page: state.page, pageSize: state.pageSize, total: state.total),
                          PagedLoadingNextPage<PaymentViewModel>() => (page: state.page, pageSize: state.pageSize, total: state.total),
                          PagedRefreshing<PaymentViewModel>() => (page: state.page, pageSize: state.pageSize, total: state.total),
                          PagedFailure<PaymentViewModel>(:final previousData) => previousData == null ? null : (page: previousData.page, pageSize: previousData.pageSize, total: previousData.total),
                          _ => null,
                        };
                        final noResults = source.isEmpty
                            ? _hasActiveFilters
                            : visible.isEmpty && _hasActiveFilters;
                        final empty = source.isEmpty && !_hasActiveFilters;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (state is PagedFailure<PaymentViewModel>)
                              Padding(
                                padding: EdgeInsets.only(bottom: tokens.spacing.small),
                                child: SalesNoticeBanner(
                                  key: const ValueKey('payments-page-error'),
                                  title: isArabic ? 'تعذر تحديث القائمة' : 'Could not refresh list',
                                  message: _formatPaymentError(state.error),
                                  tone: SalesStatusTone.danger,
                                ),
                              ),
                            if (empty)
                              SalesNoticeBanner(
                                key: const ValueKey('payments-empty'),
                                title: isArabic ? 'لا توجد مدفوعات بعد' : 'No payments yet',
                                message: isArabic ? 'ستظهر المدفوعات المسجلة هنا.' : 'Recorded payments will appear here.',
                                tone: SalesStatusTone.info,
                              )
                            else if (noResults)
                              SalesNoticeBanner(
                                key: const ValueKey('payments-no-results'),
                                title: isArabic ? 'لا توجد نتائج مطابقة' : 'No matching payments',
                                message: isArabic
                                    ? 'لا توجد مدفوعات تطابق عوامل التصفية الحالية. البحث النصي يطابق الصفحة الحالية فقط.'
                                    : 'No payments match current filters. Text search matches the current page only.',
                                tone: SalesStatusTone.warning,
                                action: TextButton(
                                  key: const ValueKey('payments-reset-filters'),
                                  onPressed: _resetFilters,
                                  child: Text(isArabic ? 'إعادة تعيين عوامل التصفية' : 'Reset filters'),
                                ),
                              )
                            else
                              _PaymentHistory(
                                payments: visible,
                                selectedReference: _selectedPaymentReference,
                                isArabic: isArabic,
                                onSelected: (payment) => setState(() {
                                  _selectedPaymentReference = payment.reference;
                                }),
                              ),
                            if (pageInfo != null) ...[
                              SizedBox(height: tokens.spacing.small),
                              _PaymentsPaginationBar(
                                page: pageInfo.page,
                                pageSize: pageInfo.pageSize,
                                total: pageInfo.total,
                                isArabic: isArabic,
                                isLoading: state is PagedLoadingNextPage<PaymentViewModel>,
                                onPrevious: _controller?.loadPreviousPage,
                                onNext: _controller?.loadNextPage,
                              ),
                            ],
                          ],
                        );
                      },
                    )
                  else
                    Builder(builder: (context) {
                      final visible = _visiblePayments(_payments);
                      final noResults = _payments.isEmpty ? _hasActiveFilters : visible.isEmpty && _hasActiveFilters;
                      final empty = _payments.isEmpty && !_hasActiveFilters;
                      if (empty) {
                        return SalesNoticeBanner(
                          key: const ValueKey('payments-empty'),
                          title: isArabic ? 'لا توجد مدفوعات بعد' : 'No payments yet',
                          message: isArabic ? 'ستظهر المدفوعات المسجلة هنا.' : 'Recorded payments will appear here.',
                          tone: SalesStatusTone.info,
                        );
                      }
                      if (noResults) {
                        return SalesNoticeBanner(
                          key: const ValueKey('payments-no-results'),
                          title: isArabic ? 'لا توجد نتائج مطابقة' : 'No matching payments',
                          message: isArabic
                              ? 'لا توجد مدفوعات تطابق عوامل التصفية الحالية. البحث النصي يطابق الصفحة الحالية فقط.'
                              : 'No payments match current filters. Text search matches the current page only.',
                          tone: SalesStatusTone.warning,
                          action: TextButton(
                            key: const ValueKey('payments-reset-filters'),
                            onPressed: _resetFilters,
                            child: Text(isArabic ? 'إعادة تعيين عوامل التصفية' : 'Reset filters'),
                          ),
                        );
                      }
                      return _PaymentHistory(
                        payments: visible,
                        selectedReference: _selectedPaymentReference,
                        isArabic: isArabic,
                        onSelected: (payment) => setState(() {
                          _selectedPaymentReference = payment.reference;
                        }),
                      );
                    }),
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
                          onPressed: () {
                            setState(() => _activeTab = tab);
                            if (tab == _PaymentsTab.allocate) {
                              _loadInvoices();
                            }
                          },
                        ),
                    ],
                  ),
                  SizedBox(height: tokens.spacing.medium),
                  switch (_activeTab) {
                    _PaymentsTab.record => PaymentFormCard(
                      onSubmit: _recordPayment,
                      customersController: _customersController,
                      onDirtyChanged: _setDirty,
                      enabled: widget.canRecordPayments,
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
                              invoices: _eligibleInvoices,
                              isLoadingInvoices: _isLoadingInvoices,
                              invoiceLoadError: _invoiceLoadError == null
                                  ? null
                                  : _formatPaymentError(_invoiceLoadError!),
                              onRetryLoadInvoices: _loadInvoices,
                              enabled: widget.canRecordPayments,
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
                              enabled: widget.canRefundPayments,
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

class _PaymentsFiltersBar extends StatelessWidget {
  const _PaymentsFiltersBar({
    required this.searchController,
    required this.statusFilter,
    required this.pageSize,
    required this.isArabic,
    required this.onSearchChanged,
    required this.onStatusChanged,
    required this.onPageSizeChanged,
    required this.onReset,
  });

  final TextEditingController searchController;
  final String? statusFilter;
  final int pageSize;
  final bool isArabic;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String?> onStatusChanged;
  final ValueChanged<int?> onPageSizeChanged;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    return Wrap(
      spacing: tokens.spacing.small,
      runSpacing: tokens.spacing.small,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 280,
          child: TextField(
            key: const ValueKey('payments-search'),
            controller: searchController,
            onChanged: onSearchChanged,
            decoration: InputDecoration(
              labelText: isArabic
                  ? 'بحث الصفحة الحالية (مرجع/عميل)'
                  : 'Search current page (ref/customer)',
              prefixIcon: const Icon(Icons.search),
              isDense: true,
            ),
          ),
        ),
        SizedBox(
          width: 380,
          child: DropdownButtonFormField<String?>(
            key: const ValueKey('payments-status-filter'),
            initialValue: statusFilter,
            isDense: true,
            decoration: InputDecoration(
              labelText: isArabic ? 'الحالة' : 'Status',
              isDense: true,
            ),
            items: [
              DropdownMenuItem<String?>(value: null, child: Text(isArabic ? 'كل الحالات' : 'All statuses')),
              DropdownMenuItem<String?>(value: 'PENDING', child: Text(isArabic ? 'قيد الانتظار' : 'Pending')),
              DropdownMenuItem<String?>(value: 'ALLOCATED', child: Text(isArabic ? 'مخصص' : 'Allocated')),
              DropdownMenuItem<String?>(value: 'COMPLETED', child: Text(isArabic ? 'مكتمل' : 'Completed')),
              DropdownMenuItem<String?>(value: 'CANCELLED', child: Text(isArabic ? 'ملغى' : 'Cancelled')),
            ],
            onChanged: onStatusChanged,
          ),
        ),
        SizedBox(
          width: 140,
          child: DropdownButtonFormField<int>(
            key: const ValueKey('payments-page-size'),
            initialValue: pageSize,
            isDense: true,
            decoration: InputDecoration(labelText: isArabic ? 'حجم الصفحة' : 'Page size', isDense: true),
            items: const [10, 20, 50]
                .map((v) => DropdownMenuItem<int>(value: v, child: Text('$v')))
                .toList(),
            onChanged: onPageSizeChanged,
          ),
        ),
        TextButton.icon(
          key: const ValueKey('payments-reset-filters'),
          onPressed: onReset,
          icon: const Icon(Icons.filter_alt_off_outlined),
          label: Text(isArabic ? 'إعادة تعيين' : 'Reset filters'),
        ),
      ],
    );
  }
}

class _PaymentsPaginationBar extends StatelessWidget {
  const _PaymentsPaginationBar({
    required this.page,
    required this.pageSize,
    required this.total,
    required this.isArabic,
    required this.isLoading,
    required this.onPrevious,
    required this.onNext,
  });

  final int page;
  final int pageSize;
  final int total;
  final bool isArabic;
  final bool isLoading;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final totalPages = total == 0 ? 1 : ((total - 1) ~/ pageSize) + 1;
    final canPrev = page > 1 && !isLoading;
    final canNext = page < totalPages && !isLoading;
    return Row(
      children: [
        OutlinedButton(
          key: const ValueKey('payments-prev-page'),
          onPressed: canPrev ? onPrevious : null,
          child: Text(isArabic ? 'السابق' : 'Previous'),
        ),
        const SizedBox(width: 8),
        OutlinedButton(
          key: const ValueKey('payments-next-page'),
          onPressed: canNext ? onNext : null,
          child: Text(isArabic ? 'التالي' : 'Next'),
        ),
        const SizedBox(width: 12),
        if (isLoading)
          const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
        if (isLoading) const SizedBox(width: 8),
        Expanded(
          child: Text(
            isArabic ? 'صفحة $page من $totalPages · الإجمالي $total' : 'Page $page of $totalPages · Total $total',
            key: const ValueKey('payments-page-indicator'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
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
    required this.invoices,
    required this.isLoadingInvoices,
    required this.invoiceLoadError,
    required this.onRetryLoadInvoices,
    required this.enabled,
    required this.isArabic,
    required this.onSubmit,
  });

  final String paymentReference;
  final String customerName;
  final String currency;
  final DecimalMoney refundableBalance;
  final List<SalesInvoiceViewModel> invoices;
  final bool isLoadingInvoices;
  final String? invoiceLoadError;
  final VoidCallback onRetryLoadInvoices;
  final bool enabled;
  final bool isArabic;
  final Future<String?> Function(List<InvoiceAllocationInput> allocations)
  onSubmit;

  @override
  State<_AllocationPanel> createState() => _AllocationPanelState();
}

class _AllocationPanelState extends State<_AllocationPanel> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _amountControllers = {};
  final Set<String> _selectedInvoiceIds = {};
  bool _isSubmitting = false;
  String? _feedback;

  TextEditingController _amountControllerFor(String invoiceId) =>
      _amountControllers.putIfAbsent(invoiceId, TextEditingController.new);

  @override
  void dispose() {
    for (final controller in _amountControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!widget.enabled ||
        _isSubmitting ||
        widget.isLoadingInvoices ||
        !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    if (_selectedInvoiceIds.isEmpty) {
      setState(
        () => _feedback = widget.isArabic
            ? 'اختر فاتورة واحدة على الأقل.'
            : 'Select at least one invoice.',
      );
      return;
    }
    final allocations = <InvoiceAllocationInput>[];
    var allocationTotal = DecimalMoney.zero(
      places: CurrencyPlaces.placesFor(widget.currency),
    );
    for (final invoice in widget.invoices) {
      if (!_selectedInvoiceIds.contains(invoice.id)) continue;
      final amount = DecimalMoney.parse(
        _amountControllerFor(invoice.id).text,
        places: CurrencyPlaces.placesFor(widget.currency),
      );
      allocationTotal += amount;
      allocations.add(
        InvoiceAllocationInput(invoiceId: invoice.id, amount: amount),
      );
    }
    final exceedsBalance =
        !(allocationTotal < widget.refundableBalance) &&
        allocationTotal != widget.refundableBalance;
    if (exceedsBalance) {
      setState(
        () => _feedback = widget.isArabic
            ? 'لا يمكن أن يتجاوز مجموع التخصيصات الرصيد المتاح للدفعة.'
            : 'Total allocations cannot exceed the payment balance available.',
      );
      return;
    }
    setState(() {
      _isSubmitting = true;
      _feedback = null;
    });
    final error = await widget.onSubmit(allocations);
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

  String? _validateAmount(String? value, SalesInvoiceViewModel invoice) {
    DecimalMoney amount;
    try {
      amount = DecimalMoney.parse(
        value ?? '',
        places: CurrencyPlaces.placesFor(widget.currency),
      );
    } on FormatException {
      return widget.isArabic ? 'أدخل مبلغًا صالحًا.' : 'Enter a valid amount.';
    }
    if (amount.isZero || amount.isNegative) {
      return widget.isArabic
          ? 'أدخل مبلغًا أكبر من صفر.'
          : 'Enter an amount greater than zero.';
    }
    if (invoice.total < amount) {
      return widget.isArabic
          ? 'لا يمكن أن يتجاوز التخصيص إجمالي الفاتورة.'
          : 'Allocation cannot exceed the invoice total.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    return Container(
      key: const ValueKey('payment-allocation-panel'),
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
            SizedBox(height: tokens.spacing.small),
            Text(
              '${widget.isArabic ? 'الرصيد غير المخصص' : 'Unallocated balance'}: ${widget.refundableBalance} ${widget.currency}',
            ),
            SizedBox(height: tokens.spacing.medium),
            if (widget.isLoadingInvoices)
              const Center(child: CircularProgressIndicator())
            else if (widget.invoiceLoadError != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SalesNoticeBanner(
                    message: widget.invoiceLoadError!,
                    tone: SalesStatusTone.danger,
                  ),
                  TextButton(
                    onPressed: widget.onRetryLoadInvoices,
                    child: Text(
                      widget.isArabic
                          ? 'إعادة تحميل الفواتير'
                          : 'Retry loading invoices',
                    ),
                  ),
                ],
              )
            else if (widget.invoices.isEmpty)
              Text(
                widget.isArabic
                    ? 'لا توجد فواتير مرحّلة مؤهلة لهذا العميل.'
                    : 'No posted, eligible invoices were found for this customer.',
                key: const ValueKey('payment-allocation-no-invoices'),
              )
            else ...[
              Text(
                widget.isArabic
                    ? 'الرصيد المفتوح الحالي غير متاح في بيانات الفاتورة؛ يتحقق الخادم منه عند الإرسال.'
                    : 'Current open balance is not included in invoice data; the server validates it on submission.',
                key: const ValueKey('payment-allocation-server-balance-note'),
              ),
              SizedBox(height: tokens.spacing.small),
              for (final invoice in widget.invoices)
                _invoiceAllocationRow(context, invoice, tokens),
            ],
            SizedBox(height: tokens.spacing.medium),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: SalesActionButton(
                key: const ValueKey('payment-allocation-action'),
                label: widget.isArabic ? 'تخصيص الدفعة' : 'Allocate payment',
                loading: _isSubmitting,
                onPressed:
                    widget.enabled &&
                        !_isSubmitting &&
                        !widget.isLoadingInvoices &&
                        widget.invoiceLoadError == null &&
                        widget.invoices.isNotEmpty
                    ? _submit
                    : null,
                disabledReason: widget.enabled
                    ? null
                    : (widget.isArabic
                          ? 'يتطلب هذا الإجراء صلاحية sales.payment.record.'
                          : 'This action requires the sales.payment.record permission.'),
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

  Widget _invoiceAllocationRow(
    BuildContext context,
    SalesInvoiceViewModel invoice,
    SalesThemeTokens tokens,
  ) {
    final currencyMatches =
        invoice.currency.toUpperCase() == widget.currency.toUpperCase();
    final selected = _selectedInvoiceIds.contains(invoice.id);
    final invoiceLabel = invoice.invoiceNumber?.isNotEmpty == true
        ? invoice.invoiceNumber!
        : invoice.id;
    return Card(
      key: ValueKey('payment-allocation-invoice-${invoice.id}'),
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.small),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CheckboxListTile(
              key: ValueKey('payment-allocation-select-${invoice.id}'),
              value: selected,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(invoiceLabel),
              subtitle: Text(
                '${invoice.commercialStatus} · ${invoice.accountingStatus} · ${invoice.total} ${invoice.currency}',
              ),
              onChanged:
                  widget.enabled &&
                      !_isSubmitting &&
                      currencyMatches &&
                      invoice.id.isNotEmpty
                  ? (checked) {
                      setState(() {
                        if (checked == true) {
                          _selectedInvoiceIds.add(invoice.id);
                        } else {
                          _selectedInvoiceIds.remove(invoice.id);
                        }
                        _feedback = null;
                      });
                    }
                  : null,
            ),
            if (!currencyMatches)
              Text(
                widget.isArabic
                    ? 'عملة الفاتورة لا تطابق عملة الدفعة.'
                    : 'Invoice currency does not match the payment currency.',
              )
            else if (selected)
              SalesMonetaryField(
                key: ValueKey('payment-allocation-amount-${invoice.id}'),
                controller: _amountControllerFor(invoice.id),
                label: widget.isArabic ? 'مبلغ التخصيص' : 'Allocation amount',
                currency: widget.currency,
                enabled: widget.enabled && !_isSubmitting,
                isRequired: true,
                validator: (value) => _validateAmount(value, invoice),
              ),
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
