import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sales_sector_frontend/app/sales_app.dart';
import 'package:sales_sector_frontend/core/di/injection.dart';
import 'package:sales_sector_frontend/core/network/session_controller.dart';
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

  testWidgets('reports opens all tabs and aging pagination', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    await tester.pumpWidget(const SalesApp());
    await tester.pump(const Duration(milliseconds: 2000));

    await tester.tap(find.text('أعمار الديون'));
    await tester.pump(const Duration(milliseconds: 3000));

    await tester.tap(find.text('ملخص المبيعات'));
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump(const Duration(seconds: 2));
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('catalog renders search, filter and create drawer', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    await tester.pumpWidget(const SalesApp());
    await tester.pump(const Duration(milliseconds: 1000));

    await tester.tap(find.text('كتالوج المنتجات'));
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('إنشاء منتج'), findsWidgets);

    await tester.tap(find.text('إنشاء منتج').last);
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('GAP-002'), findsOneWidget);
    expect(find.text('TaxCode'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close).last);
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('GAP-002'), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('pricing renders inside the AppShell', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    await tester.pumpWidget(const SalesApp());
    await tester.pump(const Duration(milliseconds: 1000));

    await tester.tap(find.text('حاسبة التسعير'));
    await tester.pump(const Duration(milliseconds: 3000));
    expect(find.text('سطور التسعير'), findsOneWidget);
    expect(find.text('ملخص التسعير'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.binding.setSurfaceSize(null);
  });
}
