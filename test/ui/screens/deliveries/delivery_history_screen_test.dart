import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_api/sales_api.dart';
import 'package:sales_sector_frontend/application/features/fulfillment/fulfillment_controller.dart';
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';
import 'package:sales_sector_frontend/repositories/fulfillment_repository.dart';
import 'package:sales_sector_frontend/ui/routes/app_routes.dart';
import 'package:sales_sector_frontend/ui/screens/deliveries/delivery_history_screen.dart';

void main() {
  late _FakeFulfillmentRepository repository;
  late FulfillmentController controller;
  late GoRouter router;

  setUp(() {
    repository = _FakeFulfillmentRepository();
    controller = FulfillmentController(repository: repository);
  });

  tearDown(() async {
    await controller.close();
  });

  Widget buildApp({String location = AppRoutes.deliveries}) {
    router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: AppRoutes.deliveries,
          builder: (context, state) => Scaffold(
            body: DeliveryHistoryScreen(
              initialOrderId: state.uri.queryParameters['order_id'],
              initialQuery: state.uri.queryParameters['q'],
              controller: controller,
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.deliveryDetail,
          builder: (context, state) => Scaffold(
            body: DeliveryDetailScreen(
              deliveryId: state.pathParameters['id']!,
              initialOrderId: state.uri.queryParameters['order_id'],
              initialQuery: state.uri.queryParameters['q'],
              controller: controller,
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

  testWidgets('lists read-only records and opens a delivery detail', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('DEL-001'), findsOneWidget);
    expect(find.text('Order ID: order-001'), findsOneWidget);
    expect(find.text('Lines: 1'), findsWidgets);
    expect(find.text('Delivered at: —'), findsWidgets);
    expect(find.byKey(const ValueKey('deliveries-load-more')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('delivery-open-delivery-001')));
    await tester.pumpAndSettle();

    expect(find.text('Delivery details'), findsOneWidget);
    expect(find.text('Delivery number: DEL-001'), findsOneWidget);
    expect(find.text('Order ID: order-001'), findsOneWidget);
    expect(find.text('line-001'), findsOneWidget);
    expect(find.text('2.5'), findsOneWidget);
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('search with no results provides a reset action', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('deliveries-search')),
      'missing',
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('No matching deliveries'), findsOneWidget);
    await tester.tap(find.text('Reset filters'));
    await tester.pumpAndSettle();
    expect(find.text('DEL-001'), findsOneWidget);
  });

  testWidgets('shows an explicit empty state', (tester) async {
    repository.items = const [];
    repository.total = 0;
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('No deliveries yet'), findsOneWidget);
    expect(find.text('No matching deliveries'), findsNothing);
  });

  testWidgets('passes the order ID filter through the existing API', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(location: '/deliveries?order_id=order-001'),
    );
    await tester.pumpAndSettle();
    expect(repository.requestedOrderId, 'order-001');
  });

  testWidgets('shows a retryable list error', (tester) async {
    repository.listError = true;
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Could not load deliveries'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('shows a retryable detail error', (tester) async {
    repository.detailError = true;
    await tester.pumpWidget(buildApp(location: '/deliveries/delivery-001'));
    await tester.pumpAndSettle();

    expect(find.text('Could not load delivery details'), findsOneWidget);
    expect(find.byKey(const ValueKey('delivery-detail-retry')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('delivery-detail-retry')));
    await tester.pumpAndSettle();
    expect(find.text('Delivery details unavailable'), findsOneWidget);
  });
}

class _FakeFulfillmentRepository implements FulfillmentRepository {
  List<Delivery> items = [
    const Delivery(
      id: 'delivery-001',
      orderId: 'order-001',
      deliveryNumber: 'DEL-001',
      lines: [DeliveryLine(orderLineId: 'line-001', quantity: '2.5')],
    ),
    const Delivery(
      id: 'delivery-002',
      orderId: 'order-002',
      deliveryNumber: 'DEL-002',
      lines: [DeliveryLine(orderLineId: 'line-002', quantity: '4')],
    ),
  ];
  int total = 25;
  bool listError = false;
  bool detailError = false;
  String? requestedOrderId;

  @override
  Future<ApiResult<PageResult<Delivery>>> list({
    int page = 1,
    int pageSize = 20,
    String? orderId,
    RequestContext? context,
  }) async {
    requestedOrderId = orderId;
    if (listError) {
      return const ApiFailure(ServerError(message: 'Delivery API unavailable'));
    }
    return ApiSuccess(
      PageResult<Delivery>(
        items: items,
        page: page,
        pageSize: pageSize,
        total: total,
      ),
    );
  }

  @override
  Future<ApiResult<Delivery>> get(String id, {RequestContext? context}) async {
    if (detailError) {
      return const ApiFailure(ResourceError('Delivery details unavailable'));
    }
    for (final delivery in items) {
      if (delivery.id == id) return ApiSuccess(delivery);
    }
    return const ApiFailure(ResourceError('Delivery not found'));
  }

  @override
  Future<ApiResult<Delivery>> record(
    String orderId,
    RecordDeliveryRequest request, {
    RequestContext? context,
  }) async => ApiSuccess(request.delivery);
}
