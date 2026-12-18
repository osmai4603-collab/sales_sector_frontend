import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_api/sales_api.dart' as api;
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';
import 'package:sales_sector_frontend/ui/screens/invoicing/invoicing_screen.dart';
import 'package:sales_sector_frontend/ui/screens/payments/payments_screen.dart';
import 'package:sales_sector_frontend/core/widgets/sales_action_button.dart';
import 'package:sales_sector_frontend/core/utils/decimal_money.dart';
import 'package:sales_sector_frontend/application/features/invoicing/invoicing_controller.dart';
import 'package:sales_sector_frontend/repositories/invoicing_repository.dart';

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

  testWidgets('failed approve does not mutate the local invoice', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 1100));
    await tester.pumpWidget(
      _InvoicingTestApp(
        invoices: [_invoice(createdBy: 'user-02')],
        failApprove: true,
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('invoicing-approve-post')),
    );
    await tester.tap(find.byKey(const ValueKey('invoicing-approve-post')));
    await tester.pumpAndSettle();

    expect(find.text('DRAFT'), findsWidgets);
    expect(find.textContaining('Commercial post failed'), findsOneWidget);
    expect(find.textContaining('corr-approve-1'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('failed credit note does not add a local note', (tester) async {
    await tester.binding.setSurfaceSize(const Size(900, 1100));
    await tester.pumpWidget(
      _InvoicingTestApp(
        invoices: [_invoice()],
        failNotes: true,
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('invoicing-issue-credit-note')),
    );
    await tester.tap(
      find.byKey(const ValueKey('invoicing-issue-credit-note')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('credit-note-amount')),
      '50',
    );
    await tester.tap(find.byKey(const ValueKey('confirm-note-issue')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Credit note failed'), findsOneWidget);
    expect(find.textContaining('corr-credit-1'), findsOneWidget);
    expect(find.textContaining('CN-2026-'), findsNothing);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('failed debit note does not add a local note', (tester) async {
    await tester.binding.setSurfaceSize(const Size(900, 1100));
    await tester.pumpWidget(
      _InvoicingTestApp(
        invoices: [_invoice()],
        failNotes: true,
      ),
    );
    await tester.pumpAndSettle();

    final debitButton = find.byKey(
      const ValueKey('invoicing-issue-debit-note'),
    );
    await tester.ensureVisible(debitButton);
    await tester.tap(debitButton);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-note-issue')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Debit note failed'), findsOneWidget);
    expect(find.textContaining('corr-debit-1'), findsOneWidget);
    expect(find.textContaining('Debit Note · DN-2026-'), findsNothing);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('new draft action rejects incomplete data without a draft', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(900, 1100));
    await tester.pumpWidget(
      _InvoicingTestApp(invoices: [_invoice(createdBy: 'user-02')]),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('invoicing-new-draft')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Draft not created'), findsOneWidget);
    expect(find.text('INV-DRAFT-'), findsNothing);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('rejects a credit note above the remaining invoice total', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(900, 1100));
    final invoice = _invoice(
      total: DecimalMoney.parse('100'),
      notes: [
        AdjustmentNote(
          noteNumber: 'CN-001',
          type: AdjustmentNoteType.creditNote,
          amount: DecimalMoney.parse('25'),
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

  testWidgets('issues and renders debit notes from the API result', (
    tester,
  ) async {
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

List<SalesInvoice> _testInvoices() => [
  SalesInvoice(
    id: 'invoice-312',
    customerId: 'customer-312',
    invoiceNumber: 'INV-2026-00312',
    orderNumber: 'SO-2026-00181',
    customerNameEn: 'Al-Ufuq Industrial Supplies Est.',
    customerNameAr: 'مؤسسة الأفق للتوريدات الصناعية',
    createdBy: 'user-01',
    commercialStatus: InvoiceCommercialStatus.commercialPosted,
    accountingStatus: InvoiceAccountingStatus.pending,
    subtotal: DecimalMoney.parse('42000'),
    taxTotal: DecimalMoney.parse('6200'),
    grandTotal: DecimalMoney.parse('48200'),
    currency: 'SAR',
    issueDate: '2026-12-09',
    lines: const [],
    notes: [
      AdjustmentNote(
        noteNumber: 'CN-2026-00041',
        type: AdjustmentNoteType.creditNote,
        amount: DecimalMoney.parse('2400'),
        currency: 'SAR',
        reasonEn: 'Received quantity variance adjustment',
        reasonAr: 'تسوية فرق كمية مستلمة',
      ),
    ],
  ),
  SalesInvoice(
    id: 'invoice-315',
    customerId: 'customer-315',
    invoiceNumber: 'INV-2026-00315',
    orderNumber: 'SO-2026-00184',
    customerNameEn: 'Al-Nukhba Trading & Contracting Co.',
    customerNameAr: 'شركة النخبة للتجارة والمقاولات',
    createdBy: 'user-02',
    commercialStatus: InvoiceCommercialStatus.draft,
    accountingStatus: InvoiceAccountingStatus.pending,
    subtotal: DecimalMoney.parse('115000'),
    taxTotal: DecimalMoney.parse('5550'),
    grandTotal: DecimalMoney.parse('120550'),
    currency: 'YER',
    issueDate: '2026-12-10',
    lines: const [],
    notes: const [],
  ),
  SalesInvoice(
    id: 'invoice-298',
    customerId: 'customer-298',
    invoiceNumber: 'INV-2026-00298',
    orderNumber: 'SO-2026-00168',
    customerNameEn: 'Rowad Energy & Services Co.',
    customerNameAr: 'شركة رواد الطاقة والخدمات',
    createdBy: 'user-03',
    commercialStatus: InvoiceCommercialStatus.commercialPosted,
    accountingStatus: InvoiceAccountingStatus.reconciliationRequired,
    subtotal: DecimalMoney.parse('80000'),
    taxTotal: DecimalMoney.parse('4000'),
    grandTotal: DecimalMoney.parse('84000'),
    currency: 'YER',
    issueDate: '2026-12-04',
    lines: const [],
    notes: const [],
  ),
];
SalesInvoice _invoice({
  String createdBy = 'user-02',
  DecimalMoney? total,
  List<AdjustmentNote> notes = const [],
}) {
  final invoiceTotal = total ?? DecimalMoney.parse('100');
  return SalesInvoice(
    id: 'invoice-test-1',
    customerId: 'customer-test-1',
    invoiceNumber: 'INV-TEST-1',
    orderNumber: 'SO-TEST-1',
    customerNameEn: 'Test Customer',
    customerNameAr: 'عميل الاختبار',
    createdBy: createdBy,
    commercialStatus: InvoiceCommercialStatus.draft,
    accountingStatus: InvoiceAccountingStatus.pending,
    subtotal: invoiceTotal,
    taxTotal: DecimalMoney.zero(),
    grandTotal: invoiceTotal,
    currency: 'YER',
    issueDate: '2026-12-11',
    lines: const [],
    notes: notes,
  );
}

class _ScreenInvoicingRepository implements InvoicingRepository {
  const _ScreenInvoicingRepository({
    this.failApprove = false,
    this.failNotes = false,
  });

  final bool failApprove;
  final bool failNotes;

  @override
  Future<api.ApiResult<api.PageResult<api.SalesInvoice>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    api.RequestContext? context,
  }) async => const api.ApiSuccess(
    api.PageResult<api.SalesInvoice>(
      page: 1,
      pageSize: 20,
      total: 0,
      items: [],
    ),
  );

  @override
  Future<api.ApiResult<api.SalesInvoice>> get(
    String id, {
    api.RequestContext? context,
  }) async => api.ApiSuccess(
    api.SalesInvoice(
      id: id,
      customerId: 'customer-test-1',
      orderId: 'SO-TEST-1',
      invoiceNumber: 'INV-TEST-1',
      currency: 'YER',
      lines: const [],
    ),
  );

  @override
  Future<api.ApiResult<api.SalesInvoice>> approve(
    String id,
    api.ApproveInvoiceRequest request, {
    api.RequestContext? context,
  }) async {
    if (failApprove) {
      return const api.ApiFailure(
        api.ConflictError(
          'Commercial post failed',
          code: 'ErrPostFailed',
          correlationId: 'corr-approve-1',
        ),
      );
    }
    return api.ApiSuccess(
      api.SalesInvoice(
        id: id,
        customerId: 'customer-test-1',
        orderId: 'SO-TEST-1',
        invoiceNumber: 'INV-TEST-1',
        currency: 'YER',
        commercialStatus: api.CommercialStatus.commercialPosted,
        lines: const [],
      ),
    );
  }

  @override
  Future<api.ApiResult<api.CreditNote>> issueCreditNote(
    api.CreateCreditNoteRequest request, {
    api.RequestContext? context,
  }) async {
    if (failNotes) {
      return const api.ApiFailure(
        api.ConflictError(
          'Credit note failed',
          code: 'ErrCreditNoteFailed',
          correlationId: 'corr-credit-1',
        ),
      );
    }
    return api.ApiSuccess(
      api.CreditNote(
        id: 'credit-test-1',
        customerId: request.creditNote.customerId,
        originalInvoiceId: request.creditNote.originalInvoiceId,
        currency: request.creditNote.currency,
        creditNoteNumber: 'CN-2026-00042',
        total: request.creditNote.total,
        lines: const [],
      ),
    );
  }

  @override
  Future<api.ApiResult<api.DebitNote>> issueDebitNote(
    api.DebitNote request, {
    api.RequestContext? context,
  }) async {
    if (failNotes) {
      return const api.ApiFailure(
        api.ConflictError(
          'Debit note failed',
          code: 'ErrDebitNoteFailed',
          correlationId: 'corr-debit-1',
        ),
      );
    }
    return api.ApiSuccess(
      api.DebitNote(
        id: 'debit-test-1',
        customerId: request.customerId,
        originalInvoiceId: request.originalInvoiceId,
        currency: request.currency,
        debitNoteNumber: 'DN-2026-00042',
        total: request.total,
        lines: const [],
      ),
    );
  }

  @override
  Future<api.ApiResult<api.SalesInvoice>> create(
    api.CreateInvoiceRequest request, {
    api.RequestContext? context,
  }) async => api.ApiSuccess(request.invoice);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _InvoicingTestApp extends StatefulWidget {
  const _InvoicingTestApp({
    this.invoices,
    this.failApprove = false,
    this.failNotes = false,
  });

  final List<SalesInvoice>? invoices;
  final bool failApprove;
  final bool failNotes;

  @override
  State<_InvoicingTestApp> createState() => _InvoicingTestAppState();
}

class _InvoicingTestAppState extends State<_InvoicingTestApp> {
  late final InvoicingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = InvoicingController(
      repository: _ScreenInvoicingRepository(
        failApprove: widget.failApprove,
        failNotes: widget.failNotes,
      ),
    );
  }

  late final _router = GoRouter(
    initialLocation: '/invoices',
    routes: [
      GoRoute(
        path: '/invoices',
        builder: (context, state) => Scaffold(
          body: InvoicingScreen(
            invoices: widget.invoices ?? _testInvoices(),
            currentUserId: 'user-01',
            invoicingController: _controller,
          ),
        ),
      ),
      GoRoute(
        path: '/payments',
        builder: (context, state) =>
            const Scaffold(body: PaymentsScreen(initialPayments: [])),
      ),
      GoRoute(
        path: '/returns',
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('Sales returns'))),
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    _controller.close();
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
