import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sales_api/sales_api.dart';

import '../../../application/core/application_core.dart';
import '../../../application/features/features.dart';
import '../../../application/models/models.dart';
import '../../../core/di/injection.dart';
import '../../../core/themes/design_tokens.dart';
import '../../../core/utils/currency_places.dart';
import '../../../core/utils/decimal_money.dart';
import '../../../core/widgets/sales_action_button.dart';
import '../../../core/widgets/sales_confirm_dialog.dart';
import '../../../core/widgets/sales_notice_banner.dart';
import '../../../core/widgets/sales_status_badge.dart';
import '../../../repositories/repositories.dart';
import 'return_lifecycle_stepper.dart';

class SalesReturnRecord {
  const SalesReturnRecord({
    required this.returnNumber,
    required this.customerName,
    required this.invoiceNumber,
    required this.reason,
    required this.requestedDate,
    required this.stage,
    this.creditNoteNumber,
  });

  final String returnNumber;
  final String customerName;
  final String invoiceNumber;
  final String reason;
  final String requestedDate;
  final SalesReturnStage stage;
  final String? creditNoteNumber;
}

class SalesReturnsScreen extends StatefulWidget {
  const SalesReturnsScreen({
    super.key,
    this.returnRecord,
    this.returnsController,
    this.canCreateReturns = true,
    this.canApproveReturns = true,
    this.canModifyReturns = true,
  });

  final SalesReturnRecord? returnRecord;
  final ReturnsController? returnsController;
  final bool canCreateReturns;
  final bool canApproveReturns;
  final bool canModifyReturns;

  @override
  State<SalesReturnsScreen> createState() => _SalesReturnsScreenState();
}

class _SalesReturnsScreenState extends State<SalesReturnsScreen> {
  late final ReturnsController _controller;
  late final bool _ownsController;
  String? _selectedId;
  bool _commandInProgress = false;
  String? _actionFeedback;
  bool _actionSucceeded = false;

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';

  @override
  void initState() {
    super.initState();
    _ownsController =
        widget.returnRecord == null && widget.returnsController == null;
    _controller =
        widget.returnsController ??
        (widget.returnRecord == null
            ? sl<ReturnsController>()
            : ReturnsController(repository: _PreviewReturnsRepository()));
    if (widget.returnRecord == null) {
      _controller.load();
    }
  }

  @override
  void dispose() {
    if (_ownsController) _controller.close();
    super.dispose();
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

  String _formatActionError(ApiError error) {
    final message = switch (error.statusCode) {
      403 => _isArabic
          ? 'ليست لديك صلاحية تنفيذ هذا الإجراء. يلزم توفر صلاحية اعتماد المبيعات.'
          : 'You are not authorized to perform this action. The sales approval permission is required.',
      409 => _isArabic
          ? 'تغيرت حالة السجل قبل تنفيذ العملية. تم تحديث التفاصيل؛ راجع الحالة الحالية.'
          : 'The record changed before the action completed. Details were refreshed; review the current status.',
      422 => _isArabic
          ? 'تعذر تنفيذ الإجراء بسبب قواعد التحقق. راجع الحالة والبيانات ثم حاول مجددًا.'
          : 'The action could not be completed because validation rules were not met. Review the record details before retrying.',
      _ => error.message,
    };
    final formatted = _formatApiError(error);
    if (message == error.message) return formatted;
    return [
      message,
      if (error.message.isNotEmpty) error.message,
      if (error.correlationId != null && error.correlationId!.isNotEmpty)
        '${_isArabic ? 'معرّف الارتباط' : 'Correlation ID'}: ${error.correlationId}',
    ].join(' ');
  }

  SalesReturnRecord _fromViewModel(SalesReturnViewModel vm) {
    final stage = switch (vm.status.toLowerCase()) {
      'approved' => SalesReturnStage.approved,
      'inspected' => SalesReturnStage.inspected,
      'completed' => SalesReturnStage.completed,
      'rejected' => SalesReturnStage.rejected,
      _ => SalesReturnStage.requested,
    };
    return SalesReturnRecord(
      returnNumber: vm.returnNumber?.isNotEmpty == true
          ? vm.returnNumber!
          : vm.id,
      customerName: vm.originalInvoiceId?.isNotEmpty == true
          ? vm.originalInvoiceId!
          : vm.deliveryId ?? '—',
      invoiceNumber: vm.originalInvoiceId?.isNotEmpty == true
          ? vm.originalInvoiceId!
          : '—',
      reason: vm.reason,
      requestedDate: '—',
      stage: stage,
    );
  }

  Future<void> _selectReturn(SalesReturnViewModel vm) async {
    setState(() => _selectedId = vm.id);
    await _controller.get(vm.id);
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _runCommand(
    Future<CommandState<SalesReturnViewModel>> Function() action,
  ) async {
    if (_commandInProgress) return;
    setState(() => _commandInProgress = true);
    final result = await action();
    if (!mounted) return;
    setState(() => _commandInProgress = false);
    if (result is CommandSuccess<SalesReturnViewModel>) {
      setState(() {
        _actionSucceeded = true;
        _actionFeedback = _isArabic
            ? 'تمت العملية بنجاح.'
            : 'Operation completed successfully.';
        _selectedId = result.result.id;
      });
    } else if (result is CommandFailure<SalesReturnViewModel>) {
      if (result.error.statusCode == 409 && _selectedId != null) {
        await _controller.get(_selectedId!);
      }
      if (!mounted) return;
      setState(() {
        _actionSucceeded = false;
        _actionFeedback = _formatActionError(result.error);
      });
    }
  }

  Future<void> _reject(SalesReturnRecord record) async {
    final confirmed = await SalesConfirmDialog.show(
      context,
      title: _isArabic ? 'رفض المرتجع' : 'Reject return',
      message: _isArabic
          ? 'هذا الإجراء نهائي. لا يقبل عقد واجهة الرفض سببًا منفصلًا. هل تريد المتابعة؟'
          : 'This action is final. The reject API contract does not accept a separate reason. Continue?',
      confirmLabel: _isArabic ? 'رفض نهائي' : 'Confirm reject',
      cancelLabel: _isArabic ? 'إلغاء' : 'Cancel',
      tone: SalesStatusTone.danger,
      details: Directionality(
        textDirection: TextDirection.ltr,
        child: Text(record.returnNumber),
      ),
    );
    if (!confirmed || !mounted || _selectedId == null) return;
    await _runCommand(
      () => _controller.reject(
        _selectedId!,
        context: RequestContext(idempotencyKey: generateIdempotencyKey()),
      ),
    );
  }

  Future<void> _approve(SalesReturnRecord record) async {
    final confirmed = await SalesConfirmDialog.show(
      context,
      title: _isArabic ? 'اعتماد المرتجع' : 'Approve return',
      message: _isArabic
          ? 'اعتماد المرتجع سيؤكد دورة الإرجاع. هل تريد المتابعة؟'
          : 'Approving the return confirms the return lifecycle. Continue?',
      confirmLabel: _isArabic ? 'اعتماد' : 'Approve',
      cancelLabel: _isArabic ? 'إلغاء' : 'Cancel',
      tone: SalesStatusTone.warning,
      details: Directionality(
        textDirection: TextDirection.ltr,
        child: Text(record.returnNumber),
      ),
    );
    if (!confirmed || !mounted || _selectedId == null) return;
    await _runCommand(
      () => _controller.approve(
        _selectedId!,
        context: RequestContext(idempotencyKey: generateIdempotencyKey()),
      ),
    );
  }

  Future<void> _inspect(SalesReturnRecord record) async {
    final confirmed = await SalesConfirmDialog.show(
      context,
      title: _isArabic ? 'تأكيد فحص المرتجع' : 'Confirm return inspection',
      message: _isArabic
          ? 'سيتم تسجيل اكتمال فحص البنود المسترجعة.'
          : 'This records that the returned lines have been inspected.',
      confirmLabel: _isArabic ? 'تأكيد الفحص' : 'Confirm inspection',
      cancelLabel: _isArabic ? 'إلغاء' : 'Cancel',
      tone: SalesStatusTone.warning,
      details: Directionality(
        textDirection: TextDirection.ltr,
        child: Text(record.returnNumber),
      ),
    );
    if (!confirmed || !mounted || _selectedId == null) return;
    await _runCommand(
      () => _controller.inspect(
        _selectedId!,
        context: RequestContext(idempotencyKey: generateIdempotencyKey()),
      ),
    );
  }

  Future<void> _complete(SalesReturnRecord record) async {
    final confirmed = await SalesConfirmDialog.show(
      context,
      title: _isArabic
          ? 'إكمال المرتجع نهائيًا'
          : 'Complete return permanently',
      message: _isArabic
          ? 'الإكمال نهائي وقد ينشئ إشعارًا دائنًا ويحرك أثر المخزون.'
          : 'Completion is irreversible and may create a credit note and inventory effect.',
      confirmLabel: _isArabic ? 'إكمال نهائي' : 'Complete permanently',
      cancelLabel: _isArabic ? 'عودة' : 'Go back',
      tone: SalesStatusTone.danger,
      details: Directionality(
        textDirection: TextDirection.ltr,
        child: Text(record.returnNumber),
      ),
    );
    if (!confirmed || !mounted || _selectedId == null) return;
    await _runCommand(
      () => _controller.complete(
        _selectedId!,
        context: RequestContext(idempotencyKey: generateIdempotencyKey()),
      ),
    );
  }

  Future<void> _createReturn() async {
    final input = await showDialog<SalesReturnViewModel>(
      context: context,
      builder: (_) => const _CreateReturnDialog(),
    );
    if (input == null || !mounted) return;
    await _runCommand(
      () => _controller.request(
        input,
        context: RequestContext(idempotencyKey: generateIdempotencyKey()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.returnRecord != null) {
      return _buildPreview(
        widget.returnRecord!,
        widget.returnsController != null,
      );
    }
    final tokens = SalesThemeTokens.of(context);
    return BlocBuilder<ReturnsController, PagedState<SalesReturnViewModel>>(
      bloc: _controller,
      builder: (context, state) {
        final items = state is PagedSuccess<SalesReturnViewModel>
            ? state.items
            : const <SalesReturnViewModel>[];
        if (_selectedId == null && items.isNotEmpty) {
          _selectedId = items.first.id;
        }
        SalesReturnViewModel? selected;
        for (final item in items) {
          if (item.id == _selectedId) selected = item;
        }
        selected ??= items.isEmpty ? null : items.first;

        SalesReturnRecord? record;
        if (selected != null) record = _fromViewModel(selected);
        if (_controller.detailState is AsyncSuccess<SalesReturnViewModel>) {
          record = _fromViewModel(
            (_controller.detailState as AsyncSuccess<SalesReturnViewModel>)
                .data,
          );
        }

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
                    spacing: tokens.spacing.medium,
                    runSpacing: tokens.spacing.small,
                    children: [
                      Text(
                        _isArabic ? 'مرتجعات المبيعات' : 'Sales returns',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      if (widget.canCreateReturns)
                        SalesActionButton(
                          key: const ValueKey('returns-new-button'),
                          label: _isArabic ? 'مرتجع جديد' : 'New return',
                          icon: Icons.add,
                          onPressed: _commandInProgress ? null : _createReturn,
                        ),
                    ],
                  ),
                  SizedBox(height: tokens.spacing.medium),
                  if (state is PagedLoadingFirstPage<SalesReturnViewModel>)
                    const Center(
                      key: ValueKey('returns-loading'),
                      child: CircularProgressIndicator(),
                    )
                  else if (state is PagedFailure<SalesReturnViewModel>)
                    SalesNoticeBanner(
                      key: const ValueKey('returns-error'),
                      title: _isArabic
                          ? 'تعذر تحميل المرتجعات'
                          : 'Unable to load returns',
                      message: _formatApiError(state.error),
                      tone: SalesStatusTone.danger,
                    )
                  else if (state is PagedEmpty<SalesReturnViewModel>)
                    _EmptyState(isArabic: _isArabic)
                  else ...[
                    if (items.isNotEmpty)
                      _ReturnList(
                        items: items,
                        selectedId: _selectedId,
                        isArabic: _isArabic,
                        onSelected: _selectReturn,
                      ),
                    SizedBox(height: tokens.spacing.medium),
                    if (_controller.detailState
                        is AsyncLoading<SalesReturnViewModel>)
                      const LinearProgressIndicator(
                        key: ValueKey('return-detail-loading'),
                      )
                    else if (_controller.detailState
                        is AsyncFailure<SalesReturnViewModel>)
                      SalesNoticeBanner(
                        key: const ValueKey('return-detail-error'),
                        title: _isArabic
                            ? 'تعذر تحميل تفاصيل المرتجع'
                            : 'Unable to load return details',
                        message: _formatApiError(
                          (_controller.detailState
                                  as AsyncFailure<SalesReturnViewModel>)
                              .error,
                        ),
                        tone: SalesStatusTone.danger,
                      )
                    else if (record != null)
                      _buildRecord(context, record),
                  ],
                  if (_actionFeedback != null) ...[
                    SizedBox(height: tokens.spacing.medium),
                    SalesNoticeBanner(
                      key: const ValueKey('returns-action-feedback'),
                      title: _actionSucceeded
                          ? (_isArabic ? 'تمت العملية' : 'Operation succeeded')
                          : (_isArabic
                                ? 'تعذر إتمام العملية'
                                : 'Operation failed'),
                      message: _actionFeedback!,
                      tone: _actionSucceeded
                          ? SalesStatusTone.success
                          : SalesStatusTone.danger,
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPreview(SalesReturnRecord record, bool hasController) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: SalesLayout.maxContentWidth,
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(
              SalesThemeTokens.of(context).spacing.medium,
            ),
            child: _buildRecord(context, record),
          ),
        ),
      ),
    );
  }

  Widget _buildRecord(BuildContext context, SalesReturnRecord record) {
    final tokens = SalesThemeTokens.of(context);
    final canApprove =
        widget.canApproveReturns &&
        record.stage == SalesReturnStage.requested;
    final canInspect =
        widget.canModifyReturns &&
        record.stage == SalesReturnStage.approved;
    final canComplete =
        widget.canModifyReturns &&
        record.stage == SalesReturnStage.inspected;
    final canReject =
        widget.canApproveReturns &&
        (record.stage == SalesReturnStage.requested ||
            record.stage == SalesReturnStage.approved);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ReturnSummaryCard(record: record, isArabic: _isArabic),
        SizedBox(height: tokens.spacing.medium),
        _SectionCard(
          title: _isArabic ? 'مراحل دورة المرتجع' : 'Return lifecycle',
          child: ReturnLifecycleStepper(
            stage: record.stage,
            isArabic: _isArabic,
          ),
        ),
        if (record.stage == SalesReturnStage.completed) ...[
          SizedBox(height: tokens.spacing.medium),
          SalesNoticeBanner(
            key: const ValueKey('return-credit-note-generated'),
            title: _isArabic
                ? 'تم إنشاء الإشعار الدائن تلقائيًا'
                : 'Credit note automatically generated',
            message: _isArabic
                ? 'أُكمل المرتجع ${record.returnNumber}.'
                : 'Return ${record.returnNumber} is completed.',
            tone: SalesStatusTone.success,
          ),
        ],
        if (record.stage != SalesReturnStage.rejected) ...[
          SizedBox(height: tokens.spacing.medium),
          Wrap(
            spacing: tokens.spacing.small,
            runSpacing: tokens.spacing.small,
            children: [
              SalesActionButton(
                key: const ValueKey('returns-approve'),
                label: _isArabic ? 'اعتماد' : 'Approve',
                loading: _commandInProgress,
                onPressed: canApprove && !_commandInProgress
                    ? () => _approve(record)
                    : null,
              ),
              SalesActionButton(
                key: const ValueKey('returns-inspect'),
                label: _isArabic ? 'تسجيل الفحص' : 'Record inspection',
                loading: _commandInProgress,
                onPressed: canInspect && !_commandInProgress
                    ? () => _inspect(record)
                    : null,
              ),
              SalesActionButton(
                key: const ValueKey('returns-complete'),
                label: _isArabic ? 'إكمال المرتجع' : 'Complete return',
                tone: SalesButtonTone.destructive,
                loading: _commandInProgress,
                onPressed: canComplete && !_commandInProgress
                    ? () => _complete(record)
                    : null,
              ),
              if (canReject)
                SalesActionButton(
                  key: const ValueKey('returns-reject'),
                  label: _isArabic ? 'رفض المرتجع' : 'Reject return',
                  tone: SalesButtonTone.destructive,
                  loading: _commandInProgress,
                  onPressed: !_commandInProgress ? () => _reject(record) : null,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _PreviewReturnsRepository implements ReturnsRepository {
  @override
  Future<ApiResult<PageResult<SalesReturn>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  }) async =>
      ApiResult<PageResult<SalesReturn>>.failure(UnknownError('Preview mode'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.isArabic});
  final bool isArabic;

  @override
  Widget build(BuildContext context) => Center(
    key: const ValueKey('returns-empty'),
    child: Padding(
      padding: EdgeInsets.all(SalesThemeTokens.of(context).spacing.large),
      child: Text(isArabic ? 'لا توجد مرتجعات.' : 'No sales returns found'),
    ),
  );
}

class _ReturnList extends StatelessWidget {
  const _ReturnList({
    required this.items,
    required this.selectedId,
    required this.isArabic,
    required this.onSelected,
  });
  final List<SalesReturnViewModel> items;
  final String? selectedId;
  final bool isArabic;
  final ValueChanged<SalesReturnViewModel> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    return _SectionCard(
      title: isArabic ? 'قائمة المرتجعات' : 'Returns',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final item in items)
            Card(
              margin: EdgeInsets.only(bottom: tokens.spacing.small),
              child: ListTile(
                key: ValueKey('return-list-${item.id}'),
                selected: item.id == selectedId,
                title: Text(
                  item.returnNumber?.isNotEmpty == true
                      ? item.returnNumber!
                      : item.id,
                  textDirection: TextDirection.ltr,
                ),
                subtitle: Text(item.reason),
                onTap: () => onSelected(item),
              ),
            ),
        ],
      ),
    );
  }
}

class _CreateReturnDialog extends StatefulWidget {
  const _CreateReturnDialog();

  @override
  State<_CreateReturnDialog> createState() => _CreateReturnDialogState();
}

class _CreateReturnDialogState extends State<_CreateReturnDialog> {
  final _formKey = GlobalKey<FormState>();
  final _invoiceController = TextEditingController();
  final _deliveryController = TextEditingController();
  final _reasonController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');

  @override
  void dispose() {
    _invoiceController.dispose();
    _deliveryController.dispose();
    _reasonController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final places = CurrencyPlaces.placesFor('YER');
    final quantity = DecimalMoney.parse(
      _quantityController.text,
      places: places,
    );
    if (quantity.isZero || quantity.isNegative) return;
    Navigator.of(context).pop(
      SalesReturnViewModel(
        id: '',
        status: ReturnStatus.requested,
        reason: _reasonController.text.trim(),
        originalInvoiceId: _invoiceController.text.trim(),
        deliveryId: _deliveryController.text.trim().isEmpty
            ? null
            : _deliveryController.text.trim(),
        lines: [
          ReturnLineViewModel(
            quantity: quantity,
            unitPrice: DecimalMoney.zero(places: places),
            discount: DecimalMoney.zero(places: places),
            taxRate: DecimalMoney.zero(places: places),
            netAmount: DecimalMoney.zero(places: places),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return AlertDialog(
      title: Text(isArabic ? 'إنشاء مرتجع' : 'Create sales return'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const ValueKey('return-original-invoice'),
                  controller: _invoiceController,
                  decoration: InputDecoration(
                    labelText: isArabic
                        ? 'معرّف الفاتورة الأصلية'
                        : 'Original invoice ID',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? (isArabic ? 'مطلوب' : 'Required')
                      : null,
                ),
                TextFormField(
                  key: const ValueKey('return-delivery'),
                  controller: _deliveryController,
                  decoration: InputDecoration(
                    labelText: isArabic
                        ? 'معرّف التسليم (اختياري)'
                        : 'Delivery ID (optional)',
                  ),
                ),
                TextFormField(
                  key: const ValueKey('return-reason'),
                  controller: _reasonController,
                  decoration: InputDecoration(
                    labelText: isArabic ? 'سبب الإرجاع' : 'Return reason',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? (isArabic ? 'مطلوب' : 'Required')
                      : null,
                ),
                TextFormField(
                  key: const ValueKey('return-quantity'),
                  controller: _quantityController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: isArabic
                        ? 'الكمية المراد إرجاعها'
                        : 'Quantity to return',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return isArabic ? 'مطلوب' : 'Required';
                    }
                    try {
                      final quantity = DecimalMoney.parse(
                        value,
                        places: CurrencyPlaces.placesFor('YER'),
                      );
                      return quantity.isZero || quantity.isNegative
                          ? (isArabic
                                ? 'يجب أن تكون الكمية أكبر من صفر'
                                : 'Quantity must be greater than zero')
                          : null;
                    } on FormatException {
                      return isArabic ? 'قيمة غير صحيحة' : 'Invalid number';
                    }
                  },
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
        SalesActionButton(
          key: const ValueKey('return-create-confirm'),
          label: isArabic ? 'إنشاء' : 'Create',
          onPressed: _submit,
        ),
      ],
    );
  }
}

class _ReturnSummaryCard extends StatelessWidget {
  const _ReturnSummaryCard({required this.record, required this.isArabic});
  final SalesReturnRecord record;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    return _SectionCard(
      title: isArabic ? 'تفاصيل المرتجع' : 'Return details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              _DetailField(
                label: isArabic ? 'رقم المرتجع' : 'Return number',
                value: record.returnNumber,
                direction: TextDirection.ltr,
              ),
              SalesStatusBadge(
                label: _stageLabel(record.stage, isArabic),
                tone: record.stage == SalesReturnStage.rejected
                    ? SalesStatusTone.danger
                    : SalesStatusTone.success,
              ),
            ],
          ),
          SizedBox(height: tokens.spacing.medium),
          Wrap(
            spacing: tokens.spacing.large,
            runSpacing: tokens.spacing.medium,
            children: [
              _DetailField(
                label: isArabic ? 'العميل' : 'Customer',
                value: record.customerName,
              ),
              _DetailField(
                label: isArabic ? 'رقم الفاتورة' : 'Invoice number',
                value: record.invoiceNumber,
                direction: TextDirection.ltr,
              ),
              _DetailField(
                label: isArabic ? 'تاريخ الطلب' : 'Requested date',
                value: record.requestedDate,
                direction: TextDirection.ltr,
              ),
              _DetailField(
                label: isArabic ? 'سبب الإرجاع' : 'Return reason',
                value: record.reason,
              ),
            ],
          ),
          if (record.creditNoteNumber != null) ...[
            SizedBox(height: tokens.spacing.medium),
            Text(
              '${isArabic ? 'الإشعار الدائن' : 'Credit note'} · ${record.creditNoteNumber}',
              textDirection: TextDirection.ltr,
            ),
          ],
        ],
      ),
    );
  }

  String _stageLabel(SalesReturnStage stage, bool isArabic) => switch (stage) {
    SalesReturnStage.requested => isArabic ? 'مطلوب' : 'Requested',
    SalesReturnStage.approved => isArabic ? 'معتمد' : 'Approved',
    SalesReturnStage.inspected => isArabic ? 'تم الفحص' : 'Inspected',
    SalesReturnStage.completed => isArabic ? 'مكتمل' : 'Completed',
    SalesReturnStage.rejected => isArabic ? 'مرفوض' : 'Rejected',
  };
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});
  final String title;
  final Widget child;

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
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          SizedBox(height: tokens.spacing.medium),
          child,
        ],
      ),
    );
  }
}

class _DetailField extends StatelessWidget {
  const _DetailField({
    required this.label,
    required this.value,
    this.direction,
  });
  final String label;
  final String value;
  final TextDirection? direction;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 140, maxWidth: 340),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: tokens.colors.textSecondary,
            ),
          ),
          SizedBox(height: tokens.spacing.extraSmall),
          Text(value, textDirection: direction),
        ],
      ),
    );
  }
}
