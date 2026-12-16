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
  testWidgets('shows GAP-015 limitation and disables payment allocation', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1100, 1000));
    await tester.pumpWidget(_PaymentsTestApp());
    await tester.pumpAndSettle();

    expect(find.textContaining('GAP-015'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('payments-tab-allocate')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('allocation-gap009-notice')),
      findsOneWidget,
    );
    final allocateButton = tester.widget<SalesActionButton>(
      find.byKey(const ValueKey('payment-allocation-action')),
    );
    expect(allocateButton.onPressed, isNotNull);

    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('validates positive payment and creates unique local keys', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1100, 1000));
    await tester.pumpWidget(_PaymentsTestApp());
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
    expect(find.text('250.50 YER'), findsOneWidget);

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
      expect(find.text('Refundable: 100.00 YER'), findsOneWidget);
      expect(find.text('Refunds: 1'), findsOneWidget);
      expect(find.text('Last reason: Duplicate receipt'), findsOneWidget);

      await tester.binding.setSurfaceSize(null);
    },
  );

  testWidgets(
    'Cashier limitation disables mutations and back navigates to invoices',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1100, 1000));
      await tester.pumpWidget(_PaymentsTestApp(canModifySales: false));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('You do not have sales.modify'),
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
  final _payments = <Payment>[
    const Payment(
      id: 'PAY-2026-00318',
      customerId: 'Al-Ufuq Industrial Supplies Est.',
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
      customerId: 'Al-Nukhba Trading & Contracting Co.',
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
      total: _payments.length,
      items: _payments,
    ),
  );

  @override
  Future<ApiResult<Payment>> record(
    Payment request, {
    RequestContext? context,
  }) async {
    final recorded = Payment(
      id: 'PAY-${context?.idempotencyKey ?? 'new'}',
      customerId: request.customerId,
      paymentType: request.paymentType,
      amount: request.amount,
      currency: request.currency,
      idempotencyKey: context?.idempotencyKey ?? request.idempotencyKey,
      allocations: request.allocations,
    );
    _payments.insert(0, recorded);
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
    final index = _payments.indexWhere((payment) => payment.id == paymentId);
    if (index < 0) {
      return const ApiFailure(ResourceError('Payment not found'));
    }
    final payment = _payments[index];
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
    _payments[index] = updated;
    return ApiSuccess(updated);
  }

  @override
  Future<ApiResult<Refund>> recordRefund(
    Refund request, {
    RequestContext? context,
  }) async => ApiSuccess(
    Refund(
      id: 'REF-${context?.idempotencyKey ?? 'new'}',
      customerId: request.customerId,
      paymentId: request.paymentId,
      amount: request.amount,
      reason: request.reason,
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Finder _monetaryInput(String key) => find.descendant(
  of: find.byKey(ValueKey(key)),
  matching: find.byType(TextFormField),
);

class _PaymentsTestApp extends StatefulWidget {
  const _PaymentsTestApp({this.canModifySales = true, this.dirtyFormGuard});

  final bool canModifySales;
  final DirtyFormGuard? dirtyFormGuard;

  @override
  State<_PaymentsTestApp> createState() => _PaymentsTestAppState();
}

class _PaymentsTestAppState extends State<_PaymentsTestApp> {
  late final PaymentsController _paymentsController;
  late final _FakePaymentsRepository _repository;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _repository = _FakePaymentsRepository();
    _paymentsController = PaymentsController(repository: _repository);
    _router = GoRouter(
      initialLocation: '/payments',
      routes: [
        GoRoute(
          path: '/payments',
          onExit: (context, state) =>
              widget.dirtyFormGuard?.confirmExit(context) ?? Future.value(true),
          builder: (context, state) => Scaffold(
            body: PaymentsScreen(
              canModifySales: widget.canModifySales,
              dirtyFormGuard: widget.dirtyFormGuard,
              paymentsController: _paymentsController,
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
