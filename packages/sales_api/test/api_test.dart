import 'package:flutter_test/flutter_test.dart';
import 'package:sales_api/sales_api.dart';

class _RecordingNetworkApi implements NetworkAPI {
  String? endpoint;
  String? method;
  Map<String, dynamic>? queryParameters;
  Map<String, dynamic>? headers;
  dynamic body;

  @override
  Future<ApiResult<T>> get<T>({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    method = 'GET';
    this.endpoint = endpoint;
    this.queryParameters = queryParameters;
    this.headers = headers;
    return ApiSuccess(fromJson(_sample));
  }

  @override
  Future<ApiResult<List<T>>> getList<T>({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    method = 'GET';
    this.endpoint = endpoint;
    this.queryParameters = queryParameters;
    this.headers = headers;
    return ApiSuccess([fromJson(_sample)]);
  }

  @override
  Future<ApiResult<String>> getText({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    method = 'GET';
    this.endpoint = endpoint;
    this.queryParameters = queryParameters;
    this.headers = headers;
    return const ApiSuccess('ok');
  }

  @override
  Future<ApiResult<T>> post<T>({
    required String endpoint,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    void Function(int sent, int total)? onSendProgress,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    method = 'POST';
    this.endpoint = endpoint;
    this.queryParameters = queryParameters;
    this.headers = headers;
    body = data;
    return ApiSuccess(fromJson(_sample));
  }

  @override
  Future<ApiResult<T>> put<T>({
    required String endpoint,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    method = 'PUT';
    this.endpoint = endpoint;
    this.queryParameters = queryParameters;
    this.headers = headers;
    body = data;
    return ApiSuccess(fromJson(_sample));
  }

  @override
  Future<ApiResult<T>> patch<T>({
    required String endpoint,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    method = 'PATCH';
    this.endpoint = endpoint;
    this.queryParameters = queryParameters;
    this.headers = headers;
    body = data;
    return ApiSuccess(fromJson(_sample));
  }

  Map<String, dynamic> get _sample => {
    'ID': '11111111-1111-1111-1111-111111111111',
    'TenantID': '22222222-2222-2222-2222-222222222222',
    'CompanyID': '33333333-3333-3333-3333-333333333333',
    'CustomerCode': 'C-001',
    'CustomerRef': 'ACME',
    'Name': 'Acme',
    'DefaultCurrency': 'USD',
    'PaymentStatus': 'Unpaid',
    'Currency': 'USD',
    'InvoicingPolicy': 'ORDERED',
    'lines': <Map<String, dynamic>>[],
    'approvals': <Map<String, dynamic>>[],
  };

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'customer create sends typed body, route and idempotency header',
    () async {
      final api = _RecordingNetworkApi();
      final clients = CustomersApi(api);

      await clients.create(
        const CreateCustomerRequest(
          customerCode: 'C-001',
          customerRef: 'ACME',
          name: 'Acme',
          defaultCurrency: 'USD',
        ),
        context: const RequestContext(idempotencyKey: 'fixed-key'),
      );

      expect(api.endpoint, '/api/v1/customers');
      expect(api.headers?['Idempotency-Key'], 'fixed-key');
      expect((api.body as Map)['CustomerCode'], 'C-001');
    },
  );

  test('customer list builds pagination and search query', () async {
    final api = _RecordingNetworkApi();
    final clients = CustomersApi(api);

    await clients.list(page: 2, pageSize: 10, query: 'acme');

    expect(api.queryParameters, {'page': 2, 'page_size': 10, 'q': 'acme'});
  });

  test('order delivery wraps the payload in a delivery object', () async {
    final api = _RecordingNetworkApi();
    final orders = FulfillmentApi(api);

    await orders.record(
      'order-1',
      const RecordDeliveryRequest(
        Delivery(
          orderId: 'order-1',
          lines: [DeliveryLine(orderLineId: 'line-1', quantity: '1')],
        ),
      ),
    );

    expect(api.endpoint, '/api/v1/orders/order-1/deliveries');
    expect((api.body as Map).containsKey('delivery'), isTrue);
  });

  test('observability uses root health routes', () async {
    final api = _RecordingNetworkApi();
    final observability = ObservabilityApi(api);

    final result = await observability.health();

    expect(api.endpoint, '/healthz');
    expect(result.data, 'ok');
  });

  test('payment record always carries an idempotency key', () async {
    final api = _RecordingNetworkApi();
    final payments = PaymentsApi(api);

    await payments.record(
      const Payment(customerId: 'c1', amount: '10.00', currency: 'USD'),
    );

    final body = api.body as Map;
    expect(body['customer_id'], 'c1');
    expect(body['idempotency_key'], isNotEmpty);
    expect(api.headers?['Idempotency-Key'], body['idempotency_key']);
  });

  test('contract routes cover every sales API unit', () async {
    final api = _RecordingNetworkApi();
    final client = SalesClient(api);

    await client.catalog.listProducts();
    expect(api.endpoint, '/api/v1/products');

    await client.pricing.quote(
      const PricingRequest(currency: 'USD', lines: []),
    );
    expect(api.endpoint, '/api/v1/pricing/quotes');
    expect(api.method, 'POST');
    expect(api.headers?['Idempotency-Key'], isNotEmpty);

    await client.quotations.list();
    expect(api.endpoint, '/api/v1/quotations');

    await client.orders.list();
    expect(api.endpoint, '/api/v1/orders');

    await client.fulfillment.list();
    expect(api.endpoint, '/api/v1/deliveries');

    await client.invoicing.list();
    expect(api.endpoint, '/api/v1/invoices');

    await client.payments.list();
    expect(api.endpoint, '/api/v1/payments');

    await client.returns.list();
    expect(api.endpoint, '/api/v1/returns');

    await client.reports.salesSummary(
      from: DateTime.utc(2026, 1, 1),
      to: DateTime.utc(2026, 1, 31),
    );
    expect(api.endpoint, '/api/v1/reports/sales-summary');
    expect(api.queryParameters, {'from': '2026-01-01', 'to': '2026-01-31'});

    await client.observability.health();
    expect(api.endpoint, '/healthz');

    await client.customers.list();
    expect(api.endpoint, '/api/v1/customers');
  });
}
