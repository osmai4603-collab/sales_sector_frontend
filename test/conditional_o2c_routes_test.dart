import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_sector_frontend/app/sales_app.dart';
import 'package:sales_sector_frontend/core/di/injection.dart';
import 'package:sales_sector_frontend/core/network/session_controller.dart';
import 'package:sales_sector_frontend/ui/layouts/app_shell.dart';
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

  testWidgets('O2C screens use AppShell routes and link to invoices', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 1000));
    await tester.pumpWidget(const SalesApp());
    await tester.pump(const Duration(milliseconds: 3000));

    final router = GoRouter.of(tester.element(find.byType(AppShell)));
    router.go('/orders');
    await tester.pump(const Duration(milliseconds: 2000));

    router.go('/invoices');
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('الفواتير وإشعارات التسوية'), findsWidgets);

    router.go('/payments');
    await tester.pump(const Duration(milliseconds: 2000));
    router.go('/invoices');
    await tester.pump(const Duration(milliseconds: 1000));

    router.go('/returns');
    await tester.pump(const Duration(milliseconds: 2000));
    router.go('/invoices');
    await tester.pump(const Duration(milliseconds: 1000));

    await tester.pump(const Duration(seconds: 5));
    await tester.binding.setSurfaceSize(null);
  });
}
