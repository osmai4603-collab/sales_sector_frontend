import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sales_api/sales_api.dart';
import 'package:sales_sector_frontend/repositories/repositories.dart';

class _IntegrationNetworkApi implements NetworkAPI {
  final List<String> calls = [];

  Map<String, dynamic> get _sample => {
    'id': '11111111-1111-1111-1111-111111111111',
    'customer_id': '22222222-2222-2222-2222-222222222222',
    'customer_code': 'C-001',
    'customer_ref': 'ACME',
    'name': 'Acme',
    'default_currency': 'USD',
    'currency': 'USD',
    'status': 'active',
    'items': const <Map<String, dynamic>>[],
    'lines': const <Map<String, dynamic>>[],
    'approvals': const <Map<String, dynamic>>[],
    'access_token': 'access',
    'refresh_token': 'refresh',
    'token_type': 'Bearer',
    'expires_in': 3600,
    'user': {
      'id': 'u1',
      'full_name': 'Test User',
      'username': 'test',
      'email': 'test@example.com',
    },
  };

  @override
  Future<ApiResult<T>> get<T>({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    calls.add('GET $endpoint');
    return ApiSuccess(fromJson(_sample));
  }

  @override
  Future<ApiResult<List<T>>> getList<T>({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    calls.add('GET $endpoint');
    return ApiSuccess([fromJson(_sample)]);
  }

  @override
  Future<ApiResult<String>> getText({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    calls.add('GET $endpoint');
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
    calls.add('POST $endpoint');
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
    calls.add('PUT $endpoint');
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
    calls.add('PATCH $endpoint');
    return ApiSuccess(fromJson(_sample));
  }

  @override
  Future<ApiResult<void>> delete({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    dynamic data,
  }) async {
    calls.add('DELETE $endpoint');
    return const ApiSuccess(null);
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> uploadFile({
    required String endpoint,
    required String filePath,
    required String fileName,
    String fieldName = 'file',
    Map<String, dynamic>? fields,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    void Function(double progress)? onProgress,
  }) async => const ApiSuccess({});

  @override
  Future<ApiResult<Uint8List>> downloadFile({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async => ApiSuccess(Uint8List(0));

  @override
  Future<ApiResult<T>> head<T>({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required T Function(dynamic) fromJson,
  }) async => ApiSuccess(fromJson(_sample));

  @override
  Future<void> onLogin(UserAuth token) async {}

  @override
  Future<void> onLogout() async {}

  @override
  Future<void> onRefreshToken(UserAuth token) async {}
}

void main() {
  test('all 12 repositories integrate with their sales_api facade', () async {
    final network = _IntegrationNetworkApi();
    final client = SalesClient(network);
    await client.init();

    expect(
      (await AuthRepositoryImpl(client).login('test', 'password')).isSuccess,
      isTrue,
    );
    expect(
      (await CustomersRepositoryImpl(client.customers).list()).isSuccess,
      isTrue,
    );
    expect(
      (await CatalogRepositoryImpl(client.catalog).listProducts()).isSuccess,
      isTrue,
    );
    expect(
      (await PricingRepositoryImpl(
        client.pricing,
      ).quote(const PricingRequest(currency: 'USD', lines: []))).isSuccess,
      isTrue,
    );
    expect(
      (await QuotationsRepositoryImpl(client.quotations).list()).isSuccess,
      isTrue,
    );
    expect(
      (await OrdersRepositoryImpl(client.orders).list()).isSuccess,
      isTrue,
    );
    expect(
      (await FulfillmentRepositoryImpl(client.fulfillment).list()).isSuccess,
      isTrue,
    );
    expect(
      (await InvoicingRepositoryImpl(client.invoicing).list()).isSuccess,
      isTrue,
    );
    expect(
      (await PaymentsRepositoryImpl(client.payments).list()).isSuccess,
      isTrue,
    );
    expect(
      (await ReturnsRepositoryImpl(client.returns).list()).isSuccess,
      isTrue,
    );
    expect(
      (await ReportsRepositoryImpl(client.reports).salesSummary(
        from: DateTime.utc(2026, 1, 1),
        to: DateTime.utc(2026, 1, 31),
      )).isSuccess,
      isTrue,
    );
    expect(
      (await ObservabilityRepositoryImpl(
        client.observability,
      ).health()).isSuccess,
      isTrue,
    );

    expect(network.calls, contains('POST /api/v1/auth/login'));
    expect(network.calls, contains('GET /api/v1/customers'));
    expect(network.calls, contains('GET /api/v1/products'));
    expect(network.calls, contains('POST /api/v1/pricing/quotes'));
    expect(network.calls, contains('GET /api/v1/quotations'));
    expect(network.calls, contains('GET /api/v1/orders'));
    expect(network.calls, contains('GET /api/v1/deliveries'));
    expect(network.calls, contains('GET /api/v1/invoices'));
    expect(network.calls, contains('GET /api/v1/payments'));
    expect(network.calls, contains('GET /api/v1/returns'));
    expect(network.calls, contains('GET /api/v1/reports/sales-summary'));
    expect(network.calls, contains('GET /healthz'));
  });
}
