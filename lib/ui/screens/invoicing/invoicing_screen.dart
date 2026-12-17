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

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';

  SalesInvoice get _invoice => _invoices[_selectedIndex];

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
      _controller!.load();
    }
  }

  @override
  void dispose() {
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
    final number = 'INV-DRAFT-${_invoices.length + 1}';
    final places = 2;
    final draft = SalesInvoice(
      invoiceNumber: number,
      orderNumber: 'SO-2026-00184',
      customerNameEn: 'Al-Nukhba Trading & Contracting Co.',
      customerNameAr: 'شركة النخبة للتجارة والمقاولات',
      createdBy: widget.currentUserId,
      commercialStatus: InvoiceCommercialStatus.draft,
      accountingStatus: InvoiceAccountingStatus.pending,
      subtotal: DecimalMoney.zero(places: places),
      taxTotal: DecimalMoney.zero(places: places),
      grandTotal: DecimalMoney.zero(places: places),
      currency: 'YER',
      issueDate: DateTime.now().toIso8601String().substring(0, 10),
      lines: const [],
      notes: const [],
    );
    setState(() {
      _invoices = [..._invoices, draft];
      _selectedIndex = _invoices.length - 1;
    });
    widget.onNewDraft?.call(draft);
    if (widget.invoicingController != null) {
      _createDraft(draft);
    }
  }

  Future<void> _createDraft(SalesInvoice invoice) async {
    final places = CurrencyPlaces.placesFor(invoice.currency);
    final viewModel = SalesInvoiceViewModel(
      id: '',
      customerId: '',
      orderId: invoice.orderNumber,
      invoiceNumber: invoice.invoiceNumber,
      currency: invoice.currency,
      commercialStatus: CommercialStatus.draft,
      accountingStatus: AccountingStatus.pending,
      subtotal: invoice.subtotal.roundToPlaces(places),
      discountTotal: DecimalMoney.zero(places: places),
      taxTotal: invoice.taxTotal.roundToPlaces(places),
      total: invoice.grandTotal.roundToPlaces(places),
      lines: const [],
      createdBy: widget.currentUserId,
    );
    await _controller!.create(invoice: viewModel, policy: 'delivered');
  }

  Future<void> _approveAndPost() async {
    final invoice = _invoice;
    if (_isPosting || !invoice.canApproveAndPost(widget.currentUserId)) return;
    setState(() => _isPosting = true);
    if (widget.invoicingController != null &&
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
    final updated = invoice.copyWith(
      commercialStatus: InvoiceCommercialStatus.commercialPosted,
      accountingStatus: InvoiceAccountingStatus.pending,
    );
    setState(() {
      _invoices[_selectedIndex] = updated;
      _isPosting = false;
    });
    widget.onApproveAndPost?.call(updated);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isArabic
              ? 'تم ترحيل ${updated.invoiceNumber} تجاريًا.'
              : '${updated.invoiceNumber} commercially posted.',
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
    if (widget.invoicingController != null && invoice.id.isNotEmpty) {
      if (isCredit) {
        final request = api.CreateCreditNoteRequest(
          creditNote: api.CreditNote(
            customerId: '',
            originalInvoiceId: invoice.id,
            currency: invoice.currency,
            creditNoteNumber: '',
            total: amount.toPlainString(),
            lines: const [],
          ),
          original: api.SalesInvoice(
            id: invoice.id,
            customerId: '',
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
            customerId: '',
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
    setState(() {
      _invoices[_selectedIndex] = _invoice.copyWith(
        notes: [..._invoice.notes, note],
      );
    });
    widget.onNoteIssued?.call(note);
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
            return const SafeArea(
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (state is PagedFailure<SalesInvoiceViewModel>) {
            return SafeArea(
              child: Center(
                child: SalesNoticeBanner(
                  title: _isArabic
                      ? 'تعذر تحميل الفواتير'
                      : 'Unable to load invoices',
                  message: _formatApiError(state.error),
                  tone: SalesStatusTone.danger,
                ),
              ),
            );
          }
          if (state is PagedEmpty<SalesInvoiceViewModel>) {
            return SafeArea(
              child: Center(
                child: Text(
                  _isArabic ? 'لا توجد فواتير.' : 'No invoices found',
                ),
              ),
            );
          }
          if (state is PagedSuccess<SalesInvoiceViewModel>) {
            _invoices = state.items.map(_fromViewModel).toList(growable: false);
            if (_selectedIndex >= _invoices.length) {
              _selectedIndex = _invoices.isEmpty ? 0 : _invoices.length - 1;
            }
          }
          if (_invoices.isEmpty) {
            return SafeArea(
              child: Center(
                child: Text(
                  _isArabic ? 'لا توجد فواتير.' : 'No invoices found',
                ),
              ),
            );
          }
          return _buildInvoiceContent(tokens, isWide);
        },
      );
    }
    if (_invoices.isEmpty) {
      return SafeArea(
        child: Center(
          child: Text(_isArabic ? 'لا توجد فواتير.' : 'No invoices found'),
        ),
      );
    }
    return _buildInvoiceContent(tokens, isWide);
  }

  Widget _buildInvoiceContent(SalesThemeTokens tokens, bool isWide) {
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: SalesLayout.maxContentWidth,
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(tokens.spacing.medium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _PageHeading(isArabic: _isArabic, onNewDraft: _newDraft),
                SizedBox(height: tokens.spacing.medium),
                _InvoiceList(
                  invoices: _invoices,
                  selectedIndex: _selectedIndex,
                  isArabic: _isArabic,
                  onSelect: (index) => setState(() => _selectedIndex = index),
                ),
                SizedBox(height: tokens.spacing.medium),
                _InvoiceHeader(invoice: _invoice, isArabic: _isArabic),
                SizedBox(height: tokens.spacing.medium),
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 7,
                        child: _InvoiceDetails(
                          invoice: _invoice,
                          isArabic: _isArabic,
                        ),
                      ),
                      SizedBox(width: tokens.spacing.medium),
                      Expanded(
                        flex: 4,
                        child: _InvoiceActions(
                          invoice: _invoice,
                          currentUserId: widget.currentUserId,
                          isArabic: _isArabic,
                          isPosting: _isPosting,
                          onApprove: _approveAndPost,
                          onCreditNote: () =>
                              _issueNote(AdjustmentNoteType.creditNote),
                          onDebitNote: () =>
                              _issueNote(AdjustmentNoteType.debitNote),
                        ),
                      ),
                    ],
                  )
                else ...[
                  _InvoiceDetails(invoice: _invoice, isArabic: _isArabic),
                  SizedBox(height: tokens.spacing.medium),
                  _InvoiceActions(
                    invoice: _invoice,
                    currentUserId: widget.currentUserId,
                    isArabic: _isArabic,
                    isPosting: _isPosting,
                    onApprove: _approveAndPost,
                    onCreditNote: () =>
                        _issueNote(AdjustmentNoteType.creditNote),
                    onDebitNote: () => _issueNote(AdjustmentNoteType.debitNote),
                  ),
                ],
                SizedBox(height: tokens.spacing.medium),
                _InvoiceLinks(isArabic: _isArabic),
              ],
            ),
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
