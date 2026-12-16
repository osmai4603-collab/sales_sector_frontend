import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_api/sales_api.dart';
import 'package:sales_sector_frontend/application/features/features.dart';
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';
import 'package:sales_sector_frontend/repositories/repositories.dart';
import 'package:sales_sector_frontend/ui/screens/reports/reports_screen.dart';

void main() {
  testWidgets('loads operational reports through ReportsController', (
    tester,
  ) async {
    final controller = ReportsController(repository: _FakeReportsRepository());
    final router = GoRouter(
      initialLocation: '/reports',
      routes: [
        GoRoute(
          path: '/reports',
          builder: (context, state) {
            final tabName = state.uri.queryParameters['tab'];
            final tab = ReportsTab.values.firstWhere(
              (value) => value.name == tabName,
              orElse: () => ReportsTab.summary,
            );
            return Scaffold(
              body: ReportsScreen(
                reportsController: controller,
                initialTab: tab,
                initialFrom: '2026-12-01',
                initialTo: '2026-12-11',
              ),
            );
          },
        ),
      ],
    );

    await tester.binding.setSurfaceSize(const Size(1100, 900));
    await tester.pumpWidget(
      MaterialApp.router(
        locale: const Locale('en'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        theme: const SalesCoreTheme().light,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sales summary'), findsWidgets);
    expect(find.text('12500.00 YER'), findsWidgets);

    await tester.tap(find.text('Fulfillment backlog'));
    await tester.pumpAndSettle();
    expect(find.text('Pending deliveries'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.text('Commercial aging'));
    await tester.pumpAndSettle();
    expect(find.text('INV-001'), findsOneWidget);
    expect(find.text('12500.00 YER'), findsOneWidget);

    await tester.binding.setSurfaceSize(null);
    controller.close();
    router.dispose();
  });
}

class _FakeReportsRepository implements ReportsRepository {
  @override
  Future<ApiResult<SalesSummary>> salesSummary({
    required DateTime from,
    required DateTime to,
    RequestContext? context,
  }) async => const ApiSuccess(
    SalesSummary(
      tenantId: 'tenant',
      companyId: 'company',
      amount: '12500',
      quantity: '8',
      operational: true,
      fromDate: '2026-12-01',
      toDate: '2026-12-11',
    ),
  );

  @override
  Future<ApiResult<FulfillmentBacklog>> fulfillmentBacklog({
    RequestContext? context,
  }) async => const ApiSuccess(
    FulfillmentBacklog(
      tenantId: 'tenant',
      companyId: 'company',
      pendingDeliveries: 3,
      pendingInvoices: 2,
      operational: true,
    ),
  );

  @override
  Future<ApiResult<List<CommercialAging>>> commercialAging({
    int page = 1,
    int pageSize = 50,
    RequestContext? context,
  }) async => const ApiSuccess([
    CommercialAging(
      tenantId: 'tenant',
      companyId: 'company',
      invoiceId: 'INV-001',
      openAmount: '12500',
      asOf: '2026-12-11',
      ageDays: 45,
      operational: true,
      source: 'receivables',
    ),
  ]);
}
