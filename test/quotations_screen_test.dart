import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';
import 'package:sales_sector_frontend/ui/screens/quotations/quotations_screen.dart';
import 'package:sales_sector_frontend/ui/widgets/dirty_form_guard.dart';

void main() {
  testWidgets('shows quotation states and GAP-014 limitations', (tester) async {
    await tester.pumpWidget(_QuotationsTestApp());
    await tester.pumpAndSettle();

    expect(find.text('Draft'), findsWidgets);
    expect(find.text('Confirmed'), findsWidgets);
    expect(find.text('Expired'), findsWidgets);
    expect(find.text('GAP-014'), findsOneWidget);
    expect(find.text('Send'), findsOneWidget);
    expect(find.text('Convert to order'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Expired'));
    await tester.pumpAndSettle();
    expect(find.text('409 ErrQuotationExpired'), findsOneWidget);
  });

  testWidgets('validates Gregorian dates and guards customer navigation', (
    tester,
  ) async {
    await tester.pumpWidget(_QuotationsTestApp());
    await tester.pumpAndSettle();

    final issueDateField = find.byKey(const ValueKey('quotation-draft-issue'));
    await tester.ensureVisible(issueDateField);
    await tester.enterText(issueDateField, '2026-02-31');
    await tester.pump();

    final saveDraft = find.byKey(const ValueKey('quotation-save-draft'));
    await tester.ensureVisible(saveDraft);
    await tester.tap(saveDraft);
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a valid Gregorian date in YYYY-MM-DD format.'),
      findsOneWidget,
    );

    final customersLink = find.byKey(
      const ValueKey('quotations-customers-link'),
    );
    await tester.ensureVisible(customersLink);
    await tester.tap(customersLink);
    await tester.pumpAndSettle();
    expect(find.text('Unsaved changes'), findsOneWidget);
    await tester.tap(find.text('Stay'));
    await tester.pumpAndSettle();
    expect(find.text('Quotations'), findsOneWidget);
  });
}

class _QuotationsTestApp extends StatefulWidget {
  @override
  State<_QuotationsTestApp> createState() => _QuotationsTestAppState();
}

class _QuotationsTestAppState extends State<_QuotationsTestApp> {
  final _guard = DirtyFormGuard();
  late final _router = GoRouter(
    initialLocation: '/quotations',
    routes: [
      GoRoute(
        path: '/quotations',
        onExit: (context, state) => _guard.confirmExit(context),
        builder: (context, state) => Scaffold(
          body: QuotationsScreen(dirtyFormGuard: _guard),
        ),
      ),
      GoRoute(
        path: '/customers',
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('Customers route'))),
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    _guard.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    locale: const Locale('en'),
    supportedLocales: const [Locale('en'), Locale('ar')],
    theme: const SalesCoreTheme().light,
    routerConfig: _router,
  );
}
