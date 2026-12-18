import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_api/sales_api.dart';
import 'package:sales_sector_frontend/application/features/features.dart';
import 'package:sales_sector_frontend/repositories/repositories.dart';
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';
import 'package:sales_sector_frontend/core/widgets/sales_action_button.dart';
import 'package:sales_sector_frontend/ui/widgets/dirty_form_guard.dart';
import 'package:sales_sector_frontend/ui/screens/payments/payments_screen.dart';

void main() {
  testWidgets(
    'allocation selects eligible invoices and validates amount and payment balance',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1100, 1000));
      await tester.pumpWidget(_PaymentsTestApp());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('payments-tab-allocate')));
      await tester.pumpAndSettle();

      const invoiceId = '123e4567-e89b-12d3-a456-426614174002';
      expect(find.text('INV-TEST-1'), findsOneWidget);
      expect(find.text('INV-TEST-2'), findsOneWidget);
      expect(find.text('INV-TEST-KWD'), findsOneWidget);
      expect(find.text('INV-TEST-DRAFT'), findsNothing);
      expect(
        tester
            .widget<CheckboxListTile>(
              find.byKey(
                const ValueKey(
                  'payment-allocation-select-123e4567-e89b-12d3-a456-426614174005',
                ),
              ),
            )
            .onChanged,
        isNull,
      );
      expect(
        find.byKey(const ValueKey('payment-allocation-server-balance-note')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('payment-allocation-select-$invoiceId')),
      );
      await tester.pumpAndSettle();
      final amountField = _monetaryInput(
        'payment-allocation-amount-$invoiceId',
      );

      await tester.enterText(amountField, '0');
      await tester.ensureVisible(
        find.byKey(const ValueKey('payment-allocation-action')),
      );
      await tester.tap(find.byKey(const ValueKey('payment-allocation-action')));
      await tester.pumpAndSettle();
      expect(find.text('Enter an amount greater than zero.'), findsOneWidget);

      await tester.enterText(amountField, '-5');
      await tester.tap(find.byKey(const ValueKey('payment-allocation-action')));
      await tester.pumpAndSettle();
      expect(find.text('Enter an amount greater than zero.'), findsOneWidget);

      await tester.enterText(amountField, '125.01');
      await tester.tap(find.byKey(const ValueKey('payment-allocation-action')));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Total allocations cannot exceed the payment balance available.',
        ),
        findsOneWidget,
      );

      await tester.enterText(amountField, '201');
      await tester.tap(find.byKey(const ValueKey('payment-allocation-action')));
      await tester.pumpAndSettle();
      expect(
        find.text('Allocation cannot exceed the invoice total.'),
        findsOneWidget,
      );
      expect(_testRepository(tester).allocateCallCount, 0);

      await tester.binding.setSurfaceSize(null);
    },
  );

  testWidgets(
    'allocation pending submit is single-flight and API failure does not mutate',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1100, 1000));
      await tester.pumpWidget(_PaymentsTestApp());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('payments-tab-allocate')));
      await tester.pumpAndSettle();

      final repository = _testRepository(tester);
      const invoiceId = '123e4567-e89b-12d3-a456-426614174002';
      await tester.tap(
        find.byKey(const ValueKey('payment-allocation-select-$invoiceId')),
      );
      await tester.pumpAndSettle();
      final amountField = _monetaryInput(
        'payment-allocation-amount-$invoiceId',
      );
      await tester.enterText(amountField, '25');

      repository.allocateFailure = const ApiFailure(
        ResourceError('Allocation API unavailable'),
      );
      repository.allocateDelay = const Duration(milliseconds: 300);
      await tester.ensureVisible(
        find.byKey(const ValueKey('payment-allocation-action')),
      );
      await tester.tap(find.byKey(const ValueKey('payment-allocation-action')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('payment-allocation-action')));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      expect(repository.allocateCallCount, 1);
      expect(find.textContaining('Allocation API unavailable'), findsOneWidget);
      expect(repository.recordedAllocation, isNull);
      expect(repository.payments.first.allocations.length, 1);

      await tester.binding.setSurfaceSize(null);
    },
  );

  testWidgets('allocates across invoices sequentially with distinct keys', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1100, 1000));
    await tester.pumpWidget(_PaymentsTestApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('payments-tab-allocate')));
    await tester.pumpAndSettle();

    const invoiceIds = [
      '123e4567-e89b-12d3-a456-426614174002',
      '123e4567-e89b-12d3-a456-426614174004',
    ];
    for (final invoiceId in invoiceIds) {
      await tester.tap(
        find.byKey(ValueKey('payment-allocation-select-$invoiceId')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        _monetaryInput('payment-allocation-amount-$invoiceId'),
        '20',
      );
    }

    await tester.ensureVisible(
      find.byKey(const ValueKey('payment-allocation-action')),
    );
    await tester.tap(find.byKey(const ValueKey('payment-allocation-action')));
    await tester.pumpAndSettle();

    final repository = _testRepository(tester);
    expect(repository.allocateCallCount, 2);
    expect(repository.allocationContexts, hasLength(2));
    expect(repository.allocationContexts.toSet(), hasLength(2));
    expect(repository.payments.first.allocations, hasLength(3));
    expect(find.text('Payment allocated successfully.'), findsOneWidget);

    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('gates recording, allocation and refunds by their permissions', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1100, 1000));
    await tester.pumpWidget(
      _PaymentsTestApp(canRecordPayments: false, canRefundPayments: true),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining(
        'Recording and allocation require sales.payment.record',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('payments-tab-allocate')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('payment-allocation-panel')),
      findsOneWidget,
    );
    final allocateButton = tester.widget<SalesActionButton>(
      find.byKey(const ValueKey('payment-allocation-action')),
    );
    expect(allocateButton.onPressed, isNull);
    await tester.tap(find.byKey(const ValueKey('payments-tab-refund')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<SalesActionButton>(
            find.byKey(const ValueKey('refund-submit')),
          )
          .onPressed,
      isNotNull,
    );

    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('validates positive payment and creates unique local keys', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1100, 1000));
    await tester.pumpWidget(_PaymentsTestApp());
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('payment-customer-search')),
      'Kuwait',
    );
    await tester.tap(find.byKey(const ValueKey('payment-customer-select')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kuwait Customer').last);
    await tester.pumpAndSettle();

    final amountField = _monetaryInput('payment-amount');
    await tester.enterText(amountField, '0');
    await tester.tap(find.byKey(const ValueKey('payment-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter an amount greater than zero.'), findsOneWidget);
    expect(find.byKey(const ValueKey('payment-idempotency-key')), findsNothing);

    await tester.enterText(amountField, '250.50');
    await tester.tap(find.byKey(const ValueKey('payment-submit')));
    await tester.pump();
    final keyField = tester.widget<TextFormField>(
      find.byKey(const ValueKey('payment-idempotency-key')),
    );
    final firstKey = keyField.controller!.text;
    expect(
      firstKey,
      matches(RegExp(r'^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$')),
    );
    expect(
      tester
          .widget<SalesActionButton>(
            find.byKey(const ValueKey('payment-submit')),
          )
          .onPressed,
      isNull,
    );
    expect(tester.widget<TextFormField>(amountField).enabled, isFalse);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.text('Payment recorded successfully.'), findsOneWidget);
    expect(find.text('250.500 KWD'), findsOneWidget);
    final recorded = _testRepository(tester).recordedPayment!;
    expect(recorded.customerId, '123e4567-e89b-12d3-a456-426614174000');
    expect(recorded.customerId, isNot('Kuwait Customer'));
    expect(recorded.currency, 'KWD');

    await tester.tap(find.byKey(const ValueKey('payment-type-select')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Advance').last);
    await tester.pumpAndSettle();
    await tester.enterText(amountField, '10');
    await tester.tap(find.byKey(const ValueKey('payment-submit')));
    await tester.pump();
    final secondKey = tester
        .widget<TextFormField>(
          find.byKey(const ValueKey('payment-idempotency-key')),
        )
        .controller!
        .text;
    expect(secondKey, isNot(firstKey));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(
      _testRepository(tester).recordedPayment!.paymentType,
      PaymentType.advance,
    );
    expect(
      _testRepository(tester).recordedPayment!.customerId,
      '123e4567-e89b-12d3-a456-426614174000',
    );

    await tester.binding.setSurfaceSize(null);
  });

  testWidgets(
    'refund must be positive and within selected refundable balance',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1100, 1000));
      await tester.pumpWidget(_PaymentsTestApp());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('payments-tab-refund')));
      await tester.pumpAndSettle();

      await tester.enterText(_monetaryInput('refund-amount'), '125.01');
      await tester.enterText(
        find.byKey(const ValueKey('refund-reason')),
        'Duplicate receipt',
      );
      await tester.tap(find.byKey(const ValueKey('refund-submit')));
      await tester.pumpAndSettle();
      expect(
        find.text('Refund cannot exceed the refundable balance.'),
        findsOneWidget,
      );

      await tester.enterText(_monetaryInput('refund-amount'), '0');
      await tester.tap(find.byKey(const ValueKey('refund-submit')));
      await tester.pumpAndSettle();
      expect(find.text('Enter an amount greater than zero.'), findsOneWidget);

      await tester.enterText(_monetaryInput('refund-amount'), '25');
      await tester.tap(find.byKey(const ValueKey('refund-submit')));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      expect(find.text('Refund recorded successfully.'), findsOneWidget);
      final refund = _testRepository(tester).recordedRefund!;
      expect(refund.customerId, '123e4567-e89b-12d3-a456-426614174000');
      expect(refund.paymentId, 'PAY-2026-00318');
      expect(find.text('Refundable: 100.00 YER'), findsOneWidget);
      expect(find.text('Refunds: 1'), findsOneWidget);
      expect(find.text('Last reason: Duplicate receipt'), findsOneWidget);

      await tester.binding.setSurfaceSize(null);
    },
  );

  testWidgets(
    'missing payment permissions disable mutations and back navigates',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1100, 1000));
      await tester.pumpWidget(
        _PaymentsTestApp(canRecordPayments: false, canRefundPayments: false),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('You do not have permission to record'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<SalesActionButton>(
              find.byKey(const ValueKey('payment-submit')),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.byKey(const ValueKey('payments-tab-refund')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<SalesActionButton>(
              find.byKey(const ValueKey('refund-submit')),
            )
            .onPressed,
        isNull,
      );

      await tester.tap(find.byKey(const ValueKey('payments-back-to-invoices')));
      await tester.pumpAndSettle();
      expect(find.text('Invoices route'), findsOneWidget);

      await tester.binding.setSurfaceSize(null);
    },
  );

  testWidgets('confirms navigation when the payment form is dirty', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1100, 1000));
    final guard = DirtyFormGuard();
    await tester.pumpWidget(_PaymentsTestApp(dirtyFormGuard: guard));
    await tester.pumpAndSettle();

    await tester.enterText(_monetaryInput('payment-amount'), '42');
    await tester.tap(find.byKey(const ValueKey('payments-back-to-invoices')));
    await tester.pumpAndSettle();
    expect(
      find.text('Leave this page? Unsaved changes will be lost.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Stay'));
    await tester.pumpAndSettle();
    expect(find.text('Payments & refunds'), findsOneWidget);
    expect(guard.isDirty, isTrue);

    await tester.tap(find.byKey(const ValueKey('payments-back-to-invoices')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    expect(find.text('Invoices route'), findsOneWidget);
    expect(guard.isDirty, isFalse);

    guard.dispose();
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('stacks narrow content and keeps payment values left-to-right', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(_PaymentsTestApp());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final paymentReference = find.text('PAY-2026-00318');
    final identifierDirection = tester.widget<Directionality>(
      find
          .ancestor(of: paymentReference, matching: find.byType(Directionality))
          .first,
    );
    expect(identifierDirection.textDirection, TextDirection.ltr);
    final amountDirection = tester.widget<Directionality>(
      find
          .ancestor(
            of: find.text('250.00 YER'),
            matching: find.byType(Directionality),
          )
          .first,
    );
    expect(amountDirection.textDirection, TextDirection.ltr);

    await tester.binding.setSurfaceSize(null);
  });
}

class _FakePaymentsRepository implements PaymentsRepository {
  Payment? recordedPayment;
  Refund? recordedRefund;
  AllocatePaymentRequest? recordedAllocation;
  final List<String> allocationContexts = [];
  ApiResult<Payment>? allocateFailure;
  Duration allocateDelay = Duration.zero;
  int allocateCallCount = 0;

  final payments = <Payment>[
    const Payment(
      id: 'PAY-2026-00318',
      customerId: '123e4567-e89b-12d3-a456-426614174000',
      paymentType: PaymentType.payment,
      amount: '250.00',
      currency: 'YER',
      idempotencyKey: 'fake-key-00318',
      allocations: [
        PaymentAllocation(
          invoiceId: 'invoice-allocated',
          allocatedAmount: '125.00',
        ),
      ],
    ),
    const Payment(
      id: 'PAY-2026-00317',
      customerId: '123e4567-e89b-12d3-a456-426614174001',
      paymentType: PaymentType.advance,
      amount: '150.00',
      currency: 'YER',
      idempotencyKey: 'fake-key-00317',
    ),
  ];

  @override
  Future<ApiResult<PageResult<Payment>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  }) async => ApiSuccess(
    PageResult<Payment>(
      page: page,
      pageSize: pageSize,
      total: payments.length,
      items: payments,
    ),
  );

  @override
  Future<ApiResult<Payment>> record(
    Payment request, {
    RequestContext? context,
  }) async {
    recordedPayment = request;
    final recorded = Payment(
      id: 'PAY-${context?.idempotencyKey ?? 'new'}',
      customerId: request.customerId,
      paymentType: request.paymentType,
      amount: request.amount,
      currency: request.currency,
      idempotencyKey: context?.idempotencyKey ?? request.idempotencyKey,
      allocations: request.allocations,
    );
    payments.insert(0, recorded);
    return ApiSuccess(recorded);
  }

  @override
  Future<ApiResult<Payment>> recordAdvance(
    Payment request, {
    RequestContext? context,
  }) => record(request, context: context);

  @override
  Future<ApiResult<Payment>> allocate(
    String paymentId,
    AllocatePaymentRequest request, {
    RequestContext? context,
  }) async {
    allocateCallCount++;
    allocationContexts.add(context?.idempotencyKey ?? '');
    if (allocateDelay != Duration.zero) {
      await Future<void>.delayed(allocateDelay);
    }
    if (allocateFailure != null) return allocateFailure!;
    recordedAllocation = request;
    final index = payments.indexWhere((payment) => payment.id == paymentId);
    if (index < 0) {
      return const ApiFailure(ResourceError('Payment not found'));
    }
    final payment = payments[index];
    final updated = Payment(
      id: payment.id,
      customerId: payment.customerId,
      paymentType: payment.paymentType,
      amount: payment.amount,
      currency: payment.currency,
      idempotencyKey: payment.idempotencyKey,
      allocations: [
        ...payment.allocations,
        PaymentAllocation(
          invoiceId: request.invoiceId,
          allocatedAmount: request.amount,
        ),
      ],
    );
    payments[index] = updated;
    return ApiSuccess(updated);
  }

  @override
  Future<ApiResult<Refund>> recordRefund(
    Refund request, {
    RequestContext? context,
  }) async {
    recordedRefund = request;
    return ApiSuccess(
      Refund(
        id: 'REF-${context?.idempotencyKey ?? 'new'}',
        customerId: request.customerId,
        paymentId: request.paymentId,
        amount: request.amount,
        reason: request.reason,
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Finder _monetaryInput(String key) => find.descendant(
  of: find.byKey(ValueKey(key)),
  matching: find.byType(TextFormField),
);

class _PaymentsTestApp extends StatefulWidget {
  const _PaymentsTestApp({
    this.canRecordPayments = true,
    this.canRefundPayments = true,
    this.dirtyFormGuard,
  });

  final bool canRecordPayments;
  final bool canRefundPayments;
  final DirtyFormGuard? dirtyFormGuard;

  @override
  State<_PaymentsTestApp> createState() => _PaymentsTestAppState();
}

class _PaymentsTestAppState extends State<_PaymentsTestApp> {
  late final PaymentsController _paymentsController;
  late final CustomersController _customersController;
  late final InvoicingController _invoicingController;
  late final _FakePaymentsRepository _repository;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _repository = _FakePaymentsRepository();
    _paymentsController = PaymentsController(repository: _repository);
    _customersController = CustomersController(
      repository: _FakeCustomersRepository(),
    );
    _invoicingController = InvoicingController(
      repository: _FakeInvoicingRepository(),
    );
    _router = GoRouter(
      initialLocation: '/payments',
      routes: [
        GoRoute(
          path: '/payments',
          onExit: (context, state) =>
              widget.dirtyFormGuard?.confirmExit(context) ?? Future.value(true),
          builder: (context, state) => Scaffold(
            body: PaymentsScreen(
              canRecordPayments: widget.canRecordPayments,
              canRefundPayments: widget.canRefundPayments,
              dirtyFormGuard: widget.dirtyFormGuard,
              paymentsController: _paymentsController,
              customersController: _customersController,
              invoicingController: _invoicingController,
            ),
          ),
        ),
        GoRoute(
          path: '/invoices',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Invoices route'))),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _router.dispose();
    _paymentsController.close();
    _customersController.close();
    _invoicingController.close();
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

_FakePaymentsRepository _testRepository(WidgetTester tester) =>
    (tester.state(find.byType(_PaymentsTestApp)) as _PaymentsTestAppState)
        ._repository;

class _FakeInvoicingRepository implements InvoicingRepository {
  @override
  Future<ApiResult<PageResult<SalesInvoice>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  }) async {
    final invoices =
        [
          const SalesInvoice(
            id: '123e4567-e89b-12d3-a456-426614174002',
            customerId: '123e4567-e89b-12d3-a456-426614174000',
            orderId: 'order-1',
            invoiceNumber: 'INV-TEST-1',
            currency: 'YER',
            commercialStatus: CommercialStatus.commercialPosted,
            accountingStatus: AccountingStatus.posted,
            total: '200',
            lines: [],
          ),
          const SalesInvoice(
            id: '123e4567-e89b-12d3-a456-426614174004',
            customerId: '123e4567-e89b-12d3-a456-426614174000',
            orderId: 'order-2',
            invoiceNumber: 'INV-TEST-2',
            currency: 'YER',
            commercialStatus: CommercialStatus.commercialPosted,
            accountingStatus: AccountingStatus.partiallyPosted,
            total: '75',
            lines: [],
          ),
          const SalesInvoice(
            id: '123e4567-e89b-12d3-a456-426614174005',
            customerId: '123e4567-e89b-12d3-a456-426614174000',
            orderId: 'order-3',
            invoiceNumber: 'INV-TEST-KWD',
            currency: 'KWD',
            commercialStatus: CommercialStatus.commercialPosted,
            accountingStatus: AccountingStatus.posted,
            total: '300',
            lines: [],
          ),
          const SalesInvoice(
            id: '123e4567-e89b-12d3-a456-426614174006',
            customerId: '123e4567-e89b-12d3-a456-426614174000',
            orderId: 'order-4',
            invoiceNumber: 'INV-TEST-DRAFT',
            currency: 'YER',
            commercialStatus: CommercialStatus.draft,
            accountingStatus: AccountingStatus.posted,
            total: '500',
            lines: [],
          ),
        ].where((invoice) {
          return status == null || invoice.commercialStatus == status;
        }).toList();
    return ApiSuccess(
      PageResult<SalesInvoice>(
        page: page,
        pageSize: pageSize,
        total: invoices.length,
        items: invoices,
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCustomersRepository implements CustomersRepository {
  @override
  Future<ApiResult<PageResult<CustomerProfile>>> list({
    int page = 1,
    int pageSize = 20,
    String? query,
    String? status,
    RequestContext? context,
  }) async => const ApiSuccess(
    PageResult<CustomerProfile>(
      page: 1,
      pageSize: 20,
      total: 2,
      items: [
        CustomerProfile(
          id: '123e4567-e89b-12d3-a456-426614174000',
          tenantId: 'tenant-1',
          companyId: 'company-1',
          customerCode: 'C-001',
          customerRef: 'REF-001',
          name: 'Kuwait Customer',
          defaultCurrency: 'KWD',
          paymentTermsDays: 30,
          status: 'Active',
        ),
        CustomerProfile(
          id: '123e4567-e89b-12d3-a456-426614174001',
          tenantId: 'tenant-1',
          companyId: 'company-1',
          customerCode: 'C-002',
          customerRef: 'REF-002',
          name: 'Yemen Customer',
          defaultCurrency: 'YER',
          paymentTermsDays: 30,
          status: 'Active',
        ),
      ],
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
