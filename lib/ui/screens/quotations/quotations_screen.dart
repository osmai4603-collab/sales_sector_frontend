import 'dart:async';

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
import '../pricing/pricing_draft_context.dart';

enum _QuotationFilter {
  all,
  draft,
  confirmed,
  sent,
  converted,
  expired,
  cancelled,
}

class _QuotationPaginationBar extends StatelessWidget {
  const _QuotationPaginationBar({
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
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final totalPages = total == 0 ? 1 : ((total - 1) ~/ pageSize) + 1;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        Text(
          isArabic
              ? 'صفحة $page من $totalPages · الإجمالي $total'
              : 'Page $page of $totalPages · Total $total',
          key: const ValueKey('quotations-page-indicator'),
        ),
        OutlinedButton(
          key: const ValueKey('quotations-previous-page'),
          onPressed: page > 1 && !isLoading ? onPrevious : null,
          child: Text(isArabic ? 'السابق' : 'Previous'),
        ),
        OutlinedButton(
          key: const ValueKey('quotations-next-page'),
          onPressed: page < totalPages && !isLoading ? onNext : null,
          child: Text(isArabic ? 'التالي' : 'Next'),
        ),
      ],
    );
  }
}

class QuotationsScreen extends StatefulWidget {
  const QuotationsScreen({
    super.key,
    this.dirtyFormGuard,
    this.controller,
    this.canCreateQuotation = true,
    this.canConfirmQuotation = true,
    this.initialCustomerId,
    this.initialDraft,
  });

  final DirtyFormGuard? dirtyFormGuard;
  final QuotationsController? controller;
  final bool canCreateQuotation;
  final bool canConfirmQuotation;
  final String? initialCustomerId;
  final PricingDraftContext? initialDraft;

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
  late final TextEditingController _searchController;
  Timer? _searchDebounce;

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';

  @override
  void initState() {
    super.initState();
    _ownsDirtyFormGuard = widget.dirtyFormGuard == null;
    _dirtyFormGuard = widget.dirtyFormGuard ?? DirtyFormGuard();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? sl<QuotationsController>();
    _searchController = TextEditingController();
    _loadFirstPage();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _dirtyFormGuard.markDirty(false);
    if (_ownsDirtyFormGuard) _dirtyFormGuard.dispose();
    if (_ownsController) _controller.close();
    super.dispose();
  }

  String? get _customerFilter {
    final value = (widget.initialCustomerId ?? widget.initialDraft?.customerId)
        ?.trim();
    return value == null || value.isEmpty ? null : value;
  }

  String? get _statusFilter => switch (_filter) {
    _QuotationFilter.all => null,
    _QuotationFilter.draft => 'draft',
    _QuotationFilter.confirmed => 'confirmed',
    _QuotationFilter.sent => 'sent',
    _QuotationFilter.converted => 'converted',
    _QuotationFilter.expired => 'expired',
    _QuotationFilter.cancelled => 'cancelled',
  };

  void _loadFirstPage() {
    _controller.load(
      page: 1,
      pageSize: 20,
      query: _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim(),
      status: _statusFilter,
      customerId: _customerFilter,
    );
  }

  void _scheduleSearch(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() {
        _selectedId = null;
        _notice = null;
      });
      _loadFirstPage();
    });
  }

  void _resetFilters() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {
      _filter = _QuotationFilter.all;
      _selectedId = null;
      _notice = null;
    });
    _loadFirstPage();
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
    final initialCustomerId =
        (widget.initialCustomerId ?? widget.initialDraft?.customerId)?.trim();
    final initialCurrency = (widget.initialDraft?.currency ?? '').trim();
    final initialLines = widget.initialDraft?.lines ?? const <PricingDraftLine>[];
    final input = await showDialog<CreateQuotationInput>(
      context: context,
      builder: (_) => _QuotationEditorDialog(
        initialCustomerId:
            (initialCustomerId == null || initialCustomerId.isEmpty)
            ? null
            : initialCustomerId,
        initialCurrency: initialCurrency.isEmpty ? null : initialCurrency,
        initialLines: initialLines,
        pricingResult: widget.initialDraft?.result,
      ),
    );
    if (input == null) {
      _dirtyFormGuard.markDirty(false);
      return;
    }
    await _runCommand(() => _controller.create(input));
  }

  Future<void> _navigateToCustomers() async {
    if (!await _dirtyFormGuard.confirmExit(context)) return;
    _dirtyFormGuard.markDirty(false);
    if (mounted) context.go('/customers');
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final initialCustomerId =
        (widget.initialCustomerId ?? widget.initialDraft?.customerId)?.trim();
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
            : pagedState is PagedLoadingNextPage<QuotationViewModel>
            ? pagedState.items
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
        final pageInfo = switch (pagedState) {
          PagedSuccess<QuotationViewModel>() => (
            page: pagedState.page,
            pageSize: pagedState.pageSize,
            total: pagedState.total,
          ),
          PagedLoadingNextPage<QuotationViewModel>() => (
            page: pagedState.page,
            pageSize: pagedState.pageSize,
            total: pagedState.total,
          ),
          PagedFailure<QuotationViewModel>(:final previousData)
            when previousData != null =>
            (
              page: previousData.page,
              pageSize: previousData.pageSize,
              total: previousData.total,
            ),
          _ => null,
        };
        final hasActiveFilters =
            _searchController.text.trim().isNotEmpty ||
            _filter != _QuotationFilter.all ||
            _customerFilter != null;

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
                      if (widget.canCreateQuotation)
                        FilledButton.icon(
                          key: const ValueKey('quotation-new-button'),
                          onPressed: _commandInProgress
                              ? null
                              : _createQuotation,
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
                  if (initialCustomerId != null && initialCustomerId.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(bottom: tokens.spacing.small),
                      child: SalesNoticeBanner(
                        title: _isArabic ? 'سياق العميل' : 'Customer context',
                        message: _isArabic
                            ? 'يتم عرض عروض الأسعار للعميل: $initialCustomerId'
                            : 'Showing quotations for customer: $initialCustomerId',
                        tone: SalesStatusTone.info,
                      ),
                    ),
                  TextField(
                    key: const ValueKey('quotations-search'),
                    controller: _searchController,
                    onChanged: _scheduleSearch,
                    decoration: InputDecoration(
                      labelText: _isArabic
                          ? 'بحث برقم عرض السعر'
                          : 'Search quotation number',
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                  SizedBox(height: tokens.spacing.small),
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
                        onSelected: (_) {
                          setState(() {
                            _filter = filter;
                            _selectedId = null;
                            _notice = null;
                          });
                          _loadFirstPage();
                        },
                      );
                    }).toList(),
                  ),
                  SizedBox(height: tokens.spacing.small),
                  if (visible.isEmpty &&
                      pagedState is PagedLoadingFirstPage<QuotationViewModel>)
                    const SizedBox.shrink()
                  else if (visible.isEmpty &&
                      pagedState is PagedFailure<QuotationViewModel> &&
                      pagedState.previousData == null)
                    const SizedBox.shrink()
                  else if (visible.isEmpty)
                    SalesNoticeBanner(
                      key: ValueKey(
                        hasActiveFilters
                            ? 'quotations-no-results'
                            : 'quotations-empty',
                      ),
                      title: hasActiveFilters
                          ? (_isArabic
                                ? 'لا توجد عروض مطابقة'
                                : 'No matching quotations')
                          : (_isArabic
                                ? 'لا توجد عروض أسعار متاحة.'
                                : 'No quotations available.'),
                      message: hasActiveFilters
                          ? (_isArabic
                                ? 'جرّب تغيير البحث أو عوامل التصفية.'
                                : 'Try changing the search or filters.')
                          : (_isArabic
                                ? 'ستظهر عروض الأسعار هنا.'
                                : 'Quotations will appear here.'),
                      tone: hasActiveFilters
                          ? SalesStatusTone.warning
                          : SalesStatusTone.info,
                      action: hasActiveFilters
                          ? TextButton(
                              key: const ValueKey('quotations-reset-filters'),
                              onPressed: _resetFilters,
                              child: Text(
                                _isArabic
                                    ? 'إعادة تعيين عوامل التصفية'
                                    : 'Reset filters',
                              ),
                            )
                          : null,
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
                    if (pageInfo != null) ...[
                      SizedBox(height: tokens.spacing.small),
                      _QuotationPaginationBar(
                        page: pageInfo.page,
                        pageSize: pageInfo.pageSize,
                        total: pageInfo.total,
                        isArabic: _isArabic,
                        isLoading:
                            pagedState
                                is PagedLoadingNextPage<QuotationViewModel>,
                        onPrevious: _controller.loadPreviousPage,
                        onNext: _controller.loadNextPage,
                      ),
                    ],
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
    final canConfirm =
        widget.canConfirmQuotation && (status == 'draft' || status == 'sent');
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
                if (canConfirm)
                  SalesActionButton(
                    key: ValueKey('${quotation.id}-confirm'),
                    label: _isArabic ? 'تأكيد العرض' : 'Confirm quotation',
                    icon: Icons.check,
                    onPressed: !isExpired && !_commandInProgress
                        ? () => _runCommand(
                            () => _controller.confirm(quotation.id),
                          )
                        : null,
                    disabledReason: isExpired
                        ? '409 ErrQuotationExpired'
                        : null,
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
  const _QuotationEditorDialog({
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
    final now = DateTime.now().toUtc();
    final initialCurrency = (widget.initialCurrency ?? 'YER')
        .trim()
        .toUpperCase();
    final places = CurrencyPlaces.placesFor(initialCurrency);
    _customer = TextEditingController(text: widget.initialCustomerId ?? '');
    _currency = TextEditingController(
      text: initialCurrency.isEmpty ? 'YER' : initialCurrency,
    );
    _number = TextEditingController();
    _issue = TextEditingController(text: _dateText(now));
    _validUntil = TextEditingController(
      text: _dateText(now.add(const Duration(days: 14))),
    );
    final firstLine = widget.initialLines.isEmpty
        ? null
        : widget.initialLines.first;
    _product = TextEditingController(text: firstLine?.productId ?? '');
    _quantity = TextEditingController(
      text: (firstLine?.quantity ?? DecimalMoney.parse('1', places: places))
          .toPlainString(),
    );
    _price = TextEditingController(
      text: (firstLine?.unitPrice ?? DecimalMoney.zero(places: places))
          .toPlainString(),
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
    final lines = <QuotationLineViewModel>[];
    if (widget.initialLines.isEmpty) {
      lines.add(
        QuotationLineViewModel(
          id: null,
          productId: _product.text.trim(),
          uomId: null,
          quantity: quantity,
          unitPrice: price,
          lineDiscountPct: DecimalMoney.zero(places: places),
          taxRate: DecimalMoney.zero(places: places),
          lineTotal: quantity.multiply(price).roundToPlaces(places),
        ),
      );
    } else {
      final result = widget.pricingResult;
      var resultMatchesDraft =
          result != null &&
          result.lines.length == widget.initialLines.length;
      if (resultMatchesDraft) {
        final pricedResult = result;
        for (var index = 0; index < widget.initialLines.length; index++) {
          final draftLine = widget.initialLines[index];
          final pricedLine = pricedResult.lines[index];
          final productId = index == 0
              ? _product.text.trim()
              : draftLine.productId;
          final lineQuantity = index == 0 ? quantity : draftLine.quantity;
          final unitPrice = index == 0 ? price : draftLine.unitPrice;
          if (pricedLine.productId != productId ||
              pricedLine.quantity != lineQuantity ||
              pricedLine.unitPrice != unitPrice) {
            resultMatchesDraft = false;
            break;
          }
        }
      }
      for (var index = 0; index < widget.initialLines.length; index++) {
        final draftLine = widget.initialLines[index];
        final lineQuantity = index == 0 ? quantity : draftLine.quantity;
        final unitPrice = index == 0 ? price : draftLine.unitPrice;
        final lineTotal = resultMatchesDraft
            ? result!.lines[index].total.roundToPlaces(places)
            : lineQuantity.multiply(unitPrice).roundToPlaces(places);
        lines.add(
          QuotationLineViewModel(
            id: null,
            productId: index == 0 ? _product.text.trim() : draftLine.productId,
            uomId: null,
            quantity: lineQuantity,
            unitPrice: unitPrice,
            lineDiscountPct: draftLine.lineDiscountPct,
            taxRate: draftLine.taxRate,
            lineTotal: lineTotal,
          ),
        );
      }
    }
    Navigator.of(context).pop(
      CreateQuotationInput(
        customerId: _customer.text.trim(),
        currency: currency,
        issueDate: issue,
        validUntil: validUntil,
        quotationNumber: _number.text.trim().isEmpty
            ? null
            : _number.text.trim(),
        lines: lines,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return AlertDialog(
      title: Text(isArabic ? 'إنشاء عرض سعر' : 'Create quotation'),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const ValueKey('quotation-create-customer-field'),
                  controller: _customer,
                  decoration: InputDecoration(
                    labelText: isArabic ? 'معرّف العميل' : 'Customer ID',
                  ),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  key: const ValueKey('quotation-create-currency-field'),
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
                  key: const ValueKey('quotation-create-issue'),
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
          child: Text(isArabic ? 'إنشاء' : 'Create'),
        ),
      ],
    );
  }
}
