import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';
import 'package:sales_sector_frontend/ui/screens/invoicing/invoicing_screen.dart';
import 'package:sales_sector_frontend/ui/screens/payments/payments_screen.dart';
import 'package:sales_sector_frontend/ui/screens/returns/sales_returns_screen.dart';
import 'package:sales_sector_frontend/core/widgets/sales_action_button.dart';

void main() {
  testWidgets(
    'renders draft, invoice, and separate commercial/accounting statuses',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 1100));
      await tester.pumpWidget(_InvoicingTestApp());
      await tester.pumpAndSettle();

      expect(find.text('COMMERCIAL_POSTED'), findsWidgets);
      expect(find.text('PENDING'), findsWidgets);
      expect(find.text('RECONCILIATION_REQUIRED'), findsWidgets);
      expect(find.text('Draft'), findsNothing);
      expect(find.text('INV-2026-00315'), findsOneWidget);
      expect(find.text('Credit Note · CN-2026-00041'), findsOneWidget);

      await tester.binding.setSurfaceSize(null);
    },
  );

  testWidgets('enforces creator SoD', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 1100));
    final sodDraft = _invoice(createdBy: 'user-01');
    await tester.pumpWidget(_InvoicingTestApp(invoices: [sodDraft]));
    await tester.pumpAndSettle();

    final approveButton = find.byKey(const ValueKey('invoicing-approve-post'));
    expect(find.textContaining('you created'), findsOneWidget);
    expect(tester.widget<SalesActionButton>(approveButton).onPressed, isNull);

    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('commercially posts another creator draft', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 1100));
    final approvableDraft = _invoice(createdBy: 'user-02');
    await tester.pumpWidget(_InvoicingTestApp(invoices: [approvableDraft]));
    await tester.pumpAndSettle();

    final approveButton = find.byKey(const ValueKey('invoicing-approve-post'));
    await tester.ensureVisible(approveButton);
    await tester.tap(approveButton);
    await tester.pumpAndSettle();

    expect(find.text('COMMERCIAL_POSTED'), findsWidgets);
    expect(find.text('PENDING'), findsWidgets);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('rejects a credit note above the remaining invoice total', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(900, 1100));
    final invoice = _invoice(
      total: 100,
      notes: const [
        AdjustmentNote(
          noteNumber: 'CN-001',
          type: AdjustmentNoteType.creditNote,
          amount: 25,
          currency: 'YER',
          reasonEn: 'Existing adjustment',
          reasonAr: 'تسوية سابقة',
        ),
      ],
    );
    await tester.pumpWidget(_InvoicingTestApp(invoices: [invoice]));
    await tester.pumpAndSettle();

    final creditButton = find.byKey(
      const ValueKey('invoicing-issue-credit-note'),
    );
    await tester.ensureVisible(creditButton);
    await tester.tap(creditButton);
    await tester.pumpAndSettle();

    final amountField = find.byKey(const ValueKey('credit-note-amount'));
    await tester.enterText(amountField, '75.01');
    await tester.tap(find.byKey(const ValueKey('confirm-note-issue')));
    await tester.pumpAndSettle();

    expect(
      find.text('Credit notes cannot exceed the remaining invoice total.'),
      findsOneWidget,
    );
    expect(find.text('Credit Note · CN-001'), findsOneWidget);
    expect(find.textContaining('CN-2026-'), findsNothing);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('issues and renders debit notes locally', (tester) async {
    await tester.binding.setSurfaceSize(const Size(900, 1100));
    await tester.pumpWidget(_InvoicingTestApp(invoices: [_invoice()]));
    await tester.pumpAndSettle();

    final debitButton = find.byKey(
      const ValueKey('invoicing-issue-debit-note'),
    );
    await tester.ensureVisible(debitButton);
    await tester.tap(debitButton);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-note-issue')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Debit Note · DN-2026-'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('uses GoRouter links for payments and returns', (tester) async {
    await tester.binding.setSurfaceSize(const Size(900, 1100));
    final app = _InvoicingTestApp();
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    final paymentsLink = find.byKey(const ValueKey('invoicing-payments-link'));
    await tester.ensureVisible(paymentsLink);
    await tester.tap(paymentsLink);
    await tester.pumpAndSettle();
    expect(find.text('Payments & refunds'), findsOneWidget);

    tester
        .state<_InvoicingTestAppState>(find.byType(_InvoicingTestApp))
        ._router
        .go('/invoices');
    await tester.pumpAndSettle();
    final returnsLink = find.byKey(const ValueKey('invoicing-returns-link'));
    await tester.ensureVisible(returnsLink);
    await tester.tap(returnsLink);
    await tester.pumpAndSettle();
    expect(find.text('Sales returns'), findsOneWidget);

    await tester.binding.setSurfaceSize(null);
  });
}

SalesInvoice _invoice({
  String createdBy = 'user-02',
  double total = 100,
  List<AdjustmentNote> notes = const [],
}) => SalesInvoice(
  invoiceNumber: 'INV-TEST-1',
  orderNumber: 'SO-TEST-1',
  customerNameEn: 'Test Customer',
  customerNameAr: 'عميل الاختبار',
  createdBy: createdBy,
  commercialStatus: InvoiceCommercialStatus.draft,
  accountingStatus: InvoiceAccountingStatus.pending,
  subtotal: total,
  taxTotal: 0,
  grandTotal: total,
  currency: 'YER',
  issueDate: '2026-12-11',
  lines: const [],
  notes: notes,
);

class _InvoicingTestApp extends StatefulWidget {
  const _InvoicingTestApp({this.invoices});

  final List<SalesInvoice>? invoices;

  @override
  State<_InvoicingTestApp> createState() => _InvoicingTestAppState();
}

class _InvoicingTestAppState extends State<_InvoicingTestApp> {
  late final _router = GoRouter(
    initialLocation: '/invoices',
    routes: [
      GoRoute(
        path: '/invoices',
        builder: (context, state) =>
            Scaffold(body: InvoicingScreen(invoices: widget.invoices)),
      ),
      GoRoute(
        path: '/payments',
        builder: (context, state) =>
            const Scaffold(body: PaymentsScreen()),
      ),
      GoRoute(
        path: '/returns',
        builder: (context, state) =>
            const Scaffold(body: SalesReturnsScreen()),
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
    supportedLocales: const [Locale('en'), Locale('ar')],
    theme: const SalesCoreTheme().light,
    routerConfig: _router,
  );
}
