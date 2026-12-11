import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/themes/design_tokens.dart';
import '../../../core/widgets/sales_action_button.dart';
import '../../../core/widgets/sales_notice_banner.dart';
import '../../../core/widgets/sales_status_badge.dart';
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

  static const sample = SalesReturnRecord(
    returnNumber: 'RET-2026-00027',
    customerName: 'Al-Ufuq Industrial Supplies Est.',
    invoiceNumber: 'INV-2026-00312',
    reason: 'Damaged packaging',
    requestedDate: '2026-12-09',
    stage: SalesReturnStage.completed,
    creditNoteNumber: 'CN-2026-00042',
  );
}

class SalesReturnsScreen extends StatelessWidget {
  const SalesReturnsScreen({super.key, this.returnRecord});

  final SalesReturnRecord? returnRecord;

  bool _isArabic(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'ar';

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = _isArabic(context);
    final record = returnRecord ?? SalesReturnRecord.sample;
    final gapMessage = isArabic
        ? 'الإجراء غير متاح حاليًا: يتطلب RejectReturn صلاحية sales.approve بينما تعديل طلب المرتجع يتطلب sales.modify. تعارض الصلاحيات GAP-008 يمنع تنفيذ الرفض.'
        : 'RejectReturn requires sales.approve, while modifying a return request requires sales.modify. This permission conflict (GAP-008) blocks rejection.';

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: SalesLayout.maxContentWidth),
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
                          isArabic ? 'مرتجعات المبيعات' : 'Sales returns',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        SizedBox(height: tokens.spacing.extraSmall),
                        Text(
                          isArabic
                              ? 'مراجعة دورة المرتجع ومراحل اعتماده.'
                              : 'Review the return request and its approval lifecycle.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: tokens.colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    SalesStatusBadge(
                      label: isArabic ? 'معاينة · بلا API' : 'UI preview · no API calls',
                      tone: SalesStatusTone.info,
                      dense: true,
                    ),
                  ],
                ),
                SizedBox(height: tokens.spacing.medium),
                _ReturnSummaryCard(record: record, isArabic: isArabic),
                SizedBox(height: tokens.spacing.medium),
                _SectionCard(
                  title: isArabic ? 'مراحل دورة المرتجع' : 'Return lifecycle',
                  child: ReturnLifecycleStepper(
                    stage: record.stage,
                    isArabic: isArabic,
                  ),
                ),
                if (record.stage == SalesReturnStage.completed) ...[
                  SizedBox(height: tokens.spacing.medium),
                  SalesNoticeBanner(
                    key: const ValueKey('return-credit-note-generated'),
                    title: isArabic
                        ? 'تم إنشاء الإشعار الدائن تلقائيًا'
                        : 'Credit note automatically generated',
                    message: isArabic
                        ? 'أُكمل المرتجع ${record.returnNumber} وتم إنشاء الإشعار الدائن ${record.creditNoteNumber ?? '—'}.'
                        : 'Return ${record.returnNumber} is completed. Credit note ${record.creditNoteNumber ?? '—'} was generated automatically.',
                    tone: SalesStatusTone.success,
                    action: TextButton.icon(
                      key: const ValueKey('returns-invoices-link'),
                      onPressed: () => context.go('/invoices'),
                      icon: const Icon(Icons.receipt_long_outlined),
                      label: Text(
                        isArabic
                            ? 'عرض الإشعار الدائن في الفواتير'
                            : 'View credit note in invoices',
                      ),
                    ),
                  ),
                ],
                SizedBox(height: tokens.spacing.medium),
                SalesNoticeBanner(
                  key: const ValueKey('returns-gap-008-notice'),
                  title: isArabic
                      ? 'الرفض معطل — GAP-008'
                      : 'Rejection disabled — GAP-008',
                  message: gapMessage,
                  tone: SalesStatusTone.warning,
                ),
                SizedBox(height: tokens.spacing.medium),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SalesActionButton(
                    key: const ValueKey('returns-reject'),
                    label: isArabic ? 'رفض المرتجع' : 'Reject return',
                    tone: SalesButtonTone.destructive,
                    icon: Icons.block_outlined,
                    disabledReason: gapMessage,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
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
    final theme = Theme.of(context);

    return _SectionCard(
      title: isArabic ? 'تفاصيل المرتجع' : 'Return details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: tokens.spacing.medium,
            runSpacing: tokens.spacing.small,
            children: [
              _DetailField(
                label: isArabic ? 'رقم المرتجع' : 'Return number',
                value: record.returnNumber,
                direction: TextDirection.ltr,
              ),
              SalesStatusBadge(
                label: _stageLabel(record.stage, isArabic),
                tone: SalesStatusTone.success,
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
              style: theme.textTheme.bodyMedium?.copyWith(
                color: tokens.colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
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
  };
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final theme = Theme.of(context);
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
          Text(title, style: theme.textTheme.titleMedium),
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
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 140, maxWidth: 340),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: tokens.colors.textSecondary,
            ),
          ),
          SizedBox(height: tokens.spacing.extraSmall),
          Text(value, textDirection: direction, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
