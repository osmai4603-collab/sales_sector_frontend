import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_sector_frontend/app/sales_app.dart';
import 'package:sales_sector_frontend/core/di/injection.dart';
import 'package:sales_sector_frontend/core/network/session_controller.dart';
import 'package:sales_sector_frontend/ui/layouts/app_shell.dart';
import 'package:sales_sector_frontend/ui/layouts/app_sidebar.dart';
import 'package:sales_sector_frontend/ui/layouts/navigation_items.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('sidebar shows destinations for backend role names', () {
    expect(
      NavigationItems.isVisible(
        const ['sales.read'],
        const {'Sales Accountant'},
      ),
      isTrue,
    );
    expect(
      NavigationItems.isVisible(
        const ['sales.modify'],
        const {'System Administrator'},
      ),
      isTrue,
    );
    expect(
      NavigationItems.isVisible(
        const ['sales.modify'],
        const {'Sales Auditor'},
      ),
      isFalse,
    );
    expect(
      NavigationItems.isVisible(
        const ['sales.read'],
        const {'Sales Accountant'},
      ),
      isTrue,
    );
    expect(
      NavigationItems.isVisible(
        const ['sales.payment.record'],
        const {'Cashier'},
      ),
      isTrue,
    );
  });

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
          'sales.payment.record',
          'sales.modify',
          'sales.create',
          'sales.approve',
          'pricing.read',
        },
        permissions: {
          'sales.read',
          'sales.payment.record',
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

  testWidgets('opens every navigation destination and deep link', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    await tester.pumpWidget(const SalesApp(initialThemeMode: ThemeMode.light));
    await tester.pump(const Duration(milliseconds: 1000));

    expect(_currentPath(tester), '/reports');

    const destinations = [
      ('لوحة العمليات والتقارير', '/reports'),
      ('العملاء', '/customers'),
      ('كتالوج المنتجات', '/products'),
      ('حاسبة التسعير', '/pricing-simulator'),
      ('عروض الأسعار', '/quotations'),
      ('أوامر البيع والاعتمادات', '/orders'),
      ('سجل التسليمات', '/deliveries'),
      ('تسجيل التسليم', '/deliveries/new'),
      ('الفواتير وإشعارات التسوية', '/invoices'),
      ('المدفوعات والاسترداد', '/payments'),
      ('مرتجعات المبيعات', '/returns'),
    ];

    for (final (label, route) in destinations) {
      final navigationItem = find.text(label).first;
      await tester.ensureVisible(navigationItem);
      await tester.tap(navigationItem);
      await tester.pump(const Duration(milliseconds: 1000));
      expect(_currentPath(tester), route);
      expect(tester.takeException(), isNull);
    }

    final router = GoRouter.of(tester.element(find.byType(AppShell)));
    final uiState = tester.widget<AppShell>(find.byType(AppShell)).uiState;
    for (final locale in [const Locale('ar'), const Locale('en')]) {
      uiState.setLocale(locale);
      for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
        uiState.setThemeMode(themeMode);
        await tester.pump(const Duration(milliseconds: 1000));
        for (final (_, route) in destinations) {
          router.go(route);
          await tester.pump(const Duration(milliseconds: 1000));
          expect(_currentPath(tester), route);
          expect(tester.takeException(), isNull);
        }
      }
    }

    for (final (_, route) in destinations) {
      router.go(route);
      await tester.pump(const Duration(milliseconds: 1000));
      expect(_currentPath(tester), route);
      expect(tester.takeException(), isNull);
    }

    router.go('/customers/00000000-0000-4000-8000-000000000001');
    await tester.pump(const Duration(milliseconds: 1000));
    expect(
      _currentPath(tester),
      '/customers/00000000-0000-4000-8000-000000000001',
    );

    router.go('/products/sku-001');
    await tester.pump(const Duration(milliseconds: 1000));
    expect(_currentPath(tester), '/products/sku-001');

    uiState.setLocale(const Locale('ar'));
    await tester.pump(const Duration(milliseconds: 1000));
    router.go('/reports?tab=aging&page=2&page_size=100');
    await tester.pump(const Duration(milliseconds: 1000));
    expect(_currentPath(tester), '/reports');
    expect(find.text('أعمار الديون'), findsOneWidget);
    expect(find.text('2'), findsWidgets);

    router.go('/deliveries/new?order_id=order-00184');
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump(const Duration(milliseconds: 1000));
    expect(_currentPath(tester), '/deliveries/new');

    router.go('/');
    await tester.pump(const Duration(milliseconds: 1000));
    expect(_currentPath(tester), '/reports');
    await tester.pump(const Duration(seconds: 2));
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('selects expanded, rail and drawer layouts at target widths', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    await tester.pumpWidget(const SalesApp(initialThemeMode: ThemeMode.light));
    await tester.pump(const Duration(milliseconds: 1000));
    expect(tester.widget<AppSidebar>(find.byType(AppSidebar)).isRail, isFalse);
    expect(tester.takeException(), isNull);

    await tester.binding.setSurfaceSize(const Size(1100, 800));
    await tester.pump(const Duration(milliseconds: 1000));
    expect(tester.widget<AppSidebar>(find.byType(AppSidebar)).isRail, isTrue);
    expect(find.byTooltip('لوحة العمليات والتقارير'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.byTooltip('القائمة'), findsOneWidget);
    await tester.tap(find.byTooltip('القائمة'));
    await tester.pump(const Duration(milliseconds: 2000));
    final customers = find.text('العملاء');
    await tester.ensureVisible(customers);
    expect(customers, findsOneWidget);
    expect(find.byType(AppShell), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('toggles locale and light/dark theme', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    await tester.pumpWidget(const SalesApp(initialThemeMode: ThemeMode.light));
    await tester.pump(const Duration(milliseconds: 1000));

    expect(
      Directionality.of(tester.element(find.byType(AppShell))),
      TextDirection.rtl,
    );
    expect(
      Theme.of(tester.element(find.byType(AppShell))).brightness,
      Brightness.light,
    );

    await tester.tap(find.text('English'));
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('Sales Operations & Aging Reports'), findsWidgets);
    expect(
      Directionality.of(tester.element(find.byType(AppShell))),
      TextDirection.ltr,
    );

    final appShell = tester.widget<AppShell>(find.byType(AppShell));
    appShell.uiState.setThemeMode(ThemeMode.dark);
    await tester.pump(const Duration(milliseconds: 2000));
    expect(appShell.uiState.themeMode, ThemeMode.dark);

    appShell.uiState.setThemeMode(ThemeMode.light);
    await tester.pump(const Duration(milliseconds: 2000));
    expect(appShell.uiState.themeMode, ThemeMode.light);

    await tester.tap(find.text('العربية'));
    await tester.pump(const Duration(milliseconds: 1000));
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
    await tester.pump(const Duration(milliseconds: 1000));

    GoRouter.of(tester.element(find.byType(AppShell))).go('/payments');
    await tester.pump(const Duration(milliseconds: 1000));
    final amountField = find.descendant(
      of: find.byKey(const ValueKey('payment-amount')),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(amountField, '42');

    sl<SessionController>().emit(SessionEvent.expired);
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('انتهت الجلسة'), findsOneWidget);
    expect(tester.widget<TextFormField>(amountField).controller!.text, '42');

    await tester.tap(find.text('إعادة المصادقة'));
    sl<SessionController>().restore(
      const SessionScope(
        tenantId: 'test-tenant',
        companyId: 'test-company',
        userId: 'test-user',
        roles: {
          'sales.read',
          'sales.payment.record',
          'sales.modify',
          'sales.create',
          'sales.approve',
          'pricing.read',
        },
        permissions: {
          'sales.read',
          'sales.payment.record',
          'sales.modify',
          'sales.create',
          'sales.approve',
          'pricing.read',
        },
        authenticated: true,
      ),
    );
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('انتهت الجلسة'), findsNothing);
    expect(_currentPath(tester), '/payments');
    expect(tester.widget<TextFormField>(amountField).controller!.text, '42');
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });
}

String _currentPath(WidgetTester tester) =>
    GoRouterState.of(tester.element(find.byType(AppShell))).uri.path;
