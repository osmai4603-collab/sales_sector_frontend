import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';
import 'package:sales_sector_frontend/core/widgets/sales_action_button.dart';
import 'package:sales_sector_frontend/ui/screens/returns/return_lifecycle_stepper.dart';
import 'package:sales_sector_frontend/ui/screens/returns/sales_returns_screen.dart';

void main() {
  testWidgets('shows all lifecycle stages with text and iconography', (
    tester,
  ) async {
    await tester.pumpWidget(_ReturnsTestApp());

    for (final stage in ['Requested', 'Approved', 'Inspected', 'Completed']) {
      expect(find.text(stage), findsWidgets);
    }
    expect(find.byIcon(Icons.assignment_outlined), findsOneWidget);
    expect(find.byIcon(Icons.verified_outlined), findsOneWidget);
    expect(find.byIcon(Icons.fact_check_outlined), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsWidgets);
  });

  testWidgets('completed return shows automatically generated credit note', (
    tester,
  ) async {
    await tester.pumpWidget(_ReturnsTestApp());

    expect(find.text('Credit note automatically generated'), findsOneWidget);
    expect(find.textContaining('CN-2026-00042'), findsWidgets);
  });

  testWidgets('RejectReturn is disabled with the GAP-008 permission conflict', (
    tester,
  ) async {
    await tester.pumpWidget(_ReturnsTestApp());

    final reject = find.byKey(const ValueKey('returns-reject'));
    expect(tester.widget<SalesActionButton>(reject).onPressed, isNull);
    expect(find.textContaining('GAP-008'), findsWidgets);
    expect(find.textContaining('sales.approve'), findsOneWidget);
    expect(find.textContaining('sales.modify'), findsOneWidget);
  });

  testWidgets('credit note link navigates to invoices', (tester) async {
    final app = _ReturnsTestApp();
    await tester.pumpWidget(app);

    final link = find.byKey(const ValueKey('returns-invoices-link'));
    await tester.ensureVisible(link);
    await tester.tap(link);
    await tester.pumpAndSettle();

    expect(find.text('Invoices route'), findsOneWidget);
  });

  testWidgets('credit note is not shown before completion', (tester) async {
    await tester.pumpWidget(
      _ReturnsTestApp(
        returnRecord: const SalesReturnRecord(
          returnNumber: 'RET-TEST-1',
          customerName: 'Test customer',
          invoiceNumber: 'INV-TEST-1',
          reason: 'Inspection pending',
          requestedDate: '2026-12-11',
          stage: SalesReturnStage.inspected,
        ),
      ),
    );

    expect(find.text('Inspected'), findsWidgets);
    expect(find.text('Credit note automatically generated'), findsNothing);
  });
}

class _ReturnsTestApp extends StatefulWidget {
  const _ReturnsTestApp({this.returnRecord});

  final SalesReturnRecord? returnRecord;

  @override
  State<_ReturnsTestApp> createState() => _ReturnsTestAppState();
}

class _ReturnsTestAppState extends State<_ReturnsTestApp> {
  late final _router = GoRouter(
    initialLocation: '/returns',
    routes: [
      GoRoute(
        path: '/returns',
        builder: (context, state) => Scaffold(
          body: SalesReturnsScreen(returnRecord: widget.returnRecord),
        ),
      ),
      GoRoute(
        path: '/invoices',
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('Invoices route'))),
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    locale: const Locale('en'),
    theme: const SalesCoreTheme().light,
    routerConfig: _router,
  );
}
