import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sales_sector_frontend/core/network/session_controller.dart';
import 'package:sales_sector_frontend/core/di/injection.dart';
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';
import 'package:sales_sector_frontend/ui/routes/app_router.dart';
import 'package:sales_sector_frontend/ui/routes/app_routes.dart';
import 'package:sales_sector_frontend/ui/screens/invoicing/invoicing_screen.dart';
import 'package:sales_sector_frontend/ui/screens/orders/order_approvals_panel.dart';
import 'package:sales_sector_frontend/ui/screens/orders/order_models.dart';
import 'package:sales_sector_frontend/ui/state/app_ui_state_controller.dart';
import 'package:sales_sector_frontend/core/utils/decimal_money.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();
  });

  tearDownAll(() async {
    await sl.reset();
  });

  testWidgets('creator cannot approve own order approval', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        theme: const SalesCoreTheme().light,
        home: Scaffold(
          body: OrderApprovalsPanel(
            approvals: const [
              SalesOrderApprovalData(
                id: 'approval-1',
                type: OrderApprovalType.credit,
                status: OrderApprovalStatus.pending,
                requestedBy: 'creator-1',
                requesterNameEn: 'Creator',
                requesterNameAr: 'المنشئ',
                requestedAt: '2026-01-01',
                titleEn: 'Credit approval',
                titleAr: 'اعتماد ائتماني',
              ),
            ],
            currentUserId: 'creator-1',
            onApprove: (_) {},
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    final approveButton = tester.widget<OutlinedButton>(
      find.byKey(const ValueKey('approve-approval-1')),
    );
    expect(approveButton.onPressed, isNull);
    expect(
      find.byKey(const ValueKey('sod-explanation-approval-1')),
      findsOneWidget,
    );
  });

  testWidgets('different approver can approve pending order approval', (
    tester,
  ) async {
    var approved = false;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        theme: const SalesCoreTheme().light,
        home: Scaffold(
          body: OrderApprovalsPanel(
            approvals: const [
              SalesOrderApprovalData(
                id: 'approval-2',
                type: OrderApprovalType.discount,
                status: OrderApprovalStatus.pending,
                requestedBy: 'creator-1',
                requesterNameEn: 'Creator',
                requesterNameAr: 'المنشئ',
                requestedAt: '2026-01-01',
                titleEn: 'Discount approval',
                titleAr: 'اعتماد الخصم',
              ),
            ],
            currentUserId: 'approver-1',
            onApprove: (_) => approved = true,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byKey(const ValueKey('approve-approval-2')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(approved, isTrue);
  });

  test('invoice creator cannot approve and post own invoice', () {
    final invoice = SalesInvoice(
      invoiceNumber: 'INV-1',
      orderNumber: 'SO-1',
      customerNameEn: 'Customer',
      customerNameAr: 'عميل',
      createdBy: 'creator-1',
      commercialStatus: InvoiceCommercialStatus.draft,
      accountingStatus: InvoiceAccountingStatus.pending,
      subtotal: DecimalMoney.zero(places: 0),
      taxTotal: DecimalMoney.zero(places: 0),
      grandTotal: DecimalMoney.zero(places: 0),
      currency: 'YER',
      issueDate: '2026-01-01',
      lines: const [],
      notes: const [],
    );

    expect(invoice.canApproveAndPost('creator-1'), isFalse);
    expect(invoice.canApproveAndPost('approver-1'), isTrue);
  });

  testWidgets('direct route access is denied without sensitive permission', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final uiState = AppUiStateController(preferences: preferences);
    final session = SessionController();
    session.updateScope(
      const SessionScope(
        userId: 'read-only-user',
        roles: {'sales.read'},
        permissions: {'sales.read'},
        authenticated: true,
      ),
    );
    final appRouter = AppRouter(uiState: uiState, sessionController: session);

    await tester.pumpWidget(
      MaterialApp.router(
        theme: const SalesCoreTheme().light,
        routerConfig: appRouter.router,
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    final protectedRoutes = <String, String>{
      AppRoutes.orders: 'sales.create',
      AppRoutes.deliveriesNew: 'sales.modify',
      AppRoutes.invoices: 'sales.approve',
      AppRoutes.payments: 'sales.modify',
      AppRoutes.returns: 'sales.approve',
    };

    for (final route in protectedRoutes.keys) {
      appRouter.router.go(route);
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        appRouter.router.routeInformationProvider.value.uri.path,
        AppRoutes.reports,
        reason: 'Read-only user must not open $route directly',
      );
    }

    appRouter.dispose();
    uiState.dispose();
    session.dispose();
  });

  testWidgets('authenticated sensitive roles can open their permitted routes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final uiState = AppUiStateController(preferences: preferences);
    final session = SessionController();
    session.updateScope(
      const SessionScope(
        userId: 'sensitive-user',
        roles: {'sales.create', 'sales.approve', 'sales.modify'},
        permissions: {'sales.create', 'sales.approve', 'sales.modify'},
        authenticated: true,
      ),
    );
    final appRouter = AppRouter(uiState: uiState, sessionController: session);

    await tester.pumpWidget(
      MaterialApp.router(
        theme: const SalesCoreTheme().light,
        routerConfig: appRouter.router,
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    for (final route in const [
      AppRoutes.orders,
      AppRoutes.deliveriesNew,
      AppRoutes.invoices,
      AppRoutes.payments,
      AppRoutes.returns,
    ]) {
      appRouter.router.go(route);
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        appRouter.router.routeInformationProvider.value.uri.path,
        route,
        reason: 'Sensitive role must open $route',
      );
    }

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    appRouter.dispose();
    uiState.dispose();
    session.dispose();
  });
}
