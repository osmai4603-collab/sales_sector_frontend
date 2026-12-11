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

  testWidgets('O2C screens use AppShell routes and link to invoices', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 1000));
    await tester.pumpWidget(const SalesApp());
    await tester.pumpAndSettle();

    final ordersNavigation = find.text('أوامر البيع والاعتمادات').first;
    await tester.ensureVisible(ordersNavigation);
    await tester.tap(ordersNavigation);
    await tester.pumpAndSettle();
    expect(find.text('حالة الأمر'), findsOneWidget);
    expect(find.text('حالة التنفيذ'), findsOneWidget);
    expect(find.text('حالة الفوترة'), findsOneWidget);
    expect(find.text('حالة الدفع'), findsOneWidget);

    final deliveryButton = find.widgetWithText(OutlinedButton, 'تسجيل التسليم');
    await tester.ensureVisible(deliveryButton);
    await tester.tap(deliveryButton);
    await tester.pumpAndSettle();
    expect(find.text('تسجيل التسليم'), findsWidgets);
    final orderIdField = tester.widget<TextField>(
      find.byKey(const ValueKey('delivery-order-id')),
    );
    expect(orderIdField.controller!.text, 'order-00184');

    final invoicingNavigation = find.text('الفواتير وإشعارات التسوية').first;
    await tester.ensureVisible(invoicingNavigation);
    await tester.tap(invoicingNavigation);
    await tester.pumpAndSettle();
    expect(find.text('الفواتير وإشعارات التسوية'), findsWidgets);
    expect(find.text('INV-2026-00312'), findsWidgets);

    final paymentsNavigation = find.text('المدفوعات والاسترداد').first;
    await tester.ensureVisible(paymentsNavigation);
    await tester.tap(paymentsNavigation);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('payments-back-to-invoices')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('payments-back-to-invoices')));
    await tester.pumpAndSettle();
    expect(find.text('INV-2026-00312'), findsWidgets);

    final returnsNavigation = find.text('مرتجعات المبيعات').first;
    await tester.ensureVisible(returnsNavigation);
    await tester.tap(returnsNavigation);
    await tester.pumpAndSettle();
    expect(find.text('مرتجعات المبيعات'), findsWidgets);
    final creditNoteLink = find.byKey(const ValueKey('returns-invoices-link'));
    await tester.ensureVisible(creditNoteLink);
    await tester.tap(creditNoteLink);
    await tester.pumpAndSettle();
    expect(find.text('INV-2026-00312'), findsWidgets);

    await tester.binding.setSurfaceSize(null);
  });
}
