import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_api/sales_api.dart';
import 'package:sales_api/sales_api.dart' as api;

import '../../../application/core/application_core.dart';
import '../../../application/features/features.dart';
import '../../../application/models/models.dart';
import '../../../core/di/injection.dart';
import '../../../core/themes/design_tokens.dart';
import '../../../core/utils/currency_places.dart';
import '../../../core/utils/decimal_money.dart';
import '../../../core/widgets/sales_action_button.dart';
import '../../../core/widgets/sales_notice_banner.dart';
import '../../../core/widgets/sales_status_badge.dart';

enum InvoiceCommercialStatus { draft, commercialPosted }

enum InvoiceAccountingStatus { pending, posted, reconciliationRequired }

enum AdjustmentNoteType { creditNote, debitNote }

class InvoiceLine {
  const InvoiceLine({
    required this.sku,
    required this.nameEn,
    required this.nameAr,
    required this.quantity,
    required this.unitPrice,
    required this.taxAmount,
    required this.lineTotal,
  });

  final String sku;
  final String nameEn;
  final String nameAr;
  final DecimalMoney quantity;
  final DecimalMoney unitPrice;
  final DecimalMoney taxAmount;
  final DecimalMoney lineTotal;

  String name(bool isArabic) => isArabic ? nameAr : nameEn;
}

class AdjustmentNote {
  const AdjustmentNote({
    required this.noteNumber,
    required this.type,
    required this.amount,
    required this.currency,
    required this.reasonEn,
    required this.reasonAr,
  });

  final String noteNumber;
  final AdjustmentNoteType type;
  final DecimalMoney amount;
  final String currency;
  final String reasonEn;
  final String reasonAr;

  String reason(bool isArabic) => isArabic ? reasonAr : reasonEn;

  AdjustmentNote copyWithNumber(String noteNumber) => AdjustmentNote(
    noteNumber: noteNumber,
    type: type,
    amount: amount,
    currency: currency,
    reasonEn: reasonEn,
    reasonAr: reasonAr,
  );
}

class SalesInvoice {
  const SalesInvoice({
    this.id = '',
    this.customerId = '',
    required this.invoiceNumber,
    required this.orderNumber,
    required this.customerNameEn,
    required this.customerNameAr,
    required this.createdBy,
    required this.commercialStatus,
    required this.accountingStatus,
    required this.subtotal,
    required this.taxTotal,
    required this.grandTotal,
    required this.currency,
    required this.issueDate,
    required this.lines,
    required this.notes,
  });

  final String id;
  final String customerId;
  final String invoiceNumber;
  final String orderNumber;
  final String customerNameEn;
  final String customerNameAr;
  final String createdBy;
  final InvoiceCommercialStatus commercialStatus;
  final InvoiceAccountingStatus accountingStatus;
  final DecimalMoney subtotal;
  final DecimalMoney taxTotal;
  final DecimalMoney grandTotal;
  final String currency;
  final String issueDate;
  final List<InvoiceLine> lines;
  final List<AdjustmentNote> notes;

  String customerName(bool isArabic) =>
      isArabic ? customerNameAr : customerNameEn;

  DecimalMoney get creditedAmount => notes
      .where((note) => note.type == AdjustmentNoteType.creditNote)
      .fold(
        DecimalMoney.zero(places: CurrencyPlaces.placesFor(currency)),
        (total, note) => total + note.amount,
      );

  DecimalMoney get remainingCreditAmount =>
      (grandTotal - creditedAmount).maxZero();

  bool canApproveAndPost(String currentUserId) =>
      commercialStatus == InvoiceCommercialStatus.draft &&
      createdBy != currentUserId;

  SalesInvoice copyWith({
    InvoiceCommercialStatus? commercialStatus,
    InvoiceAccountingStatus? accountingStatus,
    List<AdjustmentNote>? notes,
  }) => SalesInvoice(
    id: id,
    customerId: customerId,
    invoiceNumber: invoiceNumber,
    orderNumber: orderNumber,
    customerNameEn: customerNameEn,
    customerNameAr: customerNameAr,
    createdBy: createdBy,
    commercialStatus: commercialStatus ?? this.commercialStatus,
    accountingStatus: accountingStatus ?? this.accountingStatus,
    subtotal: subtotal,
    taxTotal: taxTotal,
    grandTotal: grandTotal,
    currency: currency,
    issueDate: issueDate,
    lines: lines,
    notes: notes ?? this.notes,
  );
}

class InvoicingScreen extends StatefulWidget {
  const InvoicingScreen({
    super.key,
    this.invoices,
    this.currentUserId = '',
    this.onApproveAndPost,
    this.onNoteIssued,
    this.onNewDraft,
    this.invoicingController,
  });

  final List<SalesInvoice>? invoices;
  final String currentUserId;
  final ValueChanged<SalesInvoice>? onApproveAndPost;
  final ValueChanged<AdjustmentNote>? onNoteIssued;
  final ValueChanged<SalesInvoice>? onNewDraft;
  final InvoicingController? invoicingController;

  @override
  State<InvoicingScreen> createState() => _InvoicingScreenState();
}

class _InvoicingScreenState extends State<InvoicingScreen> {
  late List<SalesInvoice> _invoices;
  InvoicingController? _controller;
  bool _ownsController = false;
  int _selectedIndex = 0;
  bool _isPosting = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _statusFilter;
  int _pageSize = 20;

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';

  bool get _hasActiveFilters =>
      _searchQuery.trim().isNotEmpty || (_statusFilter != null && _statusFilter!.isNotEmpty);

  List<SalesInvoice> get _visibleInvoices {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _invoices;
    return _invoices
        .where((invoice) => invoice.invoiceNumber.toLowerCase().contains(q))
        .toList(growable: false);
  }

  SalesInvoice get _invoice => _visibleInvoices[_selectedIndex];

  @override
  void initState() {
    super.initState();
    if (widget.invoices == null) {
      _ownsController = widget.invoicingController == null;
      _controller = widget.invoicingController ?? sl<InvoicingController>();
    } else {
      _controller = widget.invoicingController;
    }
    _invoices = List.of(widget.invoices ?? const []);
    if (widget.invoices == null) {
      _loadFirstPage();
    }
  }

  void _loadFirstPage() {
    _controller!.load(page: 1, pageSize: _pageSize, status: _statusFilter);
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _statusFilter = null;
      _selectedIndex = 0;
    });
    if (widget.invoices == null) _loadFirstPage();
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (_ownsController) _controller?.close();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant InvoicingScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.invoices, widget.invoices) &&
        widget.invoices != null) {
      _invoices = List.of(widget.invoices!);
      if (_invoices.isEmpty) {
        _selectedIndex = 0;
      } else {
        _selectedIndex = _selectedIndex.clamp(0, _invoices.length - 1);
      }
      _isPosting = false;
    }
  }

  String _formatApiError(ApiError error) {
    final code = error.code?.toString();
    final status = error.statusCode;
    final prefix = status != null || (code != null && code.isNotEmpty)
        ? '${status ?? ''}${status != null && code != null ? ' ' : ''}${code ?? ''}'
        : '';
    return [
      if (prefix.trim().isNotEmpty) prefix.trim(),
      error.message,
      if (error.correlationId != null && error.correlationId!.isNotEmpty)
        '${_isArabic ? 'معرّف الارتباط' : 'Correlation ID'}: ${error.correlationId}',
    ].join(' ');
  }

  SalesInvoice _fromViewModel(SalesInvoiceViewModel invoice) {
    final places = CurrencyPlaces.placesFor(invoice.currency);
    InvoiceCommercialStatus commercialStatus = InvoiceCommercialStatus.draft;
    if (invoice.commercialStatus == CommercialStatus.commercialPosted ||
        invoice.commercialStatus == CommercialStatus.approved) {
      commercialStatus = InvoiceCommercialStatus.commercialPosted;
    }
    final accountingStatus = switch (invoice.accountingStatus) {
      AccountingStatus.posted => InvoiceAccountingStatus.posted,
      AccountingStatus.reconciliationRequired =>
        InvoiceAccountingStatus.reconciliationRequired,
      _ => InvoiceAccountingStatus.pending,
    };
    return SalesInvoice(
      id: invoice.id,
      customerId: invoice.customerId,
      invoiceNumber: invoice.invoiceNumber?.isNotEmpty == true
          ? invoice.invoiceNumber!
          : invoice.id,
      orderNumber: invoice.orderId,
      customerNameEn: invoice.customerId,
      customerNameAr: invoice.customerId,
      createdBy: invoice.createdBy,
      commercialStatus: commercialStatus,
      accountingStatus: accountingStatus,
      subtotal: invoice.subtotal.roundToPlaces(places),
      taxTotal: invoice.taxTotal.roundToPlaces(places),
      grandTotal: invoice.total.roundToPlaces(places),
      currency: invoice.currency,
      issueDate: '',
      lines: invoice.lines
          .map(
            (line) => InvoiceLine(
              sku: line.productId,
              nameEn: line.productId,
              nameAr: line.productId,
              quantity: line.quantity,
              unitPrice: line.unitPrice.roundToPlaces(places),
              taxAmount: line.tax.roundToPlaces(places),
              lineTotal: line.netAmount.roundToPlaces(places),
            ),
          )
          .toList(growable: false),
      notes: const [],
    );
  }

  String? _findControllerInvoiceId(SalesInvoice invoice) =>
      invoice.id.isEmpty ? null : invoice.id;

  void _newDraft() {
    if (_controller == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isArabic
                ? 'تعذر إنشاء المسودة: لا يتوفر موصل الفواتير.'
                : 'Draft not created: invoicing controller is unavailable.',
          ),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isArabic
              ? 'لا يمكن إنشاء مسودة ببيانات ناقصة. يلزم عميل وأمر وسطور عمل فعلية.'
              : 'Draft not created. A real customer, order, and invoice lines are required.',
        ),
      ),
    );
  }

  Future<void> _approveAndPost() async {
    final invoice = _invoice;
    if (_isPosting || !invoice.canApproveAndPost(widget.currentUserId)) return;
    setState(() => _isPosting = true);
    if (_controller != null &&
        _findControllerInvoiceId(invoice) != null) {
      final id = _findControllerInvoiceId(invoice)!;
      final result = await _controller!.approve(id, widget.currentUserId);
      if (!mounted) return;
      setState(() => _isPosting = false);
      if (result is CommandSuccess<SalesInvoiceViewModel>) {
        final updated = _fromViewModel(result.result);
        setState(() {
          _invoices[_selectedIndex] = updated;
        });
        widget.onApproveAndPost?.call(updated);
      } else if (result is CommandFailure<SalesInvoiceViewModel>) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_formatApiError(result.error))));
      }
      return;
    }
    if (!mounted) return;
    setState(() => _isPosting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isArabic
              ? 'تعذر الاعتماد: لا يتوفر موصل الفواتير أو معرّف فاتورة صالح.'
              : 'Cannot approve: invoicing controller or valid invoice ID is unavailable.',
        ),
      ),
    );
  }

  Future<void> _issueNote(AdjustmentNoteType type) async {
    final invoice = _invoice;
    final isCredit = type == AdjustmentNoteType.creditNote;
    final places = CurrencyPlaces.placesFor(invoice.currency);
    final maximum = isCredit
        ? invoice.remainingCreditAmount
        : DecimalMoney.zero(places: places);
    var amountText = isCredit ? '1200' : '850';
    final formKey = GlobalKey<FormState>();
    final amount = await showDialog<DecimalMoney>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          isCredit
              ? (_isArabic ? 'إصدار إشعار دائن' : 'Issue Credit Note')
              : (_isArabic ? 'إصدار إشعار مدين' : 'Issue Debit Note'),
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            key: ValueKey(
              isCredit ? 'credit-note-amount' : 'debit-note-amount',
            ),
            initialValue: amountText,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (value) => amountText = value,
            decoration: InputDecoration(
              labelText: _isArabic ? 'المبلغ' : 'Amount',
              helperText: isCredit
                  ? (_isArabic
                        ? 'الحد المتبقي: ${_formatMoney(maximum, invoice.currency)} ${invoice.currency}'
                        : 'Remaining limit: ${_formatMoney(maximum, invoice.currency)} ${invoice.currency}')
                  : null,
            ),
            validator: (value) {
              DecimalMoney? parsed;
              try {
                parsed = DecimalMoney.parse(
                  value?.trim() ?? '',
                  places: places,
                );
              } catch (_) {
                parsed = null;
              }
              if (parsed == null || parsed.isNegative || parsed.isZero) {
                return _isArabic
                    ? 'أدخل مبلغًا أكبر من صفر.'
                    : 'Enter an amount greater than zero.';
              }
              if (isCredit && maximum < parsed) {
                return _isArabic
                    ? 'لا يمكن أن يتجاوز الإشعار الدائن إجمالي الفاتورة المتبقي.'
                    : 'Credit notes cannot exceed the remaining invoice total.';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(_isArabic ? 'إلغاء' : 'Cancel'),
          ),
          FilledButton(
            key: const ValueKey('confirm-note-issue'),
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(
                  dialogContext,
                  DecimalMoney.parse(amountText, places: places),
                );
              }
            },
            child: Text(_isArabic ? 'إصدار' : 'Issue'),
          ),
        ],
      ),
    );
    if (amount == null || !mounted) return;

    final note = AdjustmentNote(
      noteNumber:
          '${isCredit ? 'CN' : 'DN'}-2026-${(_invoice.notes.length + 42).toString().padLeft(5, '0')}',
      type: type,
      amount: amount,
      currency: _invoice.currency,
      reasonEn: isCredit
          ? 'Approved additional discount adjustment'
          : 'Additional shipping and handling fee',
      reasonAr: isCredit ? 'تسوية خصم إضافي معتمد' : 'رسوم شحن ومناولة إضافية',
    );
    if (_controller != null &&
        invoice.id.isNotEmpty &&
        invoice.customerId.isNotEmpty) {
      if (isCredit) {
        final request = api.CreateCreditNoteRequest(
          creditNote: api.CreditNote(
            customerId: invoice.customerId,
            originalInvoiceId: invoice.id,
            currency: invoice.currency,
            creditNoteNumber: '',
            total: amount.toPlainString(),
            lines: const [],
          ),
          original: api.SalesInvoice(
            id: invoice.id,
            customerId: invoice.customerId,
            orderId: invoice.orderNumber,
            invoiceNumber: invoice.invoiceNumber,
            currency: invoice.currency,
            subtotal: invoice.subtotal.toPlainString(),
            discountTotal: '0',
            taxTotal: invoice.taxTotal.toPlainString(),
            total: invoice.grandTotal.toPlainString(),
            lines: const [],
          ),
        );
        final result = await _controller!.issueCreditNote(request);
        if (!mounted) return;
        if (result is! CommandSuccess<CreditNote>) {
          if (result is CommandFailure<CreditNote>) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(_formatApiError(result.error))),
            );
          }
          return;
        }
        final serverNote = result.result;
        if (serverNote.creditNoteNumber.isNotEmpty) {
          final serverNoteModel = note.copyWithNumber(
            serverNote.creditNoteNumber,
          );
          setState(() {
            _invoices[_selectedIndex] = _invoice.copyWith(
              notes: [..._invoice.notes, serverNoteModel],
            );
          });
        } else {
          setState(() {
            _invoices[_selectedIndex] = _invoice.copyWith(
              notes: [..._invoice.notes, note],
            );
          });
        }
      } else {
        final result = await _controller!.issueDebitNote(
          api.DebitNote(
            customerId: invoice.customerId,
            originalInvoiceId: invoice.id,
            currency: invoice.currency,
            debitNoteNumber: '',
            total: amount.toPlainString(),
            lines: const [],
          ),
        );
        if (!mounted) return;
        if (result is! CommandSuccess<DebitNote>) {
          if (result is CommandFailure<DebitNote>) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(_formatApiError(result.error))),
            );
          }
          return;
        }
        final serverNote = result.result;
        final serverNoteModel = serverNote.debitNoteNumber.isNotEmpty
            ? note.copyWithNumber(serverNote.debitNoteNumber)
            : note;
        setState(() {
          _invoices[_selectedIndex] = _invoice.copyWith(
            notes: [..._invoice.notes, serverNoteModel],
          );
        });
      }
      widget.onNoteIssued?.call(note);
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isArabic
              ? 'تعذر إصدار الإشعار: لا يتوفر موصل الفواتير أو معرّف فاتورة/عميل صالح.'
              : 'Cannot issue adjustment note: invoicing controller or valid invoice/customer ID is unavailable.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 960;
    if (widget.invoices == null) {
      return BlocBuilder<
        InvoicingController,
        PagedState<SalesInvoiceViewModel>
      >(
        bloc: _controller!,
        builder: (context, state) {
          if (state is PagedLoadingFirstPage<SalesInvoiceViewModel>) {
            return SafeArea(child: _buildShell(tokens, isWide, isLoading: true));
          }
          if (state is PagedFailure<SalesInvoiceViewModel> &&
              state.previousData == null) {
            return SafeArea(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(tokens.spacing.medium),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SalesNoticeBanner(
                        key: const ValueKey('invoices-error'),
                        title: _isArabic
                            ? 'تعذر تحميل الفواتير'
                            : 'Unable to load invoices',
                        message: _formatApiError(state.error),
                        tone: SalesStatusTone.danger,
                      ),
                      SizedBox(height: tokens.spacing.small),
                      OutlinedButton(
                        onPressed: _loadFirstPage,
                        child: Text(_isArabic ? 'إعادة المحاولة' : 'Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          final items = switch (state) {
            PagedSuccess<SalesInvoiceViewModel>(:final items) => items,
            PagedLoadingNextPage<SalesInvoiceViewModel>(:final items) => items,
            PagedRefreshing<SalesInvoiceViewModel>(:final items) => items,
            PagedFailure<SalesInvoiceViewModel>(:final previousData) =>
              previousData?.items ?? const <SalesInvoiceViewModel>[],
            _ => const <SalesInvoiceViewModel>[],
          };
          final pageInfo = switch (state) {
            PagedSuccess<SalesInvoiceViewModel>() => (
              page: state.page,
              pageSize: state.pageSize,
              total: state.total,
            ),
            PagedLoadingNextPage<SalesInvoiceViewModel>() => (
              page: state.page,
              pageSize: state.pageSize,
              total: state.total,
            ),
            PagedRefreshing<SalesInvoiceViewModel>() => (
              page: state.page,
              pageSize: state.pageSize,
              total: state.total,
            ),
            PagedFailure<SalesInvoiceViewModel>(:final previousData) =>
              previousData == null
                  ? null
                  : (
                      page: previousData.page,
                      pageSize: previousData.pageSize,
                      total: previousData.total,
                    ),
            _ => null,
          };
          _invoices = items.map(_fromViewModel).toList(growable: false);
          if (_selectedIndex >= _visibleInvoices.length) {
            _selectedIndex = _visibleInvoices.isEmpty ? 0 : _visibleInvoices.length - 1;
          }
          return SafeArea(
            child: _buildShell(
              tokens,
              isWide,
              state: state,
              pageInfo: pageInfo,
              isLoadingNext: state is PagedLoadingNextPage<SalesInvoiceViewModel>,
              loadError: state is PagedFailure<SalesInvoiceViewModel>
                  ? _formatApiError(state.error)
                  : null,
            ),
          );
        },
      );
    }
    if (_invoices.isEmpty) {
      return SafeArea(
        child: _buildShell(tokens, isWide),
      );
    }
    return SafeArea(child: _buildShell(tokens, isWide));
  }

  Widget _buildShell(
    SalesThemeTokens tokens,
    bool isWide, {
    PagedState<SalesInvoiceViewModel>? state,
    ({int page, int pageSize, int total})? pageInfo,
    bool isLoading = false,
    bool isLoadingNext = false,
    String? loadError,
  }) {
    final visible = _visibleInvoices;
    final selected = visible.isEmpty ? null : visible[_selectedIndex.clamp(0, visible.length - 1)];
    final isArabic = _isArabic;
    final hasActive = _hasActiveFilters;
    final isEmpty = !isLoading && _invoices.isEmpty && !hasActive;
    final noResults = !isLoading && visible.isEmpty && hasActive;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: SalesLayout.maxContentWidth),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(tokens.spacing.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PageHeading(isArabic: isArabic, onNewDraft: _newDraft),
              SizedBox(height: tokens.spacing.medium),
              _InvoiceFiltersBar(
                searchController: _searchController,
                searchQuery: _searchQuery,
                statusFilter: _statusFilter,
                pageSize: _pageSize,
                isArabic: isArabic,
                onSearchChanged: (value) => setState(() {
                  _searchQuery = value;
                  _selectedIndex = 0;
                }),
                onStatusChanged: (value) {
                  setState(() {
                    _statusFilter = value;
                    _selectedIndex = 0;
                  });
                  if (widget.invoices == null) _loadFirstPage();
                },
                onPageSizeChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _pageSize = value;
                    _selectedIndex = 0;
                  });
                  if (widget.invoices == null) _loadFirstPage();
                },
                onReset: _resetFilters,
              ),
              SizedBox(height: tokens.spacing.medium),
              if (isLoading)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator(key: ValueKey('invoices-loading'))),
                )
              else if (isEmpty)
                SalesNoticeBanner(
                  key: const ValueKey('invoices-empty'),
                  title: isArabic ? 'لا توجد فواتير بعد' : 'No invoices yet',
                  message: isArabic
                      ? 'ستظهر الفواتير هنا عند إنشائها.'
                      : 'Invoices will appear here once they are created.',
                  tone: SalesStatusTone.info,
                )
              else if (noResults)
                SalesNoticeBanner(
                  key: const ValueKey('invoices-no-results'),
                  title: isArabic ? 'لا توجد نتائج مطابقة' : 'No matching invoices',
                  message: isArabic
                      ? 'لا توجد فواتير تطابق البحث أو عوامل التصفية الحالية. البحث النصي يطابق رقم الفاتورة في الصفحة الحالية فقط.'
                      : 'No invoices match the current search/filters. Text search matches invoice number on the current page only.',
                  tone: SalesStatusTone.warning,
                  action: TextButton(
                    key: const ValueKey('invoices-reset-filters'),
                    onPressed: _resetFilters,
                    child: Text(isArabic ? 'إعادة تعيين عوامل التصفية' : 'Reset filters'),
                  ),
                )
              else ...[
                if (loadError != null)
                  Padding(
                    padding: EdgeInsets.only(bottom: tokens.spacing.small),
                    child: SalesNoticeBanner(
                      key: const ValueKey('invoices-page-error'),
                      title: isArabic ? 'تعذر تحديث القائمة' : 'Could not refresh list',
                      message: loadError,
                      tone: SalesStatusTone.danger,
                    ),
                  ),
                _InvoiceList(
                  invoices: visible,
                  selectedIndex: _selectedIndex.clamp(0, visible.isEmpty ? 0 : visible.length - 1),
                  isArabic: isArabic,
                  onSelect: (index) => setState(() => _selectedIndex = index),
                ),
                if (widget.invoices == null && pageInfo != null) ...[
                  SizedBox(height: tokens.spacing.small),
                  _PaginationBar(
                    keyPrefix: 'invoices',
                    page: pageInfo.page,
                    pageSize: pageInfo.pageSize,
                    total: pageInfo.total,
                    isArabic: isArabic,
                    isLoading: isLoadingNext,
                    onPrevious: _controller?.loadPreviousPage,
                    onNext: _controller?.loadNextPage,
                  ),
                ],
                SizedBox(height: tokens.spacing.medium),
                if (selected != null) ...[
                  _InvoiceHeader(invoice: selected, isArabic: isArabic),
                  SizedBox(height: tokens.spacing.medium),
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 7,
                          child: _InvoiceDetails(invoice: selected, isArabic: isArabic),
                        ),
                        SizedBox(width: tokens.spacing.medium),
                        Expanded(
                          flex: 4,
                          child: _InvoiceActions(
                            invoice: selected,
                            currentUserId: widget.currentUserId,
                            isArabic: isArabic,
                            isPosting: _isPosting,
                            onApprove: _approveAndPost,
                            onCreditNote: () => _issueNote(AdjustmentNoteType.creditNote),
                            onDebitNote: () => _issueNote(AdjustmentNoteType.debitNote),
                          ),
                        ),
                      ],
                    )
                  else ...[
                    _InvoiceDetails(invoice: selected, isArabic: isArabic),
                    SizedBox(height: tokens.spacing.medium),
                    _InvoiceActions(
                      invoice: selected,
                      currentUserId: widget.currentUserId,
                      isArabic: isArabic,
                      isPosting: _isPosting,
                      onApprove: _approveAndPost,
                      onCreditNote: () => _issueNote(AdjustmentNoteType.creditNote),
                      onDebitNote: () => _issueNote(AdjustmentNoteType.debitNote),
                    ),
                  ],
                ],
              ],
              SizedBox(height: tokens.spacing.medium),
              _InvoiceLinks(isArabic: isArabic),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageHeading extends StatelessWidget {
  const _PageHeading({required this.isArabic, required this.onNewDraft});

  final bool isArabic;
  final VoidCallback onNewDraft;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: tokens.spacing.medium,
      runSpacing: tokens.spacing.small,
      children: [
        Text(
          isArabic
              ? 'الفواتير وإشعارات التسوية'
              : 'Invoices & Adjustment Notes',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        FilledButton.icon(
          key: const ValueKey('invoicing-new-draft'),
          onPressed: onNewDraft,
          icon: const Icon(Icons.add),
          label: Text(isArabic ? 'مسودة فاتورة جديدة' : 'New Invoice Draft'),
        ),
      ],
    );
  }
}

class _InvoiceList extends StatelessWidget {
  const _InvoiceList({
    required this.invoices,
    required this.selectedIndex,
    required this.isArabic,
    required this.onSelect,
  });

  final List<SalesInvoice> invoices;
  final int selectedIndex;
  final bool isArabic;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final tableWidth = constraints.maxWidth < 760
            ? 760.0
            : constraints.maxWidth;
        return Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: tableWidth,
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.all(tokens.spacing.smallMedium),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(isArabic ? 'الفاتورة' : 'Invoice'),
                        ),
                        Expanded(child: Text(isArabic ? 'العميل' : 'Customer')),
                        Expanded(
                          child: Text(
                            isArabic ? 'الحالة التجارية' : 'Commercial Status',
                          ),
                        ),
                        Expanded(
                          child: Text(
                            isArabic ? 'الحالة المحاسبية' : 'Accounting Status',
                          ),
                        ),
                        Text(isArabic ? 'الإجمالي' : 'Total'),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  for (var index = 0; index < invoices.length; index++)
                    InkWell(
                      key: ValueKey(
                        'invoice-select-${invoices[index].invoiceNumber}',
                      ),
                      onTap: () => onSelect(index),
                      child: Container(
                        color: selectedIndex == index
                            ? tokens.colors.infoBg.withValues(alpha: 0.5)
                            : null,
                        padding: EdgeInsets.all(tokens.spacing.smallMedium),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                invoices[index].invoiceNumber,
                                style: tokens.numericStyle,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                invoices[index].customerName(isArabic),
                              ),
                            ),
                            Expanded(
                              child: _commercialBadge(
                                invoices[index].commercialStatus,
                                isArabic,
                              ),
                            ),
                            Expanded(
                              child: _accountingBadge(
                                invoices[index].accountingStatus,
                                isArabic,
                              ),
                            ),
                            Text(
                              '${_formatMoney(invoices[index].grandTotal, invoices[index].currency)} ${invoices[index].currency}',
                              style: tokens.numericStyle,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _InvoiceHeader extends StatelessWidget {
  const _InvoiceHeader({required this.invoice, required this.isArabic});

  final SalesInvoice invoice;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.medium),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: tokens.spacing.medium,
          runSpacing: tokens.spacing.small,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  invoice.invoiceNumber,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  '${isArabic ? 'أمر البيع' : 'Order'} ${invoice.orderNumber} · ${invoice.customerName(isArabic)}',
                ),
              ],
            ),
            Wrap(
              spacing: tokens.spacing.medium,
              runSpacing: tokens.spacing.small,
              children: [
                _StatusGroup(
                  title: isArabic ? 'الحالة التجارية' : 'Commercial status',
                  badge: _commercialBadge(invoice.commercialStatus, isArabic),
                ),
                _StatusGroup(
                  title: isArabic ? 'الحالة المحاسبية' : 'Accounting status',
                  badge: _accountingBadge(invoice.accountingStatus, isArabic),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusGroup extends StatelessWidget {
  const _StatusGroup({required this.title, required this.badge});

  final String title;
  final Widget badge;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [Text(title), const SizedBox(height: 4), badge],
  );
}

Widget _commercialBadge(InvoiceCommercialStatus status, bool isArabic) {
  final posted = status == InvoiceCommercialStatus.commercialPosted;
  return SalesStatusBadge(
    label: posted
        ? (isArabic ? 'مُرحّل تجاريًا' : 'COMMERCIAL_POSTED')
        : (isArabic ? 'مسودة' : 'DRAFT'),
    tone: posted ? SalesStatusTone.success : SalesStatusTone.warning,
  );
}

Widget _accountingBadge(InvoiceAccountingStatus status, bool isArabic) {
  final label = switch (status) {
    InvoiceAccountingStatus.pending => isArabic ? 'قيد الانتظار' : 'PENDING',
    InvoiceAccountingStatus.posted => isArabic ? 'مُرحّل' : 'POSTED',
    InvoiceAccountingStatus.reconciliationRequired =>
      isArabic ? 'تتطلب المطابقة' : 'RECONCILIATION_REQUIRED',
  };
  final tone = switch (status) {
    InvoiceAccountingStatus.pending => SalesStatusTone.pending,
    InvoiceAccountingStatus.posted => SalesStatusTone.success,
    InvoiceAccountingStatus.reconciliationRequired =>
      SalesStatusTone.reconciliationRequired,
  };
  return SalesStatusBadge(label: label, tone: tone);
}

class _InvoiceDetails extends StatelessWidget {
  const _InvoiceDetails({required this.invoice, required this.isArabic});

  final SalesInvoice invoice;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: EdgeInsets.all(tokens.spacing.medium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isArabic ? 'بنود الفاتورة' : 'Invoice Lines',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                for (final line in invoice.lines)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(line.name(isArabic)),
                    subtitle: Text('${line.sku} · ${line.quantity}'),
                    trailing: Text(
                      '${_formatMoney(line.lineTotal, invoice.currency)} ${invoice.currency}',
                      style: tokens.numericStyle,
                    ),
                  ),
                if (invoice.lines.isEmpty)
                  Text(
                    isArabic ? 'لا توجد بنود بعد.' : 'No invoice lines yet.',
                  ),
                const Divider(),
                _MetricRow(
                  label: isArabic ? 'المجموع الفرعي' : 'Subtotal',
                  value: invoice.subtotal,
                  currency: invoice.currency,
                ),
                _MetricRow(
                  label: isArabic ? 'إجمالي الضريبة' : 'Total tax',
                  value: invoice.taxTotal,
                  currency: invoice.currency,
                ),
                _MetricRow(
                  label: isArabic ? 'الإجمالي النهائي' : 'Grand total',
                  value: invoice.grandTotal,
                  currency: invoice.currency,
                  bold: true,
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: tokens.spacing.medium),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: EdgeInsets.all(tokens.spacing.medium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isArabic
                      ? 'الإشعارات الدائنة والمدينة'
                      : 'Credit & Debit Notes',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (invoice.notes.isEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: tokens.spacing.small),
                    child: Text(
                      isArabic ? 'لا توجد إشعارات.' : 'No adjustment notes.',
                    ),
                  ),
                for (final note in invoice.notes)
                  ListTile(
                    key: ValueKey('adjustment-${note.noteNumber}'),
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      note.type == AdjustmentNoteType.creditNote
                          ? Icons.remove_circle_outline
                          : Icons.add_circle_outline,
                    ),
                    title: Text(
                      '${note.type == AdjustmentNoteType.creditNote ? (isArabic ? 'إشعار دائن' : 'Credit Note') : (isArabic ? 'إشعار مدين' : 'Debit Note')} · ${note.noteNumber}',
                    ),
                    subtitle: Text(note.reason(isArabic)),
                    trailing: Text(
                      '${_formatMoney(note.amount, note.currency)} ${note.currency}',
                      style: tokens.numericStyle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.value,
    required this.currency,
    this.bold = false,
  });

  final String label;
  final DecimalMoney value;
  final String currency;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = bold ? Theme.of(context).textTheme.titleMedium : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(
            '${_formatMoney(value, currency)} $currency',
            style: SalesThemeTokens.of(context).numericStyle.copyWith(
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _InvoiceActions extends StatelessWidget {
  const _InvoiceActions({
    required this.invoice,
    required this.currentUserId,
    required this.isArabic,
    required this.isPosting,
    required this.onApprove,
    required this.onCreditNote,
    required this.onDebitNote,
  });

  final SalesInvoice invoice;
  final String currentUserId;
  final bool isArabic;
  final bool isPosting;
  final VoidCallback onApprove;
  final VoidCallback onCreditNote;
  final VoidCallback onDebitNote;

  @override
  Widget build(BuildContext context) {
    final canApprove = invoice.canApproveAndPost(currentUserId);
    final isCreator = invoice.createdBy == currentUserId;
    final sodExplanation = isArabic
        ? 'لا يمكنك اعتماد وترحيل فاتورة أنشأتها (فصل المهام).'
        : 'You cannot approve and post an invoice you created (Segregation of Duties).';
    final tokens = SalesThemeTokens.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isArabic ? 'إجراءات الفاتورة' : 'Invoice Actions',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: tokens.spacing.small),
            SalesActionButton(
              key: const ValueKey('invoicing-approve-post'),
              label: isArabic
                  ? 'اعتماد وترحيل تجاري'
                  : 'Approve & Post Invoice',
              icon: Icons.verified_outlined,
              loading: isPosting,
              onPressed: canApprove ? onApprove : null,
              disabledReason: isCreator
                  ? sodExplanation
                  : (isArabic
                        ? 'يتوفر الاعتماد للمسودات فقط.'
                        : 'Only drafts can be approved.'),
              expand: true,
            ),
            if (isCreator) ...[
              SizedBox(height: tokens.spacing.small),
              Text(
                sodExplanation,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            SizedBox(height: tokens.spacing.small),
            SalesActionButton(
              key: const ValueKey('invoicing-issue-credit-note'),
              label: isArabic ? 'إصدار إشعار دائن' : 'Issue Credit Note',
              icon: Icons.remove_circle_outline,
              tone: SalesButtonTone.secondary,
              onPressed:
                  !invoice.remainingCreditAmount.isZero &&
                      !invoice.remainingCreditAmount.isNegative
                  ? onCreditNote
                  : null,
              disabledReason: isArabic
                  ? 'تم استنفاد إجمالي الفاتورة للإشعارات الدائنة.'
                  : 'The invoice total has been fully credited.',
              expand: true,
            ),
            SizedBox(height: tokens.spacing.small),
            SalesActionButton(
              key: const ValueKey('invoicing-issue-debit-note'),
              label: isArabic ? 'إصدار إشعار مدين' : 'Issue Debit Note',
              icon: Icons.add_circle_outline,
              tone: SalesButtonTone.secondary,
              onPressed: onDebitNote,
              expand: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _InvoiceFiltersBar extends StatelessWidget {
  const _InvoiceFiltersBar({
    required this.searchController,
    required this.searchQuery,
    required this.statusFilter,
    required this.pageSize,
    required this.isArabic,
    required this.onSearchChanged,
    required this.onStatusChanged,
    required this.onPageSizeChanged,
    required this.onReset,
  });

  final TextEditingController searchController;
  final String searchQuery;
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
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.smallMedium),
        child: Wrap(
          spacing: tokens.spacing.small,
          runSpacing: tokens.spacing.small,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 280,
              child: TextField(
                key: const ValueKey('invoices-search'),
                controller: searchController,
                onChanged: onSearchChanged,
                decoration: InputDecoration(
                  labelText: isArabic ? 'بحث برقم الفاتورة' : 'Search invoice number',
                  helperText: isArabic
                      ? 'يطابق الصفحة الحالية فقط (واجهة القائمة لا تدعم بحث الخادم).'
                      : 'Matches current page only (list API has no server search).',
                  prefixIcon: const Icon(Icons.search),
                  isDense: true,
                ),
              ),
            ),
            SizedBox(
              width: 380,
              child: DropdownButtonFormField<String?>(
                key: const ValueKey('invoices-status-filter'),
                initialValue: statusFilter,
                isDense: true,
                decoration: InputDecoration(
                  labelText: isArabic ? 'الحالة' : 'Status',
                  isDense: true,
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(isArabic ? 'كل الحالات' : 'All statuses'),
                  ),
                  DropdownMenuItem<String?>(
                    value: 'DRAFT',
                    child: Text(isArabic ? 'مسودة' : 'Draft'),
                  ),
                  DropdownMenuItem<String?>(
                    value: 'COMMERCIAL_POSTED',
                    child: Text(isArabic ? 'مُرحّل تجاريًا' : 'Commercial posted'),
                  ),
                ],
                onChanged: onStatusChanged,
              ),
            ),
            SizedBox(
              width: 140,
              child: DropdownButtonFormField<int>(
                key: const ValueKey('invoices-page-size'),
                initialValue: pageSize,
                isDense: true,
                decoration: InputDecoration(
                  labelText: isArabic ? 'حجم الصفحة' : 'Page size',
                  isDense: true,
                ),
                items: const [10, 20, 50]
                    .map((v) => DropdownMenuItem<int>(value: v, child: Text('$v')))
                    .toList(),
                onChanged: onPageSizeChanged,
              ),
            ),
            TextButton.icon(
              key: const ValueKey('invoices-reset-filters'),
              onPressed: onReset,
              icon: const Icon(Icons.filter_alt_off_outlined),
              label: Text(isArabic ? 'إعادة تعيين' : 'Reset filters'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaginationBar extends StatelessWidget {
  const _PaginationBar({
    required this.keyPrefix,
    required this.page,
    required this.pageSize,
    required this.total,
    required this.isArabic,
    required this.isLoading,
    required this.onPrevious,
    required this.onNext,
  });

  final String keyPrefix;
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
    final label = isArabic
        ? 'صفحة $page من $totalPages · الإجمالي $total'
        : 'Page $page of $totalPages · Total $total';
    return Row(
      children: [
        OutlinedButton(
          key: ValueKey('$keyPrefix-prev-page'),
          onPressed: canPrev ? onPrevious : null,
          child: Text(isArabic ? 'السابق' : 'Previous'),
        ),
        const SizedBox(width: 8),
        OutlinedButton(
          key: ValueKey('$keyPrefix-next-page'),
          onPressed: canNext ? onNext : null,
          child: Text(isArabic ? 'التالي' : 'Next'),
        ),
        const SizedBox(width: 12),
        if (isLoading)
          const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
        if (isLoading) const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            key: ValueKey('$keyPrefix-page-indicator'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

class _InvoiceLinks extends StatelessWidget {
  const _InvoiceLinks({required this.isArabic});

  final bool isArabic;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    children: [
      OutlinedButton.icon(
        key: const ValueKey('invoicing-payments-link'),
        onPressed: () => context.go('/payments'),
        icon: const Icon(Icons.payments_outlined),
        label: Text(isArabic ? 'المدفوعات' : 'Payments'),
      ),
      OutlinedButton.icon(
        key: const ValueKey('invoicing-returns-link'),
        onPressed: () => context.go('/returns'),
        icon: const Icon(Icons.assignment_return_outlined),
        label: Text(isArabic ? 'المرتجعات' : 'Returns'),
      ),
    ],
  );
}

String _formatMoney(DecimalMoney value, String currency) {
  final places = CurrencyPlaces.placesFor(currency);
  final formatted = value.roundToPlaces(places).toPlainString();
  final parts = formatted.split('.');
  final isNegative = parts.first.startsWith('-');
  var digits = parts.first.replaceFirst('-', '');
  final buffer = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) buffer.write(',');
    buffer.write(digits[index]);
  }
  final fraction = parts.length > 1 ? '.${parts.last}' : '';
  return '${isNegative ? '-' : ''}$buffer$fraction';
}
