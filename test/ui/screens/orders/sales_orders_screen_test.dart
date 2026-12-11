import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';
import 'package:sales_sector_frontend/ui/screens/orders/sales_orders_screen.dart';

void main() {
  Widget buildScreen({String currentUserId = 'user-01'}) {
    return MaterialApp(
      locale: const Locale('en'),
      theme: const SalesCoreTheme().light,
      home: Scaffold(body: SalesOrdersScreen(currentUserId: currentUserId)),
    );
  }

  testWidgets('shows independent order status dimensions and credit conflict', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 1200));
    await tester.pumpWidget(buildScreen());

    expect(find.text('Order status'), findsOneWidget);
    expect(find.text('Fulfillment status'), findsOneWidget);
    expect(find.text('Invoicing status'), findsOneWidget);
    expect(find.text('Payment status'), findsOneWidget);
    expect(find.text('DELIVERED'), findsOneWidget);
    expect(find.text('v3'), findsOneWidget);
    expect(find.text('409 credit_blocked'), findsOneWidget);

    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('blocks approval when current user requested it', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 1200));
    await tester.pumpWidget(buildScreen());

    final approveCredit = tester.widget<OutlinedButton>(
      find.byKey(const ValueKey('approve-APR-002')),
    );
    expect(approveCredit.onPressed, isNull);
    expect(
      find.byKey(const ValueKey('sod-explanation-APR-002')),
      findsOneWidget,
    );
    expect(
      find.text(
        'You cannot approve a request you submitted (segregation of duties).',
      ),
      findsOneWidget,
    );

    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('requires irreversible confirmation before cancelling', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 1200));
    await tester.pumpWidget(buildScreen());

    final cancelButton = find.widgetWithText(OutlinedButton, 'Cancel order');
    await tester.ensureVisible(cancelButton);
    await tester.tap(cancelButton);
    await tester.pumpAndSettle();

    expect(
      find.text('Cancelling this order is irreversible and cannot be undone. Continue?'),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel order permanently'));
    await tester.pumpAndSettle();
    expect(find.text('Cancelled'), findsOneWidget);

    await tester.binding.setSurfaceSize(null);
  });
}
