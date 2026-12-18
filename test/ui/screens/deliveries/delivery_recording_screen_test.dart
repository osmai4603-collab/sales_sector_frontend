import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_api/sales_api.dart';
import 'package:sales_sector_frontend/application/features/fulfillment/fulfillment_controller.dart';
import 'package:sales_sector_frontend/application/features/orders/orders_controller.dart';
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';
import 'package:sales_sector_frontend/core/utils/decimal_money.dart';
import 'package:sales_sector_frontend/repositories/fulfillment_repository.dart';
import 'package:sales_sector_frontend/repositories/orders_repository.dart';
import 'package:sales_sector_frontend/ui/screens/deliveries/delivery_recording_screen.dart';

void main() {
  late GoRouter router;
  late FulfillmentController fulfillmentController;
  late _FakeFulfillmentRepository fulfillmentRepository;

  setUp(() {
    fulfillmentRepository = _FakeFulfillmentRepository();
    fulfillmentController = FulfillmentController(
      repository: fulfillmentRepository,
    );
  });
  tearDown(() => fulfillmentController.close());

  Widget buildApp({
    String location = '/deliveries/new',
    DeliveryOrderData? order,
    OrdersController? ordersController,
    bool loadOrders = false,
  }) {
    router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: '/deliveries/new',
          builder: (context, state) => Scaffold(
            body: DeliveryRecordingScreen(
              initialOrderId: state.uri.queryParameters['order_id'],
              fulfillmentController: fulfillmentController,
              ordersController: ordersController,
              order: loadOrders ? null : order ?? _testOrder(id: 'order-00181'),
            ),
          ),
        ),
        GoRoute(
          path: '/orders',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Reached orders'))),
        ),
        GoRoute(
          path: '/invoices',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Reached invoices'))),
        ),
        GoRoute(
          path: '/deliveries/:id',
          builder: (context, state) => Scaffold(
            body: Center(
              child: Text(
                'Reached delivery ${state.pathParameters['id']} for order ${state.uri.queryParameters['order_id']}',
              ),
            ),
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
      buildApp(
        location: '/deliveries/new?order_id=route-order-9',
        order: _testOrder(id: 'route-order-9'),
      ),
    );

    final orderIdField = tester.widget<TextField>(
      find.byKey(const ValueKey('delivery-order-id')),
    );
    expect(orderIdField.controller!.text, 'route-order-9');
    expect(find.text('SO-2026-00181'), findsOneWidget);
  });

  testWidgets('unknown requested order cannot fall back to another order', (
    tester,
  ) async {
    final ordersController = OrdersController(
      repository: _FakeOrdersRepository(),
    );
    addTearDown(ordersController.close);
    await tester.pumpWidget(
      buildApp(
        location: '/deliveries/new?order_id=missing-order',
        ordersController: ordersController,
        loadOrders: true,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sales order not found'), findsOneWidget);
    expect(find.textContaining('missing-order'), findsOneWidget);
    expect(find.text('SO-OTHER-001'), findsNothing);
    expect(find.text('other-customer-id'), findsNothing);
    expect(find.text('OTHER-SKU'), findsNothing);
    expect(find.byKey(const ValueKey('delivery-submit')), findsNothing);
    expect(fulfillmentRepository.recorded, isFalse);
    expect(
      find.byKey(const ValueKey('delivery-orders-reload')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('delivery-not-found-orders-navigation')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey('delivery-not-found-orders-navigation')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Reached orders'), findsOneWidget);
  });

  testWidgets('mismatched supplied order cannot be submitted', (tester) async {
    await tester.pumpWidget(
      buildApp(
        location: '/deliveries/new?order_id=missing-order',
        order: _testOrder(id: 'order-00181'),
      ),
    );

    expect(find.text('Sales order not found'), findsOneWidget);
    expect(find.text('SO-2026-00181'), findsNothing);
    expect(find.byKey(const ValueKey('delivery-submit')), findsNothing);
    expect(fulfillmentRepository.recorded, isFalse);
  });

  testWidgets('validates remaining quantity and confirms immutable recording', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 1200));
    await tester.pumpWidget(
      buildApp(location: '/deliveries/new?order_id=order-00181'),
    );

    final firstLineField = find.byKey(const ValueKey('delivery-qty-SKU-1042'));
    await tester.ensureVisible(firstLineField);
    await tester.enterText(firstLineField, '5');
    await tester.pump();

    expect(find.text('Maximum 4'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('delivery-submit')))
          .onPressed,
      isNull,
    );
    await tester.binding.setSurfaceSize(null);

    await tester.enterText(firstLineField, '4');
    await tester.pump();
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('delivery-submit')))
          .onPressed,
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
    expect(fulfillmentRepository.recordedOrderId, 'order-00181');
    expect(
      find.text('Delivery DEL-TEST-001 was recorded successfully.'),
      findsOneWidget,
    );
    expect(find.text('10'), findsWidgets);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('delivery-submit')))
          .onPressed,
      isNull,
    );
    await tester.tap(find.byKey(const ValueKey('delivery-view-details')));
    await tester.pumpAndSettle();
    expect(
      find.text('Reached delivery delivery-001 for order order-00181'),
      findsOneWidget,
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

DeliveryOrderData _testOrder({required String id}) {
  return DeliveryOrderData(
    id: id,
    orderNumber: 'SO-2026-00181',
    customerNameEn: 'Al-Ufuq Industrial Supplies Est.',
    customerNameAr: 'مؤسسة الأفق للتوريدات الصناعية',
    isConfirmed: true,
    lines: [
      DeliveryLineData(
        sku: 'SKU-1042',
        orderLineId: 'line-1042',
        nameEn: 'Standard Industrial Controller',
        nameAr: 'وحدة تحكم صناعية قياسية',
        orderedQuantity: DecimalMoney.parse('10', places: 6),
        deliveredQuantity: DecimalMoney.parse('6', places: 6),
        deliverNowQuantity: DecimalMoney.zero(places: 6),
      ),
      DeliveryLineData(
        sku: 'SKU-3018',
        orderLineId: 'line-3018',
        nameEn: 'Three-Phase Circuit Breaker',
        nameAr: 'قاطع كهربائي ثلاثي الطور',
        orderedQuantity: DecimalMoney.parse('20', places: 6),
        deliveredQuantity: DecimalMoney.parse('12', places: 6),
        deliverNowQuantity: DecimalMoney.zero(places: 6),
      ),
    ],
  );
}

class _FakeFulfillmentRepository implements FulfillmentRepository {
  bool recorded = false;
  String? recordedOrderId;

  @override
  Future<ApiResult<Delivery>> get(String id, {RequestContext? context}) async {
    return ApiSuccess(
      Delivery(
        orderId: 'order-00181',
        lines: const [],
        deliveryNumber: 'DEL-TEST-001',
      ),
    );
  }

  @override
  Future<ApiResult<PageResult<Delivery>>> list({
    int page = 1,
    int pageSize = 20,
    String? orderId,
    RequestContext? context,
  }) async {
    return ApiSuccess(
      PageResult<Delivery>(
        items: const [],
        page: page,
        pageSize: pageSize,
        total: 0,
      ),
    );
  }

  @override
  Future<ApiResult<Delivery>> record(
    String orderId,
    RecordDeliveryRequest request, {
    RequestContext? context,
  }) async {
    recorded = true;
    recordedOrderId = orderId;
    return ApiSuccess(
      Delivery(
        id: 'delivery-001',
        orderId: orderId,
        deliveryNumber: 'DEL-TEST-001',
        lines: request.delivery.lines,
      ),
    );
  }
}

class _FakeOrdersRepository implements OrdersRepository {
  @override
  Future<ApiResult<PageResult<SalesOrder>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  }) async {
    return ApiSuccess(
      PageResult<SalesOrder>(
        items: const [
          SalesOrder(
            id: 'another-order',
            customerId: 'other-customer-id',
            orderNumber: 'SO-OTHER-001',
            currency: 'YER',
            orderStatus: OrderStatus.confirmed,
            invoicingPolicy: InvoicingPolicy.delivered,
            lines: [
              OrderLine(
                id: 'other-line',
                productId: 'OTHER-SKU',
                orderedQuantity: '10',
                deliveredQuantity: '6',
                unitPrice: '1',
              ),
            ],
          ),
        ],
        page: page,
        pageSize: pageSize,
        total: 1,
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
