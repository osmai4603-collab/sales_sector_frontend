import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sales_api/sales_api.dart';
import 'package:sales_sector_frontend/application/features/orders/orders_controller.dart';
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';
import 'package:sales_sector_frontend/repositories/orders_repository.dart';
import 'package:sales_sector_frontend/ui/screens/orders/sales_orders_screen.dart';

void main() {
  late _FakeOrdersRepository repository;
  late OrdersController controller;

  setUp(() {
    repository = _FakeOrdersRepository();
    controller = OrdersController(repository: repository);
  });

  tearDown(() => controller.close());

  Widget buildScreen({String currentUserId = 'user-01'}) {
    return MaterialApp(
      locale: const Locale('en'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      theme: const SalesCoreTheme().light,
      home: Scaffold(
        body: SalesOrdersScreen(
          controller: controller,
          initialOrderId: 'order-001',
          currentUserId: currentUserId,
        ),
      ),
    );
  }

  testWidgets('shows independent order status dimensions and server approval', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 1200));
    await tester.pumpWidget(buildScreen());
    await tester.pumpAndSettle();

    expect(find.text('Order status'), findsOneWidget);
    expect(find.text('Fulfillment status'), findsOneWidget);
    expect(find.text('Invoicing status'), findsOneWidget);
    expect(find.text('Payment status'), findsOneWidget);
    expect(find.text('Pending'), findsWidgets);
    expect(find.text('v3'), findsOneWidget);

    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('blocks approval when current user requested it', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 1200));
    await tester.pumpWidget(buildScreen());
    await tester.pumpAndSettle();

    final approveCredit = tester.widget<OutlinedButton>(
      find.byKey(const ValueKey('approve-APR-002')),
    );
    expect(approveCredit.onPressed, isNull);
    expect(
      find.byKey(const ValueKey('sod-explanation-APR-002')),
      findsOneWidget,
    );

    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('requires confirmation before cancelling', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 1200));
    await tester.pumpWidget(buildScreen());
    await tester.pumpAndSettle();

    final cancelButton = find.widgetWithText(OutlinedButton, 'Cancel order');
    await tester.ensureVisible(cancelButton);
    await tester.tap(cancelButton);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Cancelling this order is irreversible and cannot be undone. Continue?',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel order permanently'));
    await tester.pumpAndSettle();

    expect(repository.cancelled, isTrue);
    expect(find.text('Operation completed successfully.'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });
}

class _FakeOrdersRepository implements OrdersRepository {
  bool cancelled = false;

  SalesOrder get _order => const SalesOrder(
    id: 'order-001',
    customerId: 'customer-001',
    orderNumber: 'SO-2026-00184',
    currency: 'YER',
    orderStatus: OrderStatus.pending,
    fulfillmentStatus: FulfillmentStatus.notStarted,
    invoicingStatus: InvoicingStatus.notInvoiced,
    paymentStatus: PaymentStatus.unpaid,
    invoicingPolicy: InvoicingPolicy.delivered,
    version: 3,
    subtotal: '115000',
    taxTotal: '5550',
    total: '120550',
    lines: [
      OrderLine(
        id: 'line-1',
        productId: 'SKU-1042',
        orderedQuantity: '2',
        unitPrice: '45000',
        taxRate: '0.100',
        netAmount: '94500',
      ),
    ],
    approvals: [
      OrderApproval(
        id: 'APR-001',
        approvalType: 'DISCOUNT',
        status: 'Pending',
        requestedBy: 'user-02',
      ),
      OrderApproval(
        id: 'APR-002',
        approvalType: 'CREDIT',
        status: 'Pending',
        requestedBy: 'user-01',
      ),
    ],
  );

  @override
  Future<ApiResult<PageResult<SalesOrder>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  }) async {
    return ApiSuccess(
      PageResult<SalesOrder>(
        page: page,
        pageSize: pageSize,
        total: 1,
        items: [_order],
      ),
    );
  }

  @override
  Future<ApiResult<SalesOrder>> get(
    String id, {
    RequestContext? context,
  }) async => ApiSuccess(_order);

  @override
  Future<ApiResult<SalesOrder>> create(
    SalesOrder request, {
    RequestContext? context,
  }) async => ApiSuccess(request);

  @override
  Future<ApiResult<SalesOrder>> confirm(
    String id, {
    RequestContext? context,
  }) async {
    return ApiSuccess(
      SalesOrder(
        id: _order.id,
        customerId: _order.customerId,
        orderNumber: _order.orderNumber,
        currency: _order.currency,
        orderStatus: OrderStatus.confirmed,
        fulfillmentStatus: _order.fulfillmentStatus,
        invoicingStatus: _order.invoicingStatus,
        paymentStatus: _order.paymentStatus,
        invoicingPolicy: _order.invoicingPolicy,
        version: _order.version,
        subtotal: _order.subtotal,
        taxTotal: _order.taxTotal,
        total: _order.total,
        lines: _order.lines,
        approvals: _order.approvals,
      ),
    );
  }

  @override
  Future<ApiResult<SalesOrder>> approve(
    String id,
    ApproveOrderRequest request, {
    RequestContext? context,
  }) async => ApiSuccess(_order);

  @override
  Future<ApiResult<SalesOrder>> cancel(
    String id, {
    RequestContext? context,
  }) async {
    cancelled = true;
    return ApiSuccess(
      SalesOrder(
        id: _order.id,
        customerId: _order.customerId,
        orderNumber: _order.orderNumber,
        currency: _order.currency,
        orderStatus: OrderStatus.cancelled,
        fulfillmentStatus: _order.fulfillmentStatus,
        invoicingStatus: _order.invoicingStatus,
        paymentStatus: _order.paymentStatus,
        invoicingPolicy: _order.invoicingPolicy,
        version: _order.version,
        subtotal: _order.subtotal,
        taxTotal: _order.taxTotal,
        total: _order.total,
        lines: _order.lines,
        approvals: _order.approvals,
      ),
    );
  }
}
