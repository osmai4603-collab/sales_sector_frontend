import 'dart:ui';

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

  testWidgets('renders the sales workspace and switches language', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    await tester.pumpWidget(const SalesApp());
    await tester.pumpAndSettle();

    expect(find.text('لوحة العمليات والتقارير'), findsOneWidget);
    expect(find.text('العملاء'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Sales Operations & Aging Reports'), findsWidgets);
    expect(find.text('Customers'), findsOneWidget);

    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();

    expect(find.text('لوحة العمليات والتقارير'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });
}
