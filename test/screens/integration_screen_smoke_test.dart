import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_sector_frontend/app/sales_app.dart';
import 'package:sales_sector_frontend/core/di/injection.dart';
import 'package:sales_sector_frontend/core/network/session_controller.dart';
import 'package:sales_sector_frontend/ui/layouts/app_shell.dart';
import 'package:sales_sector_frontend/ui/screens/catalog/product_catalog_screen.dart';
import 'package:sales_sector_frontend/ui/screens/customers/customers_screen.dart';
import 'package:sales_sector_frontend/ui/screens/deliveries/delivery_recording_screen.dart';
import 'package:sales_sector_frontend/ui/screens/invoicing/invoicing_screen.dart';
import 'package:sales_sector_frontend/ui/screens/orders/sales_orders_screen.dart';
import 'package:sales_sector_frontend/ui/screens/payments/payments_screen.dart';
import 'package:sales_sector_frontend/ui/screens/pricing/pricing_simulator_screen.dart';
import 'package:sales_sector_frontend/ui/screens/quotations/quotations_screen.dart';
import 'package:sales_sector_frontend/ui/screens/reports/reports_screen.dart';
import 'package:sales_sector_frontend/ui/screens/returns/sales_returns_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();
    sl<SessionController>().restore(
      const SessionScope(
        tenantId: 'test-tenant',
        companyId: 'test-company',
        userId: 'test-user',
        roles: {
          'sales.read',
          'sales.modify',
          'sales.create',
          'sales.approve',
          'pricing.read',
        },
        permissions: {
          'sales.read',
          'sales.modify',
          'sales.create',
          'sales.approve',
          'pricing.read',
        },
        authenticated: true,
      ),
    );
  });

  tearDownAll(() async {
    await sl.reset();
  });

  testWidgets('builds every integrated screen inside AppShell', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    await tester.pumpWidget(const SalesApp(initialThemeMode: ThemeMode.light));
    await tester.pump(const Duration(milliseconds: 1000));

    final router = GoRouter.of(tester.element(find.byType(AppShell)));
    const screens = <String, Type>{
      '/reports': ReportsScreen,
      '/customers': CustomersScreen,
      '/products': ProductCatalogScreen,
      '/pricing-simulator': PricingSimulatorScreen,
      '/quotations': QuotationsScreen,
      '/orders': SalesOrdersScreen,
      '/deliveries/new': DeliveryRecordingScreen,
      '/invoices': InvoicingScreen,
      '/payments': PaymentsScreen,
      '/returns': SalesReturnsScreen,
    };

    for (final entry in screens.entries) {
      router.go(entry.key);
      await tester.pump(const Duration(milliseconds: 1000));
      expect(find.byType(AppShell), findsOneWidget, reason: entry.key);
      expect(find.byType(entry.value), findsOneWidget, reason: entry.key);
      expect(tester.takeException(), isNull, reason: entry.key);
    }

    await tester.pump(const Duration(seconds: 2));
    await tester.binding.setSurfaceSize(null);
  });
}
