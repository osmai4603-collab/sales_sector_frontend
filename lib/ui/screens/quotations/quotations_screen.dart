import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_api/sales_api.dart';

import '../../../application/core/application_core.dart';
import '../../../application/features/features.dart';
import '../../../application/models/models.dart';
import '../../../core/di/injection.dart';
import '../../../core/themes/design_tokens.dart';
import '../../../core/utils/currency_places.dart';
import '../../../core/utils/decimal_money.dart';
import '../../../core/widgets/sales_action_button.dart';
import '../../../core/widgets/sales_monetary_field.dart';
import '../../../core/widgets/sales_notice_banner.dart';
import '../../../core/widgets/sales_status_badge.dart';
import '../../widgets/dirty_form_guard.dart';

enum _QuotationFilter {
  all,
  draft,
  confirmed,
  sent,
  converted,
  expired,
  cancelled,
}

class QuotationsScreen extends StatefulWidget {
  const QuotationsScreen({super.key, this.dirtyFormGuard, this.controller});

  final DirtyFormGuard? dirtyFormGuard;
  final QuotationsController? controller;

  @override
  State<QuotationsScreen> createState() => _QuotationsScreenState();
}

class _QuotationsScreenState extends State<QuotationsScreen> {
  late final DirtyFormGuard _dirtyFormGuard;
  late final bool _ownsDirtyFormGuard;
  late final QuotationsController _controller;
  late final bool _ownsController;
  _QuotationFilter _filter = _QuotationFilter.all;
  String? _selectedId;
  String? _notice;
  bool _commandInProgress = false;

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';

  @override
  void initState() {
    super.initState();
    _ownsDirtyFormGuard = widget.dirtyFormGuard == null;
    _dirtyFormGuard = widget.dirtyFormGuard ?? DirtyFormGuard();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? sl<QuotationsController>();
    _controller.load();
  }

  @override
  void dispose() {
    _dirtyFormGuard.markDirty(false);
    if (_ownsDirtyFormGuard) _dirtyFormGuard.dispose();
    if (_ownsController) _controller.close();
    super.dispose();
  }

  List<QuotationViewModel> _visible(List<QuotationViewModel> quotations) {
    return quotations
        .where((quotation) {
          final status = quotation.status.toLowerCase();
          return switch (_filter) {
            _QuotationFilter.all => true,
            _QuotationFilter.draft => status == 'draft',
            _QuotationFilter.confirmed => status == 'confirmed',
            _QuotationFilter.sent => status == 'sent',
            _QuotationFilter.converted => status == 'converted',
            _QuotationFilter.expired => status == 'expired',
            _QuotationFilter.cancelled => status == 'cancelled',
          };
        })
        .toList(growable: false);
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    final utc = date.toUtc();
    return '${utc.year.toString().padLeft(4, '0')}-${utc.month.toString().padLeft(2, '0')}-${utc.day.toString().padLeft(2, '0')}';
  }

  String _statusLabel(String status) {
    if (_isArabic) {
      return switch (status.toLowerCase()) {
        'draft' => 'مسودة',
        'sent' => 'مرسل',
        'confirmed' => 'مؤكد',
        'expired' => 'منتهي',
        'cancelled' => 'ملغى',
        'converted' => 'محول',
        _ => status,
      };
    }
    return status.isEmpty ? '-' : status;
  }

  SalesStatusTone _statusTone(String status) => switch (status.toLowerCase()) {
    'confirmed' || 'converted' => SalesStatusTone.success,
    'expired' || 'cancelled' => SalesStatusTone.danger,
    _ => SalesStatusTone.pending,
  };

  String _formatError(ApiError error) {
    final code = error.code?.toString();
    final correlation = error.correlationId;
    final parts = <String>[
      if (code != null && code.isNotEmpty) '$code ',
      error.message,
      if (correlation != null && correlation.isNotEmpty)
        '${_isArabic ? 'معرّف الارتباط' : 'Correlation ID'}: $correlation',
    ];
    return parts.join(' ');
  }

  Future<void> _runCommand(
    Future<CommandState<QuotationViewModel>> Function() action,
  ) async {
    if (_commandInProgress) return;
    setState(() => _commandInProgress = true);
    final result = await action();
    if (!mounted) return;
    setState(() => _commandInProgress = false);
    if (result is CommandSuccess<QuotationViewModel>) {
      _dirtyFormGuard.markDirty(false);
      setState(
        () =>
            _notice = _isArabic ? 'تمت العملية بنجاح.' : 'Operation completed.',
      );
    } else if (result is CommandFailure<QuotationViewModel>) {
      setState(() => _notice = _formatError(result.error));
    }
  }

  Future<void> _createQuotation() async {
    _dirtyFormGuard.markDirty(true);
    final input = await showDialog<CreateQuotationInput>(
      context: context,
      builder: (_) => const _QuotationEditorDialog(),
    );
    if (input == null) {
      _dirtyFormGuard.markDirty(false);
      return;
    }
    await _runCommand(() => _controller.create(input));
  }

  Future<void> _editQuotation(QuotationViewModel quotation) async {
    _dirtyFormGuard.markDirty(true);
    final input = await showDialog<CreateQuotationInput>(
      context: context,
      builder: (_) => _QuotationEditorDialog(quotation: quotation),
    );
    if (input == null) {
      _dirtyFormGuard.markDirty(false);
      return;
    }
    await _runCommand(() => _controller.update(quotation.id, input));
  }

  Future<void> _navigateToCustomers() async {
    if (!await _dirtyFormGuard.confirmExit(context)) return;
    _dirtyFormGuard.markDirty(false);
    if (mounted) context.go('/customers');
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    return BlocBuilder<QuotationsController, PagedState<QuotationViewModel>>(
      bloc: _controller,
      builder: (context, pagedState) {
        final quotations = pagedState is PagedSuccess<QuotationViewModel>
            ? pagedState.items
            : pagedState is PagedEmpty<QuotationViewModel>
            ? const <QuotationViewModel>[]
            : pagedState is PagedFailure<QuotationViewModel> &&
                  pagedState.previousData != null
            ? pagedState.previousData!.items
            : const <QuotationViewModel>[];
        final visible = _visible(quotations);
        if (_selectedId == null && visible.isNotEmpty) {
          _selectedId = visible.first.id;
        }
        QuotationViewModel? selected;
        for (final quotation in visible) {
          if (quotation.id == _selectedId) {
            selected = quotation;
            break;
          }
        }
        selected ??= visible.isEmpty ? null : visible.first;

        return SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(tokens.spacing.medium),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: SalesLayout.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: tokens.spacing.small,
                    children: [
                      Text(
                        _isArabic ? 'عروض الأسعار' : 'Quotations',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      TextButton.icon(
                        key: const ValueKey('quotations-customers-link'),
                        onPressed: _navigateToCustomers,
                        icon: const Icon(Icons.people_outline),
                        label: Text(_isArabic ? 'العملاء' : 'Customers'),
                      ),
                      FilledButton.icon(
                        key: const ValueKey('quotation-new-button'),
                        onPressed: _commandInProgress ? null : _createQuotation,
                        icon: const Icon(Icons.add),
                        label: Text(_isArabic ? 'عرض جديد' : 'New quotation'),
                      ),
                    ],
                  ),
                  SizedBox(height: tokens.spacing.medium),
                  if (pagedState is PagedLoadingFirstPage<QuotationViewModel>)
                    const LinearProgressIndicator()
                  else if (pagedState is PagedFailure<QuotationViewModel>)
                    SalesNoticeBanner(
                      title: _isArabic
                          ? 'تعذر تحميل العروض'
                          : 'Unable to load quotations',
                      message: _formatError(pagedState.error),
                      tone: SalesStatusTone.danger,
                    ),
                  if (_notice != null)
                    Padding(
                      padding: EdgeInsets.only(bottom: tokens.spacing.small),
                      child: SalesNoticeBanner(
                        title: _isArabic ? 'نتيجة العملية' : 'Operation result',
                        message: _notice!,
                        tone: _notice!.contains(' ')
                            ? SalesStatusTone.info
                            : SalesStatusTone.success,
                      ),
                    ),
                  Wrap(
                    spacing: tokens.spacing.small,
                    children: _QuotationFilter.values.map((filter) {
                      final label = switch (filter) {
                        _QuotationFilter.all => _isArabic ? 'الكل' : 'All',
                        _QuotationFilter.draft => _isArabic ? 'مسودة' : 'Draft',
                        _QuotationFilter.confirmed =>
                          _isArabic ? 'مؤكد' : 'Confirmed',
                        _QuotationFilter.sent => _isArabic ? 'مرسل' : 'Sent',
                        _QuotationFilter.converted =>
                          _isArabic ? 'محول' : 'Converted',
                        _QuotationFilter.expired =>
                          _isArabic ? 'منتهي' : 'Expired',
                        _QuotationFilter.cancelled =>
                          _isArabic ? 'ملغى' : 'Cancelled',
                      };
                      return ChoiceChip(
                        label: Text(label),
                        selected: _filter == filter,
                        onSelected: (_) => setState(() {
                          _filter = filter;
                          _selectedId = null;
                          _notice = null;
                        }),
                      );
                    }).toList(),
                  ),
                  SizedBox(height: tokens.spacing.small),
                  if (visible.isEmpty)
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(tokens.spacing.largeMedium),
                        child: Text(
                          _isArabic
                              ? 'لا توجد عروض أسعار متاحة.'
                              : 'No quotations available.',
                        ),
                      ),
                    )
                  else ...[
                    SizedBox(
                      height: 108,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: visible.length,
                        separatorBuilder: (_, _) =>
                            SizedBox(width: tokens.spacing.small),
                        itemBuilder: (context, index) {
                          final quotation = visible[index];
                          return SizedBox(
                            width: 280,
                            child: Card(
                              child: InkWell(
                                onTap: () => setState(() {
                                  _selectedId = quotation.id;
                                  _notice = null;
                                }),
                                child: Padding(
                                  padding: EdgeInsets.all(tokens.spacing.small),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(quotation.quotationNumber),
                                      Text(quotation.customerId),
                                      SalesStatusBadge(
                                        label: _statusLabel(quotation.status),
                                        tone: _statusTone(quotation.status),
                                        dense: true,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(height: tokens.spacing.medium),
                    if (selected != null) _buildEditor(selected, tokens),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEditor(QuotationViewModel quotation, SalesThemeTokens tokens) {
    final places = CurrencyPlaces.placesFor(quotation.currency);
    final status = quotation.status.toLowerCase();
    final canEdit = status == 'draft';
    final canConfirm = status == 'draft' || status == 'sent';
    final canConvert = status == 'confirmed';
    final isExpired =
        quotation.validUntil != null &&
        DateTime.now().toUtc().isAfter(quotation.validUntil!.toUtc());

    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  quotation.quotationNumber,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                SalesStatusBadge(
                  label: _statusLabel(quotation.status),
                  tone: isExpired
                      ? SalesStatusTone.danger
                      : _statusTone(quotation.status),
                ),
              ],
            ),
            SizedBox(height: tokens.spacing.medium),
            Wrap(
              spacing: tokens.spacing.large,
              runSpacing: tokens.spacing.small,
              children: [
                _Summary(
                  _isArabic ? 'العميل' : 'Customer',
                  quotation.customerId,
                ),
                _Summary(
                  _isArabic ? 'تاريخ الإصدار' : 'Issue Date',
                  _formatDate(quotation.issueDate),
                ),
                _Summary(
                  _isArabic ? 'صالح حتى' : 'Valid Until',
                  _formatDate(quotation.validUntil),
                ),
                _Summary(
                  _isArabic ? 'المجموع الفرعي' : 'Subtotal',
                  '${quotation.subtotal.toPlainString()} ${quotation.currency}',
                ),
                _Summary(
                  _isArabic ? 'الضريبة' : 'Tax',
                  '${quotation.taxTotal.toPlainString()} ${quotation.currency}',
                ),
                _Summary(
                  _isArabic ? 'الإجمالي' : 'Total',
                  '${quotation.total.roundToPlaces(places).toPlainString()} ${quotation.currency}',
                  emphasized: true,
                ),
              ],
            ),
            SizedBox(height: tokens.spacing.medium),
            for (final line in quotation.lines)
              ListTile(
                dense: true,
                title: Text(line.productId),
                subtitle: Text(
                  '${line.quantity.toPlainString()} × ${line.unitPrice.roundToPlaces(places).toPlainString()} ${quotation.currency}',
                ),
                trailing: Text(
                  line.lineTotal.roundToPlaces(places).toPlainString(),
                  style: tokens.numericStyle,
                ),
              ),
            SizedBox(height: tokens.spacing.small),
            Wrap(
              spacing: tokens.spacing.small,
              runSpacing: tokens.spacing.small,
              children: [
                OutlinedButton(
                  onPressed: canEdit && !_commandInProgress
                      ? () => _editQuotation(quotation)
                      : null,
                  child: Text(_isArabic ? 'تعديل البنود' : 'Edit lines'),
                ),
                OutlinedButton(
                  onPressed: canEdit && !_commandInProgress
                      ? () => _runCommand(() => _controller.send(quotation.id))
                      : null,
                  child: Text(_isArabic ? 'إرسال' : 'Send'),
                ),
                OutlinedButton(
                  onPressed: status == 'draft' || status == 'sent'
                      ? () =>
                            _runCommand(() => _controller.reject(quotation.id))
                      : null,
                  child: Text(_isArabic ? 'رفض' : 'Reject'),
                ),
                OutlinedButton(
                  onPressed: status != 'cancelled' && status != 'converted'
                      ? () =>
                            _runCommand(() => _controller.cancel(quotation.id))
                      : null,
                  child: Text(_isArabic ? 'إلغاء' : 'Cancel'),
                ),
                OutlinedButton(
                  onPressed: canConvert && !_commandInProgress
                      ? () =>
                            _runCommand(() => _controller.convert(quotation.id))
                      : null,
                  child: Text(
                    _isArabic ? 'تحويل إلى أمر بيع' : 'Convert to order',
                  ),
                ),
                SalesActionButton(
                  key: ValueKey('${quotation.id}-confirm'),
                  label: _isArabic ? 'تأكيد العرض' : 'Confirm quotation',
                  icon: Icons.check,
                  onPressed: canConfirm && !isExpired && !_commandInProgress
                      ? () =>
                            _runCommand(() => _controller.confirm(quotation.id))
                      : null,
                  disabledReason: isExpired ? '409 ErrQuotationExpired' : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary(this.label, this.value, {this.emphasized = false});
  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelMedium),
      Text(
        value,
        style: emphasized ? Theme.of(context).textTheme.titleMedium : null,
      ),
    ],
  );
}

class _QuotationEditorDialog extends StatefulWidget {
  const _QuotationEditorDialog({this.quotation});
  final QuotationViewModel? quotation;

  @override
  State<_QuotationEditorDialog> createState() => _QuotationEditorDialogState();
}

class _QuotationEditorDialogState extends State<_QuotationEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _customer;
  late final TextEditingController _currency;
  late final TextEditingController _number;
  late final TextEditingController _issue;
  late final TextEditingController _validUntil;
  late final TextEditingController _product;
  late final TextEditingController _quantity;
  late final TextEditingController _price;

  @override
  void initState() {
    super.initState();
    final quotation = widget.quotation;
    final line = quotation != null && quotation.lines.isNotEmpty
        ? quotation.lines.first
        : null;
    final now = DateTime.now().toUtc();
    _customer = TextEditingController(text: quotation?.customerId ?? '');
    _currency = TextEditingController(text: quotation?.currency ?? 'YER');
    _number = TextEditingController(text: quotation?.quotationNumber ?? '');
    _issue = TextEditingController(
      text: _dateText(quotation?.issueDate ?? now),
    );
    _validUntil = TextEditingController(
      text: _dateText(
        quotation?.validUntil ?? now.add(const Duration(days: 14)),
      ),
    );
    _product = TextEditingController(text: line?.productId ?? '');
    _quantity = TextEditingController(
      text: line?.quantity.toPlainString() ?? '1',
    );
    _price = TextEditingController(
      text: line?.unitPrice.toPlainString() ?? '0',
    );
  }

  String _dateText(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  DateTime? _parseDate(String value) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
    if (match == null) return null;
    final date = DateTime.utc(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
    if (date.month.toString().padLeft(2, '0') != match.group(2) ||
        date.day.toString().padLeft(2, '0') != match.group(3)) {
      return null;
    }
    return date;
  }

  @override
  void dispose() {
    for (final controller in [
      _customer,
      _currency,
      _number,
      _issue,
      _validUntil,
      _product,
      _quantity,
      _price,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final issue = _parseDate(_issue.text);
    final validUntil = _parseDate(_validUntil.text);
    if (issue == null || validUntil == null || validUntil.isBefore(issue)) {
      return;
    }
    final currency = _currency.text.trim().toUpperCase();
    final places = CurrencyPlaces.placesFor(currency);
    DecimalMoney quantity;
    DecimalMoney price;
    try {
      quantity = DecimalMoney.parse(_quantity.text, places: places);
      price = DecimalMoney.parse(_price.text, places: places);
    } on FormatException {
      return;
    }
    if (quantity.isNegative || quantity.isZero || price.isNegative) return;
    final lineTotal = quantity.multiply(price).roundToPlaces(places);
    final line = QuotationLineViewModel(
      id: widget.quotation != null && widget.quotation!.lines.isNotEmpty
          ? widget.quotation!.lines.first.id
          : null,
      productId: _product.text.trim(),
      uomId: null,
      quantity: quantity,
      unitPrice: price,
      lineDiscountPct: DecimalMoney.zero(places: places),
      taxRate: DecimalMoney.zero(places: places),
      lineTotal: lineTotal,
    );
    Navigator.of(context).pop(
      CreateQuotationInput(
        customerId: _customer.text.trim(),
        currency: currency,
        issueDate: issue,
        validUntil: validUntil,
        quotationNumber: _number.text.trim().isEmpty
            ? null
            : _number.text.trim(),
        lines: [line],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return AlertDialog(
      title: Text(
        widget.quotation == null
            ? (isArabic ? 'إنشاء عرض سعر' : 'Create quotation')
            : (isArabic ? 'تعديل العرض' : 'Edit quotation'),
      ),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _customer,
                  decoration: InputDecoration(
                    labelText: isArabic ? 'معرّف العميل' : 'Customer ID',
                  ),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _currency,
                  decoration: const InputDecoration(labelText: 'Currency'),
                  validator: (value) =>
                      value == null || value.trim().length != 3
                      ? 'Use ISO 4217 code'
                      : null,
                ),
                TextFormField(
                  controller: _number,
                  decoration: const InputDecoration(
                    labelText: 'Quotation number',
                  ),
                ),
                TextFormField(
                  key: widget.quotation == null
                      ? null
                      : ValueKey('${widget.quotation!.id}-issue'),
                  controller: _issue,
                  decoration: const InputDecoration(
                    labelText: 'Issue Date YYYY-MM-DD',
                  ),
                  validator: (value) => _parseDate(value ?? '') == null
                      ? 'Invalid Gregorian date'
                      : null,
                ),
                TextFormField(
                  controller: _validUntil,
                  decoration: const InputDecoration(
                    labelText: 'Valid Until YYYY-MM-DD',
                  ),
                ),
                TextFormField(
                  controller: _product,
                  decoration: InputDecoration(
                    labelText: isArabic ? 'معرّف المنتج' : 'Product ID',
                  ),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Required' : null,
                ),
                SalesMonetaryField(
                  controller: _quantity,
                  label: isArabic ? 'الكمية' : 'Quantity',
                  decimalPlaces: CurrencyPlaces.placesFor(_currency.text),
                  isRequired: true,
                ),
                SalesMonetaryField(
                  controller: _price,
                  label: isArabic ? 'سعر الوحدة' : 'Unit price',
                  currency: _currency.text,
                  currencyCode: _currency.text,
                  decimalPlaces: CurrencyPlaces.placesFor(_currency.text),
                  isRequired: true,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(isArabic ? 'إلغاء' : 'Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(isArabic ? 'حفظ' : 'Save'),
        ),
      ],
    );
  }
}
