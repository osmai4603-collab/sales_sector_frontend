import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_api/sales_api.dart';

import '../../../../application/core/application_core.dart';
import '../../../../application/features/reports/reports_controller.dart';
import '../../../../core/themes/design_tokens.dart';
import '../../../../core/widgets/sales_widgets.dart';

class FulfillmentBacklogTab extends StatefulWidget {
  const FulfillmentBacklogTab({super.key, required this.controller});

  final ReportsController controller;

  @override
  State<FulfillmentBacklogTab> createState() => _FulfillmentBacklogTabState();
}

class _FulfillmentBacklogTabState extends State<FulfillmentBacklogTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.controller.loadFulfillmentBacklog();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return ListView(
      padding: EdgeInsets.all(tokens.spacing.medium),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton.icon(
              onPressed: () => context.go('/deliveries/new'),
              icon: const Icon(Icons.local_shipping_outlined),
              label: Text(isArabic ? 'تسجيل تسليم' : 'Record delivery'),
            ),
          ],
        ),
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
                    ? 'تعذر تحميل المتأخرات'
                    : 'Unable to load backlog',
                message: error.message,
                errorCode: error.code?.toString(),
                correlationId: error.correlationId,
                action: TextButton(
                  onPressed: widget.controller.loadFulfillmentBacklog,
                  child: Text(isArabic ? 'إعادة المحاولة' : 'Retry'),
                ),
              );
            }
            if (state is! AsyncSuccess<FulfillmentBacklog>) {
              return const SizedBox.shrink();
            }
            final backlog = state.data;
            return LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: DataTable(
                    columns: [
                      DataColumn(
                        label: Text(
                          isArabic ? 'التسليمات المعلقة' : 'Pending deliveries',
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          isArabic ? 'الفواتير المعلقة' : 'Pending invoices',
                        ),
                      ),
                      DataColumn(label: Text(isArabic ? 'الحالة' : 'Status')),
                    ],
                    rows: [
                      DataRow(
                        cells: [
                          DataCell(
                            SalesNumericText('${backlog.pendingDeliveries}'),
                          ),
                          DataCell(
                            SalesNumericText('${backlog.pendingInvoices}'),
                          ),
                          DataCell(
                            SalesStatusBadge(
                              label: backlog.operational
                                  ? (isArabic ? 'تشغيلي' : 'Operational')
                                  : (isArabic
                                        ? 'غير تشغيلي'
                                        : 'Not operational'),
                              tone: backlog.operational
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
