import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';
import 'package:sales_sector_frontend/ui/screens/customers/customers_screen.dart';

void main() {
  setUp(() async {
    await TestWidgetsFlutterBinding.ensureInitialized();
  });

  testWidgets('limits customer search to UUID and opens UUID detail route', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    final router = _router();
    await tester.pumpWidget(_app(router));
    await tester.pumpAndSettle();

    expect(find.text('GAP-001'), findsOneWidget);
    expect(
      find.text(
        'مؤهل للفوترة: يوجد عنوان افتراضي للفوترة (IsBillingDefault) ضمن Addresses[].',
      ),
      findsNothing,
    );
    expect(find.text('Billing eligibility'), findsOneWidget);
    expect(
      find.text(
        'Eligible for billing: an address in Addresses[] is marked IsBillingDefault.',
      ),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'CUST-1042');
    await tester.pumpAndSettle();
    expect(find.text('No matching customers'), findsOneWidget);

    const uuid = 'b4d891c3-7a02-4be6-9201-000000001041';
    await tester.enterText(find.byType(TextField), uuid);
    await tester.pumpAndSettle();
    expect(find.text('Al-Ufuq Industrial Supplies Est.'), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/customers');

    await tester.tap(find.text('Al-Ufuq Industrial Supplies Est.'));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/customers/$uuid');
    expect(find.text('Aden — Free Zone, Block 4'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('confirms changes to suspended status', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    await tester.pumpWidget(_app(_router()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Change status'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Suspended').last);
    await tester.pumpAndSettle();

    expect(find.text('Confirm customer status'), findsOneWidget);
    expect(
      find.text(
        'Changing the status to Suspended will prevent creating new quotations or sales orders for this customer.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Change status').last);
    await tester.pumpAndSettle();
    expect(find.text('Suspended'), findsWidgets);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('guards closing a dirty create-customer drawer', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    await tester.pumpWidget(_app(_router()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create customer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(1), 'New customer');
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    expect(find.text('Discard customer draft?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('Create customer'), findsWidgets);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard draft'));
    await tester.pumpAndSettle();
    expect(find.text('Discard customer draft?'), findsNothing);
    expect(find.text('GAP-001'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });
}

GoRouter _router() => GoRouter(
  initialLocation: '/customers',
  routes: [
    GoRoute(
      path: '/customers',
      builder: (context, state) => const Scaffold(body: CustomersScreen()),
    ),
    GoRoute(
      path: '/customers/:id',
      builder: (context, state) => Scaffold(
        body: CustomersScreen(initialCustomerId: state.pathParameters['id']),
      ),
    ),
    GoRoute(
      path: '/quotations',
      builder: (context, state) => const Text('Quotation destination'),
    ),
    GoRoute(
      path: '/orders',
      builder: (context, state) => const Text('Order destination'),
    ),
  ],
);

Widget _app(GoRouter router) => MaterialApp.router(
  theme: const SalesCoreTheme().light,
  routerConfig: router,
);
