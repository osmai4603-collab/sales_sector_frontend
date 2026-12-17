import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../application/core/application_core.dart';
import '../../../../application/features/reports/reports_controller.dart';
import '../../../../application/models/view_models.dart';
import '../../../../core/themes/design_tokens.dart';
import '../../../../core/widgets/sales_widgets.dart';

class CommercialAgingTab extends StatefulWidget {
  const CommercialAgingTab({
    super.key,
    this.initialPage = 1,
    this.initialPageSize = 50,
    required this.controller,
  });

  final int initialPage;
  final int initialPageSize;
  final ReportsController controller;

  @override
  State<CommercialAgingTab> createState() => _CommercialAgingTabState();
}

class _CommercialAgingTabState extends State<CommercialAgingTab> {
  late int _page;
  late int _pageSize;
  String? _error;

  @override
  void initState() {
    super.initState();
    _page = widget.initialPage > 0 ? widget.initialPage : 1;
    if (widget.initialPageSize > 200) {
      _pageSize = 200;
      _error = 'page_size <= 200';
    } else {
      _pageSize = widget.initialPageSize > 0 ? widget.initialPageSize : 50;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.controller.loadCommercialAging(page: _page, pageSize: _pageSize);
      }
    });
  }

  void _load() {
    widget.controller.loadCommercialAging(page: _page, pageSize: _pageSize);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return ListView(
      padding: EdgeInsets.all(tokens.spacing.medium),
      children: [
        Row(
          children: [
            DropdownButton<int>(
              value: _pageSize,
              items: const [25, 50, 100, 200]
                  .map(
                    (value) =>
                        DropdownMenuItem(value: value, child: Text('$value')),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _page = 1;
                    _pageSize = value;
                  });
                  _load();
                }
              },
            ),
            SizedBox(width: tokens.spacing.small),
            Text(isArabic ? 'لكل صفحة' : 'per page'),
            if (_error != null) ...[
              SizedBox(width: tokens.spacing.small),
              Text(_error!, style: TextStyle(color: tokens.colors.dangerFg)),
            ],
          ],
        ),
        SizedBox(height: tokens.spacing.small),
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
                    ? 'تعذر تحميل أعمار الديون'
                    : 'Unable to load aging',
                message: error.message,
                errorCode: error.code?.toString(),
                correlationId: error.correlationId,
                action: TextButton(
                  onPressed: _load,
                  child: Text(isArabic ? 'إعادة المحاولة' : 'Retry'),
                ),
              );
            }
            if (state is AsyncEmpty) {
              return SalesNoticeBanner(
                tone: SalesStatusTone.info,
                title: isArabic ? 'لا توجد بيانات' : 'No data',
                message: isArabic
                    ? 'لا توجد مستحقات مفتوحة في هذه الصفحة.'
                    : 'No open receivables in this page.',
              );
            }
            if (state is! AsyncSuccess<List<CommercialAgingViewModel>>) {
              return const SizedBox.shrink();
            }
            final items = state.data;
            return LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: DataTable(
                    columns: [
                      DataColumn(
                        label: Text(isArabic ? 'الفاتورة' : 'Invoice'),
                      ),
                      DataColumn(
                        label: Text(
                          isArabic ? 'المبلغ المفتوح' : 'Open amount',
                        ),
                      ),
                      DataColumn(
                        label: Text(isArabic ? 'تاريخ التقرير' : 'As of'),
                      ),
                      DataColumn(
                        label: Text(isArabic ? 'عمر الديون' : 'Age days'),
                      ),
                      DataColumn(label: Text(isArabic ? 'الحالة' : 'Status')),
                    ],
                    rows: [
                      for (final item in items)
                        DataRow(
                          cells: [
                            DataCell(SalesNumericText(item.invoiceId)),
                            DataCell(
                              SalesNumericText(
                                item.openAmount.toPlainString(),
                                currency: 'YER',
                              ),
                            ),
                            DataCell(SalesNumericText(item.asOf)),
                            DataCell(SalesNumericText('${item.ageDays}')),
                            DataCell(
                              SalesStatusBadge(
                                label: item.operational
                                    ? (isArabic ? 'تشغيلي' : 'Operational')
                                    : (isArabic
                                          ? 'غير تشغيلي'
                                          : 'Not operational'),
                                tone: item.operational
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
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: _page > 1
                  ? () {
                      setState(() => _page--);
                      _load();
                    }
                  : null,
              icon: const Icon(Icons.chevron_left),
            ),
            Text('$_page'),
            IconButton(
              onPressed: () {
                setState(() => _page++);
                _load();
              },
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ],
    );
  }
}
