import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';
import 'package:sales_sector_frontend/ui/screens/deliveries/delivery_recording_screen.dart';

void main() {
  late GoRouter router;

  Widget buildApp({String location = '/deliveries/new'}) {
    router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: '/deliveries/new',
          builder: (context, state) => Scaffold(
            body: DeliveryRecordingScreen(
              initialOrderId: state.uri.queryParameters['order_id'],
            ),
          ),
        ),
        GoRoute(
          path: '/orders',
          builder: (context, state) => const Scaffold(
            body: Center(child: Text('Reached orders')),
          ),
        ),
        GoRoute(
          path: '/invoices',
          builder: (context, state) => const Scaffold(
            body: Center(child: Text('Reached invoices')),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    return MaterialApp.router(
      locale: const Locale('en'),
      theme: const SalesCoreTheme().light,
      routerConfig: router,
    );
  }

  testWidgets('prefills the order ID from the route query parameter', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(location: '/deliveries/new?order_id=route-order-9'),
    );

    final orderIdField = tester.widget<TextField>(
      find.byKey(const ValueKey('delivery-order-id')),
    );
    expect(orderIdField.controller!.text, 'route-order-9');
    expect(find.text('SO-2026-00181'), findsOneWidget);
  });

  testWidgets('validates remaining quantity and confirms immutable recording', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());

    final firstLineField = find.byKey(
      const ValueKey('delivery-qty-SKU-1042'),
    );
    await tester.ensureVisible(firstLineField);
    await tester.enterText(firstLineField, '5');
    await tester.pump();

    expect(find.text('Maximum 4'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(
        find.byKey(const ValueKey('delivery-submit')),
      ).onPressed,
      isNull,
    );

    await tester.enterText(firstLineField, '4');
    await tester.pump();
    expect(
      tester.widget<FilledButton>(
        find.byKey(const ValueKey('delivery-submit')),
      ).onPressed,
      isNotNull,
    );

    final submit = find.byKey(const ValueKey('delivery-submit'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'This delivery will be recorded permanently and cannot be changed or undone. Continue?',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Record delivery permanently'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Delivery DEL-2026-00095 was recorded locally for this preview only.',
      ),
      findsOneWidget,
    );
    expect(find.text('10'), findsWidgets);
    expect(
      tester.widget<FilledButton>(
        find.byKey(const ValueKey('delivery-submit')),
      ).onPressed,
      isNull,
    );
  });

  testWidgets('navigates to orders and invoices through GoRouter', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());

    final ordersLink = find.byKey(const ValueKey('orders-navigation'));
    await tester.ensureVisible(ordersLink);
    await tester.tap(ordersLink);
    await tester.pumpAndSettle();
    expect(find.text('Reached orders'), findsOneWidget);

    router.go('/deliveries/new');
    await tester.pumpAndSettle();
    final invoicesLink = find.byKey(const ValueKey('invoices-navigation'));
    await tester.ensureVisible(invoicesLink);
    await tester.tap(invoicesLink);
    await tester.pumpAndSettle();
    expect(find.text('Reached invoices'), findsOneWidget);
  });
}
