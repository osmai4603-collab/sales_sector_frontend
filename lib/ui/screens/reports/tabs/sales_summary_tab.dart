import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../application/core/application_core.dart';
import '../../../../application/features/reports/reports_controller.dart';
import '../../../../application/models/view_models.dart';
import '../../../../core/themes/design_tokens.dart';
import '../../../../core/widgets/sales_widgets.dart';

class SalesSummaryTab extends StatefulWidget {
  const SalesSummaryTab({
    super.key,
    this.initialFrom,
    this.initialTo,
    required this.controller,
  });

  final String? initialFrom;
  final String? initialTo;
  final ReportsController controller;

  @override
  State<SalesSummaryTab> createState() => _SalesSummaryTabState();
}

class _SalesSummaryTabState extends State<SalesSummaryTab> {
  late final TextEditingController _fromController;
  late final TextEditingController _toController;
  String? _error;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final initialFrom = DateTime.tryParse(widget.initialFrom ?? '');
    final initialTo = DateTime.tryParse(widget.initialTo ?? '');
    _fromController = TextEditingController(
      text: (initialFrom ?? now.subtract(const Duration(days: 30)))
          .toIso8601String()
          .substring(0, 10),
    );
    _toController = TextEditingController(
      text: (initialTo ?? now).toIso8601String().substring(0, 10),
    );
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  void _validate() {
    final from = DateTime.tryParse(_fromController.text);
    final to = DateTime.tryParse(_toController.text);
    final error = from == null || to == null
        ? 'Enter valid Gregorian dates'
        : from.isAfter(to)
        ? 'from > to'
        : null;
    setState(() => _error = error);
    if (error == null) {
      widget.controller.loadSalesSummary(from: from!, to: to!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return ListView(
      padding: EdgeInsets.all(tokens.spacing.medium),
      children: [
        Wrap(
          spacing: tokens.spacing.small,
          runSpacing: tokens.spacing.small,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            SizedBox(
              width: 180,
              child: TextField(
                controller: _fromController,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(labelText: 'From / من'),
              ),
            ),
            SizedBox(
              width: 180,
              child: TextField(
                controller: _toController,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(labelText: 'To / إلى'),
              ),
            ),
            FilledButton(
              onPressed: _validate,
              child: Text(isArabic ? 'تطبيق' : 'Apply'),
            ),
          ],
        ),
        if (_error != null)
          Padding(
            padding: EdgeInsets.only(top: tokens.spacing.small),
            child: Text(
              _error!,
              style: TextStyle(color: tokens.colors.dangerFg),
            ),
          ),
        SizedBox(height: tokens.spacing.medium),
        BlocBuilder<ReportsController, AsyncViewState<Object>>(
          bloc: widget.controller,
          builder: (context, state) {
            if (state is AsyncLoading<Object> ||
                state is AsyncInitial<Object>) {
              return Padding(
                padding: EdgeInsets.all(tokens.spacing.largeMedium),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (state is AsyncFailure) {
              final error = (state as AsyncFailure).error;
              return SalesNoticeBanner(
                tone: SalesStatusTone.danger,
                title: isArabic
                    ? 'تعذر تحميل الملخص'
                    : 'Unable to load summary',
                message: error.message,
                errorCode: error.code?.toString(),
                correlationId: error.correlationId,
                action: TextButton(
                  onPressed: () => _validate(),
                  child: Text(isArabic ? 'إعادة المحاولة' : 'Retry'),
                ),
              );
            }
            if (state is! AsyncSuccess<SalesSummaryViewModel>) {
              if (state is AsyncEmpty<Object>) {
                return SalesNoticeBanner(
                  tone: SalesStatusTone.info,
                  title: isArabic ? 'لا توجد بيانات' : 'No data',
                  message: isArabic
                      ? 'لا يوجد ملخص مبيعات للفترة المحددة.'
                      : 'No sales summary is available for this period.',
                );
              }
              return const SizedBox.shrink();
            }
            final summary = state.data;
            return LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: DataTable(
                    columns: [
                      DataColumn(label: Text(isArabic ? 'من' : 'From')),
                      DataColumn(label: Text(isArabic ? 'إلى' : 'To')),
                      DataColumn(label: Text(isArabic ? 'الكمية' : 'Quantity')),
                      DataColumn(label: Text(isArabic ? 'المبيعات' : 'Sales')),
                      DataColumn(
                        label: Text(isArabic ? 'الحالة' : 'Operational'),
                      ),
                    ],
                    rows: [
                      DataRow(
                        cells: [
                          DataCell(SalesNumericText(summary.fromDate)),
                          DataCell(SalesNumericText(summary.toDate)),
                          DataCell(
                            SalesNumericText(summary.quantity.toPlainString()),
                          ),
                          DataCell(
                            SalesNumericText(
                              summary.amount.toPlainString(),
                              currency: 'YER',
                            ),
                          ),
                          DataCell(
                            SalesStatusBadge(
                              label: summary.operational
                                  ? (isArabic ? 'تشغيلي' : 'Operational')
                                  : (isArabic
                                        ? 'غير تشغيلي'
                                        : 'Not operational'),
                              tone: summary.operational
                                  ? SalesStatusTone.success
                                  : SalesStatusTone.warning,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
