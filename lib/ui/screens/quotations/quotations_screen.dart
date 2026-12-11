import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/themes/design_tokens.dart';
import '../../../core/widgets/sales_action_button.dart';
import '../../../core/widgets/sales_monetary_field.dart';
import '../../../core/widgets/sales_notice_banner.dart';
import '../../../core/widgets/sales_status_badge.dart';
import '../../widgets/dirty_form_guard.dart';

enum _QuotationStatus { draft, confirmed, expired }

enum _QuotationFilter { all, draft, confirmed, expired }

class QuotationsScreen extends StatefulWidget {
  const QuotationsScreen({super.key, this.dirtyFormGuard});

  /// Inject the router's guard when registering this screen in the app router.
  final DirtyFormGuard? dirtyFormGuard;

  @override
  State<QuotationsScreen> createState() => _QuotationsScreenState();
}

class _QuotationsScreenState extends State<QuotationsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final DirtyFormGuard _dirtyFormGuard;
  late final bool _ownsDirtyFormGuard;
  late final List<_Quotation> _quotations;
  late String _selectedId;
  _QuotationFilter _filter = _QuotationFilter.all;
  String? _resultNotice;

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';

  @override
  void initState() {
    super.initState();
    _ownsDirtyFormGuard = widget.dirtyFormGuard == null;
    _dirtyFormGuard = widget.dirtyFormGuard ?? DirtyFormGuard();
    _quotations = _sampleQuotations();
    _selectedId = _quotations.first.id;
  }

  @override
  void dispose() {
    _dirtyFormGuard.markDirty(false);
    if (_ownsDirtyFormGuard) _dirtyFormGuard.dispose();
    for (final quotation in _quotations) {
      for (final line in quotation.lines) {
        line.unitPriceController.dispose();
      }
    }
    super.dispose();
  }

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  List<_Quotation> get _visibleQuotations => _quotations.where((quotation) {
    final status = _statusOf(quotation);
    return switch (_filter) {
      _QuotationFilter.all => true,
      _QuotationFilter.draft => status == _QuotationStatus.draft,
      _QuotationFilter.confirmed => status == _QuotationStatus.confirmed,
      _QuotationFilter.expired => status == _QuotationStatus.expired,
    };
  }).toList();

  _Quotation? get _selectedQuotation {
    final visible = _visibleQuotations;
    if (visible.isEmpty) return null;
    return visible.firstWhere(
      (quotation) => quotation.id == _selectedId,
      orElse: () => visible.first,
    );
  }

  _QuotationStatus _statusOf(_Quotation quotation) {
    if (quotation.status == _QuotationStatus.draft) {
      final validUntil = _parseGregorianDate(quotation.validUntil);
      if (validUntil != null && validUntil.isBefore(_today)) {
        return _QuotationStatus.expired;
      }
    }
    return quotation.status;
  }

  void _markEdited() {
    _dirtyFormGuard.markDirty(true);
    _resultNotice = null;
  }

  void _addQuotation() {
    final now = _today;
    final validUntil = now.add(const Duration(days: 14));
    final quotation = _Quotation(
      id: 'QT-${DateTime.now().microsecondsSinceEpoch}',
      number:
          'QT-${now.year}-${(_quotations.length + 1).toString().padLeft(5, '0')}',
      customerCode: 'CUST-1042',
      customerName: _isArabic
          ? 'شركة النخبة للتجارة والمقاولات'
          : 'Al-Nukhba Trading & Contracting Co.',
      issueDate: _formatDate(now),
      validUntil: _formatDate(validUntil),
      status: _QuotationStatus.draft,
      lines: [
        _QuotationLine(id: 'line-${DateTime.now().microsecondsSinceEpoch}'),
      ],
    );
    setState(() {
      _quotations.insert(0, quotation);
      _selectedId = quotation.id;
      _filter = _QuotationFilter.all;
      _markEdited();
    });
  }

  void _addLine(_Quotation quotation) {
    setState(() {
      quotation.lines.add(
        _QuotationLine(id: 'line-${DateTime.now().microsecondsSinceEpoch}'),
      );
      _markEdited();
    });
  }

  void _removeLine(_Quotation quotation, _QuotationLine line) {
    if (quotation.lines.length == 1) return;
    setState(() {
      quotation.lines.remove(line);
      line.unitPriceController.dispose();
      _markEdited();
    });
  }

  Future<void> _navigateToCustomers() async {
    if (!await _dirtyFormGuard.confirmExit(context)) return;
    _dirtyFormGuard.markDirty(false);
    if (mounted) context.go('/customers');
  }

  Future<void> _confirmQuotation(_Quotation quotation) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final issueDate = _parseGregorianDate(quotation.issueDate);
    final validUntil = _parseGregorianDate(quotation.validUntil);
    if (issueDate == null ||
        validUntil == null ||
        validUntil.isBefore(issueDate)) {
      return;
    }
    if (_statusOf(quotation) == _QuotationStatus.expired) {
      setState(() => _resultNotice = 'expired');
      return;
    }
    setState(() {
      quotation.status = _QuotationStatus.confirmed;
      _dirtyFormGuard.markDirty(false);
      _resultNotice = 'confirmed';
    });
  }

  void _saveDraft(_Quotation quotation) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final issueDate = _parseGregorianDate(quotation.issueDate);
    final validUntil = _parseGregorianDate(quotation.validUntil);
    if (issueDate == null ||
        validUntil == null ||
        validUntil.isBefore(issueDate)) {
      return;
    }
    _dirtyFormGuard.markDirty(false);
    setState(() => _resultNotice = 'saved');
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final quotation = _selectedQuotation;
    final textTheme = Theme.of(context).textTheme;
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
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _isArabic ? 'عروض الأسعار' : 'Quotations',
                          style: textTheme.headlineSmall,
                        ),
                      ),
                      TextButton.icon(
                        key: const ValueKey('quotations-customers-link'),
                        onPressed: _navigateToCustomers,
                        icon: const Icon(Icons.people_outline),
                        label: Text(_isArabic ? 'العملاء' : 'Customers'),
                      ),
                      SizedBox(width: tokens.spacing.small),
                      FilledButton.icon(
                        key: const ValueKey('quotation-new-button'),
                        onPressed: _addQuotation,
                        icon: const Icon(Icons.add),
                        label: Text(_isArabic ? 'عرض جديد' : 'New quotation'),
                      ),
                    ],
                  ),
                  SizedBox(height: tokens.spacing.medium),
                  SalesNoticeBanner(
                    title: 'GAP-014',
                    message: _isArabic
                        ? 'الإرسال والإلغاء والتحويل إلى أمر بيع غير متاحة في هذا الإصدار.'
                        : 'Send, cancel, and convert-to-sales-order actions are unavailable in this release.',
                    tone: SalesStatusTone.info,
                  ),
                  SizedBox(height: tokens.spacing.medium),
                  _QuotationFilters(
                    selected: _filter,
                    isArabic: _isArabic,
                    onChanged: (filter) => setState(() => _filter = filter),
                  ),
                  SizedBox(height: tokens.spacing.small),
                  _QuotationList(
                    quotations: _visibleQuotations,
                    selectedId: quotation?.id,
                    isArabic: _isArabic,
                    statusOf: _statusOf,
                    onSelected: (selected) => setState(() {
                      _selectedId = selected.id;
                      _resultNotice = null;
                    }),
                  ),
                  SizedBox(height: tokens.spacing.medium),
                  if (quotation == null)
                    _EmptyQuotations(isArabic: _isArabic)
                  else
                    _buildQuotationEditor(quotation, tokens),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuotationEditor(_Quotation quotation, SalesThemeTokens tokens) {
    final status = _statusOf(quotation);
    final expired = status == _QuotationStatus.expired;
    final dateOrderValid = _hasValidDateOrder(quotation);
    final linesValid = quotation.lines.isNotEmpty;
    final canConfirm =
        status == _QuotationStatus.draft &&
        dateOrderValid &&
        linesValid &&
        !expired;
    final subtotal = quotation.lines.fold<double>(
      0,
      (sum, line) => sum + line.lineTotal,
    );
    final tax = subtotal * 0.05;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: EdgeInsets.all(tokens.spacing.medium),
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
                        _isArabic ? 'تفاصيل العرض' : 'Quotation details',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      SalesStatusBadge(
                        label: _statusLabel(status),
                        tone: _statusTone(status),
                      ),
                    ],
                  ),
                  SizedBox(height: tokens.spacing.medium),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth >= 760
                          ? (constraints.maxWidth - tokens.spacing.medium) / 2
                          : constraints.maxWidth;
                      return Wrap(
                        spacing: tokens.spacing.medium,
                        runSpacing: tokens.spacing.medium,
                        children: [
                          SizedBox(
                            width: width,
                            child: _ReadOnlyValue(
                              label: _isArabic ? 'رقم العرض' : 'Quotation #',
                              value: quotation.number,
                            ),
                          ),
                          SizedBox(
                            width: width,
                            child: _ReadOnlyValue(
                              label: _isArabic ? 'العميل' : 'Customer',
                              value: quotation.customerName,
                              detail: quotation.customerCode,
                            ),
                          ),
                          SizedBox(
                            width: width,
                            child: _dateField(
                              quotation: quotation,
                              field: 'issue',
                              label: _isArabic ? 'تاريخ الإصدار' : 'Issue Date',
                              value: quotation.issueDate,
                              onChanged: (value) => setState(() {
                                quotation.issueDate = value;
                                _markEdited();
                              }),
                              validate: (value) => _validateDate(value),
                            ),
                          ),
                          SizedBox(
                            width: width,
                            child: _dateField(
                              quotation: quotation,
                              field: 'valid-until',
                              label: _isArabic ? 'صالح حتى' : 'Valid Until',
                              value: quotation.validUntil,
                              onChanged: (value) => setState(() {
                                quotation.validUntil = value;
                                _markEdited();
                              }),
                              validate: (value) => _validateValidUntil(
                                value,
                                quotation.issueDate,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  if (!dateOrderValid)
                    Padding(
                      padding: EdgeInsets.only(top: tokens.spacing.small),
                      child: Text(
                        _isArabic
                            ? 'يجب أن يكون تاريخ الصلاحية مساويًا أو لاحقًا لتاريخ الإصدار.'
                            : 'Valid Until must be on or after Issue Date.',
                        style: TextStyle(color: tokens.colors.dangerFg),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SizedBox(height: tokens.spacing.medium),
          if (expired)
            SalesNoticeBanner(
              title: '409 ErrQuotationExpired',
              message: _isArabic
                  ? 'انتهت صلاحية عرض السعر. لا يمكن تأكيده.'
                  : 'This quotation has expired and cannot be confirmed.',
              tone: SalesStatusTone.danger,
            )
          else if (_resultNotice == 'confirmed')
            SalesNoticeBanner(
              title: _isArabic ? 'تم تأكيد العرض' : 'Quotation confirmed',
              message: _isArabic
                  ? 'تم تحديث حالة العرض محليًا. لا تُجرى أي مكالمة API.'
                  : 'The quotation was confirmed locally; no API call was made.',
              tone: SalesStatusTone.success,
            )
          else if (_resultNotice == 'saved')
            SalesNoticeBanner(
              title: _isArabic ? 'تم حفظ المسودة' : 'Draft saved',
              message: _isArabic
                  ? 'تم حفظ التغييرات في هذه الجلسة فقط.'
                  : 'Changes were saved in this session only.',
              tone: SalesStatusTone.success,
            )
          else if (_resultNotice == 'expired')
            SalesNoticeBanner(
              title: '409 ErrQuotationExpired',
              message: _isArabic
                  ? 'انتهت صلاحية عرض السعر ولا يمكن تأكيده.'
                  : 'The quotation expired before it could be confirmed.',
              tone: SalesStatusTone.danger,
            ),
          SizedBox(height: tokens.spacing.medium),
          _buildLines(quotation, tokens),
          SizedBox(height: tokens.spacing.medium),
          _QuotationSummary(
            subtotal: subtotal,
            tax: tax,
            total: subtotal + tax,
            isArabic: _isArabic,
            currency: 'YER',
          ),
          SizedBox(height: tokens.spacing.medium),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: tokens.spacing.small,
            runSpacing: tokens.spacing.small,
            children: [
              OutlinedButton(
                onPressed: null,
                child: Text(_isArabic ? 'إرسال' : 'Send'),
              ),
              OutlinedButton(
                onPressed: null,
                child: Text(_isArabic ? 'إلغاء' : 'Cancel'),
              ),
              OutlinedButton(
                onPressed: null,
                child: Text(
                  _isArabic ? 'تحويل إلى أمر بيع' : 'Convert to order',
                ),
              ),
              OutlinedButton(
                key: const ValueKey('quotation-save-draft'),
                onPressed: status == _QuotationStatus.draft
                    ? () => _saveDraft(quotation)
                    : null,
                child: Text(_isArabic ? 'حفظ المسودة' : 'Save draft'),
              ),
              SalesActionButton(
                key: const ValueKey('quotation-confirm'),
                label: _isArabic ? 'تأكيد العرض' : 'Confirm quotation',
                icon: Icons.check,
                onPressed: canConfirm
                    ? () => _confirmQuotation(quotation)
                    : null,
                disabledReason: expired
                    ? '409 ErrQuotationExpired'
                    : (status != _QuotationStatus.draft
                          ? (_isArabic
                                ? 'يمكن تأكيد المسودات فقط'
                                : 'Only drafts can be confirmed')
                          : null),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dateField({
    required _Quotation quotation,
    required String field,
    required String label,
    required String value,
    required ValueChanged<String> onChanged,
    required FormFieldValidator<String> validate,
  }) {
    return TextFormField(
      key: ValueKey('${quotation.id}-$field'),
      initialValue: value,
      textDirection: TextDirection.ltr,
      keyboardType: TextInputType.datetime,
      decoration: InputDecoration(
        labelText: label,
        hintText: 'YYYY-MM-DD',
        helperText: 'YYYY-MM-DD',
      ),
      validator: validate,
      onChanged: onChanged,
    );
  }

  Widget _buildLines(_Quotation quotation, SalesThemeTokens tokens) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _isArabic ? 'سطور العرض' : 'Quotation lines',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                TextButton.icon(
                  key: const ValueKey('quotation-add-line'),
                  onPressed: () => _addLine(quotation),
                  icon: const Icon(Icons.add),
                  label: Text(_isArabic ? 'إضافة سطر' : 'Add line'),
                ),
              ],
            ),
            SizedBox(height: tokens.spacing.small),
            for (var index = 0; index < quotation.lines.length; index++)
              _QuotationLineEditor(
                key: ValueKey('${quotation.id}-${quotation.lines[index].id}'),
                line: quotation.lines[index],
                index: index,
                isArabic: _isArabic,
                onChanged: () => setState(_markEdited),
                onRemove: () => _removeLine(quotation, quotation.lines[index]),
                canRemove: quotation.lines.length > 1,
              ),
          ],
        ),
      ),
    );
  }

  String? _validateDate(String? value) {
    if (_parseGregorianDate(value ?? '') == null) {
      return _isArabic
          ? 'أدخل تاريخًا ميلاديًا صالحًا بصيغة YYYY-MM-DD.'
          : 'Enter a valid Gregorian date in YYYY-MM-DD format.';
    }
    return null;
  }

  String? _validateValidUntil(String? value, String issueDateText) {
    final validUntil = _parseGregorianDate(value ?? '');
    if (validUntil == null) {
      return _validateDate(value);
    }
    final issueDate = _parseGregorianDate(issueDateText);
    if (issueDate == null || validUntil.isBefore(issueDate)) {
      return _isArabic
          ? 'يجب ألا يسبق تاريخ الصلاحية تاريخ الإصدار.'
          : 'Valid Until must be on or after Issue Date.';
    }
    return null;
  }

  bool _hasValidDateOrder(_Quotation quotation) {
    final issueDate = _parseGregorianDate(quotation.issueDate);
    final validUntil = _parseGregorianDate(quotation.validUntil);
    return issueDate != null &&
        validUntil != null &&
        !validUntil.isBefore(issueDate);
  }

  String _statusLabel(_QuotationStatus status) => switch (status) {
    _QuotationStatus.draft => _isArabic ? 'مسودة' : 'Draft',
    _QuotationStatus.confirmed => _isArabic ? 'مؤكد' : 'Confirmed',
    _QuotationStatus.expired => _isArabic ? 'منتهي الصلاحية' : 'Expired',
  };

  SalesStatusTone _statusTone(_QuotationStatus status) => switch (status) {
    _QuotationStatus.draft => SalesStatusTone.pending,
    _QuotationStatus.confirmed => SalesStatusTone.success,
    _QuotationStatus.expired => SalesStatusTone.danger,
  };
}

class _QuotationFilters extends StatelessWidget {
  const _QuotationFilters({
    required this.selected,
    required this.isArabic,
    required this.onChanged,
  });

  final _QuotationFilter selected;
  final bool isArabic;
  final ValueChanged<_QuotationFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final labels = {
      _QuotationFilter.all: isArabic ? 'الكل' : 'All',
      _QuotationFilter.draft: isArabic ? 'مسودة' : 'Draft',
      _QuotationFilter.confirmed: isArabic ? 'مؤكد' : 'Confirmed',
      _QuotationFilter.expired: isArabic ? 'منتهي الصلاحية' : 'Expired',
    };
    return Wrap(
      spacing: 8,
      children: _QuotationFilter.values
          .map(
            (filter) => ChoiceChip(
              label: Text(labels[filter]!),
              selected: selected == filter,
              onSelected: (_) => onChanged(filter),
            ),
          )
          .toList(),
    );
  }
}

class _QuotationList extends StatelessWidget {
  const _QuotationList({
    required this.quotations,
    required this.selectedId,
    required this.isArabic,
    required this.statusOf,
    required this.onSelected,
  });

  final List<_Quotation> quotations;
  final String? selectedId;
  final bool isArabic;
  final _QuotationStatus Function(_Quotation) statusOf;
  final ValueChanged<_Quotation> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    if (quotations.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: tokens.spacing.small),
        child: Text(
          isArabic ? 'لا توجد عروض مطابقة.' : 'No matching quotations.',
        ),
      );
    }
    return SizedBox(
      height: 108,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: quotations.length,
        separatorBuilder: (context, index) =>
            SizedBox(width: tokens.spacing.small),
        itemBuilder: (context, index) {
          final quotation = quotations[index];
          final status = statusOf(quotation);
          return SizedBox(
            width: 270,
            child: Card(
              margin: EdgeInsets.zero,
              color: quotation.id == selectedId
                  ? tokens.colors.bgSubtle
                  : tokens.colors.bgSurface,
              child: InkWell(
                onTap: () => onSelected(quotation),
                borderRadius: tokens.radii.controlRadius,
                child: Padding(
                  padding: EdgeInsets.all(tokens.spacing.small),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        quotation.number,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        quotation.customerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SalesStatusBadge(
                        label: _statusLabel(status, isArabic),
                        tone: _statusTone(status),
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
    );
  }

  static String _statusLabel(_QuotationStatus status, bool isArabic) =>
      switch (status) {
        _QuotationStatus.draft => isArabic ? 'مسودة' : 'Draft',
        _QuotationStatus.confirmed => isArabic ? 'مؤكد' : 'Confirmed',
        _QuotationStatus.expired => isArabic ? 'منتهي الصلاحية' : 'Expired',
      };

  static SalesStatusTone _statusTone(_QuotationStatus status) =>
      switch (status) {
        _QuotationStatus.draft => SalesStatusTone.pending,
        _QuotationStatus.confirmed => SalesStatusTone.success,
        _QuotationStatus.expired => SalesStatusTone.danger,
      };
}

class _QuotationLineEditor extends StatelessWidget {
  const _QuotationLineEditor({
    super.key,
    required this.line,
    required this.index,
    required this.isArabic,
    required this.onChanged,
    required this.onRemove,
    required this.canRemove,
  });

  final _QuotationLine line;
  final int index;
  final bool isArabic;
  final VoidCallback onChanged;
  final VoidCallback onRemove;
  final bool canRemove;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.spacing.small),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: tokens.spacing.small,
        runSpacing: tokens.spacing.small,
        children: [
          SizedBox(
            width: 70,
            child: Text('${index + 1}', textAlign: TextAlign.center),
          ),
          SizedBox(
            width: 220,
            child: TextFormField(
              key: ValueKey('${line.id}-name'),
              initialValue: line.name,
              decoration: InputDecoration(
                labelText: isArabic
                    ? 'المنتج / الوصف'
                    : 'Product / description',
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? (isArabic ? 'مطلوب' : 'Required')
                  : null,
              onChanged: (value) {
                line.name = value;
                onChanged();
              },
            ),
          ),
          SizedBox(
            width: 120,
            child: TextFormField(
              key: ValueKey('${line.id}-quantity'),
              initialValue: line.quantity,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: isArabic ? 'الكمية' : 'Quantity',
              ),
              validator: (value) {
                final quantity = int.tryParse(value ?? '');
                return quantity == null || quantity <= 0
                    ? (isArabic
                          ? 'أدخل كمية موجبة'
                          : 'Enter a positive quantity')
                    : null;
              },
              onChanged: (value) {
                line.quantity = value;
                onChanged();
              },
            ),
          ),
          SizedBox(
            width: 175,
            child: SalesMonetaryField(
              controller: line.unitPriceController,
              label: isArabic ? 'سعر الوحدة' : 'Unit price',
              currency: 'YER',
              decimalPlaces: 3,
              isRequired: true,
              validator: (value) {
                final price = double.tryParse(value ?? '');
                return price == null || !price.isFinite || price < 0
                    ? (isArabic ? 'أدخل سعرًا صالحًا' : 'Enter a valid price')
                    : null;
              },
              onChanged: (_) => onChanged(),
            ),
          ),
          IconButton(
            tooltip: isArabic ? 'حذف السطر' : 'Remove line',
            onPressed: canRemove ? onRemove : null,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}

class _ReadOnlyValue extends StatelessWidget {
  const _ReadOnlyValue({required this.label, required this.value, this.detail});

  final String label;
  final String value;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        SizedBox(height: tokens.spacing.extraSmall),
        SelectableText(value),
        if (detail != null)
          Text(detail!, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _QuotationSummary extends StatelessWidget {
  const _QuotationSummary({
    required this.subtotal,
    required this.tax,
    required this.total,
    required this.isArabic,
    required this.currency,
  });

  final double subtotal;
  final double tax;
  final double total;
  final bool isArabic;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.medium),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: tokens.spacing.large,
          runSpacing: tokens.spacing.small,
          children: [
            _SummaryValue(
              label: isArabic ? 'الإجمالي الفرعي' : 'Subtotal',
              value: subtotal,
              currency: currency,
            ),
            _SummaryValue(
              label: isArabic ? 'الضريبة التقديرية (5%)' : 'Estimated tax (5%)',
              value: tax,
              currency: currency,
            ),
            _SummaryValue(
              label: isArabic ? 'الإجمالي' : 'Total',
              value: total,
              currency: currency,
              emphasized: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryValue extends StatelessWidget {
  const _SummaryValue({
    required this.label,
    required this.value,
    required this.currency,
    this.emphasized = false,
  });

  final String label;
  final double value;
  final String currency;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final style = emphasized
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.bodyMedium;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        Text('${value.toStringAsFixed(3)} $currency', style: style),
      ],
    );
  }
}

class _EmptyQuotations extends StatelessWidget {
  const _EmptyQuotations({required this.isArabic});

  final bool isArabic;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(isArabic ? 'لا توجد عروض أسعار بعد.' : 'No quotations yet.'),
    ),
  );
}

class _Quotation {
  _Quotation({
    required this.id,
    required this.number,
    required this.customerCode,
    required this.customerName,
    required this.issueDate,
    required this.validUntil,
    required this.status,
    required this.lines,
  });

  final String id;
  final String number;
  final String customerCode;
  final String customerName;
  String issueDate;
  String validUntil;
  _QuotationStatus status;
  final List<_QuotationLine> lines;
}

class _QuotationLine {
  _QuotationLine({
    required this.id,
    this.name = '',
    this.quantity = '1',
    String unitPrice = '',
  }) : unitPriceController = TextEditingController(text: unitPrice);

  final String id;
  String name;
  String quantity;
  final TextEditingController unitPriceController;

  double get lineTotal {
    final parsedQuantity = int.tryParse(quantity) ?? 0;
    final parsedPrice = double.tryParse(unitPriceController.text) ?? 0;
    return parsedQuantity * parsedPrice;
  }
}

List<_Quotation> _sampleQuotations() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final valid = _formatDate(today.add(const Duration(days: 14)));
  final issue = _formatDate(today);
  return [
    _Quotation(
      id: 'quotation-draft',
      number: 'QT-${today.year}-00412',
      customerCode: 'CUST-1042',
      customerName: 'Al-Nukhba Trading & Contracting Co.',
      issueDate: issue,
      validUntil: valid,
      status: _QuotationStatus.draft,
      lines: [
        _QuotationLine(
          id: 'draft-line-1',
          name: 'Standard Industrial Control Unit',
          quantity: '2',
          unitPrice: '45000.000',
        ),
        _QuotationLine(
          id: 'draft-line-2',
          name: 'Installation & Calibration Service',
          quantity: '2',
          unitPrice: '12500.000',
        ),
      ],
    ),
    _Quotation(
      id: 'quotation-confirmed',
      number: 'QT-${today.year}-00409',
      customerCode: 'CUST-1041',
      customerName: 'Al-Ufuq Industrial Supplies Est.',
      issueDate: _formatDate(today.subtract(const Duration(days: 7))),
      validUntil: _formatDate(today.add(const Duration(days: 7))),
      status: _QuotationStatus.confirmed,
      lines: [
        _QuotationLine(
          id: 'confirmed-line-1',
          name: 'High-Precision Digital Pressure Sensor',
          quantity: '4',
          unitPrice: '11476.190',
        ),
      ],
    ),
    _Quotation(
      id: 'quotation-expired',
      number: 'QT-${today.year}-00395',
      customerCode: 'CUST-1038',
      customerName: 'Ruwad Energy & Services Co.',
      issueDate: _formatDate(today.subtract(const Duration(days: 30))),
      validUntil: _formatDate(today.subtract(const Duration(days: 1))),
      status: _QuotationStatus.expired,
      lines: [
        _QuotationLine(
          id: 'expired-line-1',
          name: 'Dual Hydraulic Control Valve',
          quantity: '10',
          unitPrice: '87619.048',
        ),
      ],
    ),
  ];
}

DateTime? _parseGregorianDate(String value) {
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value.trim());
  if (match == null) return null;
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  if (year < 1) return null;
  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) return null;
  return date;
}

String _formatDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
