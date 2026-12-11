import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sales_sector_frontend/app/sales_app.dart';
import 'package:sales_sector_frontend/core/di/injection.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();
  });

  tearDownAll(() async {
    await sl.reset();
  });

  testWidgets('reports opens all tabs and aging pagination', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    await tester.pumpWidget(const SalesApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('أعمار الديون'));
    await tester.pumpAndSettle();
    expect(find.text('لكل صفحة'), findsOneWidget);

    await tester.tap(find.text('ملخص المبيعات'));
    await tester.pumpAndSettle();
    expect(find.text('الأوامر المؤكدة'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('catalog renders search, filter and create drawer', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    await tester.pumpWidget(const SalesApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('كتالوج المنتجات'));
    await tester.pumpAndSettle();
    expect(find.text('إنشاء منتج'), findsWidgets);

    await tester.tap(find.text('إنشاء منتج').last);
    await tester.pumpAndSettle();
    expect(find.text('GAP-002'), findsOneWidget);
    expect(find.text('TaxCode'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close).last);
    await tester.pumpAndSettle();
    expect(find.text('GAP-002'), findsNothing);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('pricing renders inside the AppShell', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    await tester.pumpWidget(const SalesApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('حاسبة التسعير'));
    await tester.pumpAndSettle();
    expect(find.text('سطور التسعير'), findsOneWidget);
    expect(find.text('ملخص التسعير'), findsOneWidget);

    await tester.tap(find.text('إضافة سطر'));
    await tester.pumpAndSettle();
    expect(find.text('SKU-NEW-2'), findsOneWidget);

    await tester.tap(find.byTooltip('حذف').last);
    await tester.pumpAndSettle();
    expect(find.text('SKU-NEW-2'), findsNothing);
    await tester.binding.setSurfaceSize(null);
  });
}
