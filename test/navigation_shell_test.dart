import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_sector_frontend/app/sales_app.dart';
import 'package:sales_sector_frontend/core/di/injection.dart';
import 'package:sales_sector_frontend/core/network/session_controller.dart';
import 'package:sales_sector_frontend/ui/layouts/app_shell.dart';
import 'package:sales_sector_frontend/ui/layouts/app_sidebar.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();
  });

  tearDownAll(() async {
    await sl.reset();
  });

  testWidgets('opens every navigation destination and deep link', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    await tester.pumpWidget(const SalesApp(initialThemeMode: ThemeMode.light));
    await tester.pumpAndSettle();

    expect(_currentPath(tester), '/reports');

    const destinations = [
      ('لوحة العمليات والتقارير', '/reports'),
      ('العملاء', '/customers'),
      ('كتالوج المنتجات', '/products'),
      ('حاسبة التسعير', '/pricing-simulator'),
      ('عروض الأسعار', '/quotations'),
      ('أوامر البيع والاعتمادات', '/orders'),
      ('تسجيل التسليم', '/deliveries/new'),
      ('الفواتير وإشعارات التسوية', '/invoices'),
      ('المدفوعات والاسترداد', '/payments'),
      ('مرتجعات المبيعات', '/returns'),
    ];

    for (final (label, route) in destinations) {
      final navigationItem = find.text(label).first;
      await tester.ensureVisible(navigationItem);
      await tester.tap(navigationItem);
      await tester.pumpAndSettle();
      expect(_currentPath(tester), route);
      expect(tester.takeException(), isNull);
    }

    final router = GoRouter.of(tester.element(find.byType(AppShell)));
    final uiState = tester.widget<AppShell>(find.byType(AppShell)).uiState;
    for (final locale in [const Locale('ar'), const Locale('en')]) {
      uiState.setLocale(locale);
      for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
        uiState.setThemeMode(themeMode);
        await tester.pumpAndSettle();
        for (final (_, route) in destinations) {
          router.go(route);
          await tester.pumpAndSettle();
          expect(_currentPath(tester), route);
          expect(tester.takeException(), isNull);
        }
      }
    }

    for (final (_, route) in destinations) {
      router.go(route);
      await tester.pumpAndSettle();
      expect(_currentPath(tester), route);
      expect(tester.takeException(), isNull);
    }

    router.go('/customers/00000000-0000-4000-8000-000000000001');
    await tester.pumpAndSettle();
    expect(
      _currentPath(tester),
      '/customers/00000000-0000-4000-8000-000000000001',
    );

    router.go('/products/sku-001');
    await tester.pumpAndSettle();
    expect(_currentPath(tester), '/products/sku-001');

    uiState.setLocale(const Locale('ar'));
    await tester.pumpAndSettle();
    router.go('/reports?tab=aging&page=2&page_size=100');
    await tester.pumpAndSettle();
    expect(_currentPath(tester), '/reports');
    expect(find.text('أعمار الديون'), findsOneWidget);
    expect(find.text('2'), findsWidgets);

    router.go('/deliveries/new?order_id=order-00184');
    await tester.pumpAndSettle();
    expect(_currentPath(tester), '/deliveries/new');
    final orderIdField = tester.widget<TextField>(
      find.byKey(const ValueKey('delivery-order-id')),
    );
    expect(orderIdField.controller!.text, 'order-00184');

    router.go('/');
    await tester.pumpAndSettle();
    expect(_currentPath(tester), '/reports');
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('selects expanded, rail and drawer layouts at target widths', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    await tester.pumpWidget(const SalesApp(initialThemeMode: ThemeMode.light));
    await tester.pumpAndSettle();
    expect(tester.widget<AppSidebar>(find.byType(AppSidebar)).isRail, isFalse);
    expect(tester.takeException(), isNull);

    await tester.binding.setSurfaceSize(const Size(1100, 800));
    await tester.pumpAndSettle();
    expect(tester.widget<AppSidebar>(find.byType(AppSidebar)).isRail, isTrue);
    expect(find.byTooltip('لوحة العمليات والتقارير'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpAndSettle();
    expect(find.byTooltip('القائمة'), findsOneWidget);
    await tester.tap(find.byTooltip('القائمة'));
    await tester.pumpAndSettle();
    expect(find.text('العملاء'), findsOneWidget);
    await tester.tap(find.text('العملاء'));
    await tester.pumpAndSettle();
    expect(_currentPath(tester), '/customers');
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('toggles locale and light/dark theme', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    await tester.pumpWidget(const SalesApp(initialThemeMode: ThemeMode.light));
    await tester.pumpAndSettle();

    expect(
      Directionality.of(tester.element(find.byType(AppShell))),
      TextDirection.rtl,
    );
    expect(
      Theme.of(tester.element(find.byType(AppShell))).brightness,
      Brightness.light,
    );

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Sales Operations & Aging Reports'), findsWidgets);
    expect(
      Directionality.of(tester.element(find.byType(AppShell))),
      TextDirection.ltr,
    );

    await tester.tap(find.byTooltip('Toggle theme'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(AppShell))).brightness,
      Brightness.dark,
    );

    await tester.tap(find.byTooltip('Toggle theme'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(AppShell))).brightness,
      Brightness.light,
    );

    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(
      Directionality.of(tester.element(find.byType(AppShell))),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('session expiry overlay preserves the current form state', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    await tester.pumpWidget(const SalesApp(initialThemeMode: ThemeMode.light));
    await tester.pumpAndSettle();

    GoRouter.of(tester.element(find.byType(AppShell))).go('/payments');
    await tester.pumpAndSettle();
    final amountField = find.descendant(
      of: find.byKey(const ValueKey('payment-amount')),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(amountField, '42');

    sl<SessionController>().emit(SessionEvent.expired);
    await tester.pumpAndSettle();
    expect(find.text('انتهت الجلسة'), findsOneWidget);
    expect(tester.widget<TextFormField>(amountField).controller!.text, '42');

    await tester.tap(find.text('إعادة المصادقة'));
    await tester.pumpAndSettle();
    expect(find.text('انتهت الجلسة'), findsNothing);
    expect(_currentPath(tester), '/payments');
    expect(tester.widget<TextFormField>(amountField).controller!.text, '42');
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });
}

String _currentPath(WidgetTester tester) =>
    GoRouterState.of(tester.element(find.byType(AppShell))).uri.path;
