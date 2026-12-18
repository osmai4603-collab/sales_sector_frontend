import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sales_api/sales_api.dart';
import 'package:sales_sector_frontend/application/core/application_core.dart';
import 'package:sales_sector_frontend/application/features/customers/customers_controller.dart';
import 'package:sales_sector_frontend/core/network/interceptors/retry_interceptor.dart';
import 'package:sales_sector_frontend/core/network/network.dart';
import 'package:sales_sector_frontend/core/network/network_config.dart';
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';
import 'package:sales_sector_frontend/repositories/customers_repository.dart';
import 'package:sales_sector_frontend/ui/screens/payments/payment_form_card.dart';

class _SequenceAdapter implements HttpClientAdapter {
  _SequenceAdapter(this.responses);

  final List<Object> responses;
  int requestCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final index = requestCount++;
    final response =
        responses[index < responses.length ? index : responses.length - 1];
    if (response is DioException) {
      throw response.copyWith(requestOptions: options);
    }
    if (response is _MockResponse) {
      return ResponseBody.fromString(
        '{}',
        response.statusCode,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    throw ArgumentError.value(response, 'response');
  }

  @override
  void close({bool force = false}) {}
}

class _MockResponse {
  const _MockResponse(this.statusCode);

  final int statusCode;
}

class _FakeTokenProvider implements TokenProvider {
  @override
  Future<void> clearToken() async {}

  @override
  Future<String?> getAuthToken() async => null;

  @override
  Future<void> onAuthenticationError() async {}

  @override
  Future<void> saveToken(String token) async {}
}

class _TestCubit extends BaseCubit<int> {
  _TestCubit() : super(0);
}

DioException _timeout(RequestOptions options) => DioException(
  requestOptions: options,
  type: DioExceptionType.receiveTimeout,
);

DioException _connectionError(RequestOptions options) => DioException(
  requestOptions: options,
  type: DioExceptionType.connectionError,
);

void main() {
  test(
    'POST write failures do not retry receiveTimeout, connectionError, or 503',
    () async {
      for (final failure in ['receiveTimeout', 'connectionError', '503']) {
        final dio = Dio();
        final adapter = _SequenceAdapter([
          switch (failure) {
            'receiveTimeout' => _timeout(
              RequestOptions(path: '/payments', method: 'POST'),
            ),
            'connectionError' => _connectionError(
              RequestOptions(path: '/payments', method: 'POST'),
            ),
            _ => const _MockResponse(503),
          },
        ]);
        dio.httpClientAdapter = adapter;
        dio.interceptors.add(
          RetryInterceptor(
            dio: dio,
            maxRetries: 3,
            initialDelay: Duration.zero,
          ),
        );

        await expectLater(
          dio.post<Object>(
            '/payments',
            options: Options(headers: {'Idempotency-Key': 'fixed-payment-key'}),
          ),
          throwsA(isA<DioException>()),
        );
        expect(
          adapter.requestCount,
          1,
          reason: '$failure must not duplicate a POST',
        );
      }
    },
  );

  test(
    'timeout, connection and uncertain-write errors expose verification messages',
    () {
      final network = SalesNetworkApi(
        const NetworkConfig(baseUrl: 'https://api.example.com'),
        authDelegate: _FakeTokenProvider(),
      );

      final timeoutOptions = RequestOptions(path: '/payments', method: 'POST');
      final timeout = network.mapDioError(_timeout(timeoutOptions));
      expect(timeout, isA<TimeoutError>());

      final connection = network.mapDioError(_connectionError(timeoutOptions));
      expect(connection, isA<NetworkError>());

      final uncertainOptions = RequestOptions(
        path: '/payments',
        method: 'POST',
        extra: {
          'uncertain_result': true,
          'uncertain_result_message':
              'The write result is uncertain. Verify the operation before retrying.',
        },
      );
      final uncertain = network.mapDioError(
        DioException(
          requestOptions: uncertainOptions,
          response: Response<dynamic>(
            requestOptions: uncertainOptions,
            statusCode: 503,
            data: {'message': 'Service unavailable'},
          ),
          type: DioExceptionType.badResponse,
        ),
      );
      expect(uncertain, isA<UncertainResultError>());
      expect(uncertain.details['requires_verification'], isTrue);
    },
  );

  testWidgets('double-tap payment guard sends only one request', (
    tester,
  ) async {
    var submitCount = 0;
    final completer = Completer<String?>();
    final customersController = CustomersController(
      repository: _SingleCustomerRepository(),
    );
    await customersController.load();

    await tester.pumpWidget(
      MaterialApp(
        theme: const SalesCoreTheme().light,
        home: Scaffold(
          body: PaymentFormCard(
            customersController: customersController,
            onSubmit: (type, customer, amount, key) {
              submitCount++;
              return completer.future;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('payment-customer-select')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Test customer').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('payment-amount')),
      '250.50',
    );
    await tester.tap(find.byKey(const ValueKey('payment-submit')));
    await tester.tap(find.byKey(const ValueKey('payment-submit')));
    await tester.pump();

    expect(submitCount, 0);
    await tester.pump(const Duration(milliseconds: 300));
    expect(submitCount, 1);

    completer.complete(null);
    await tester.pumpAndSettle();
    await customersController.close();
  });

  test('runCommand prevents duplicate approval with the same key', () async {
    final cubit = _TestCubit();
    final completer = Completer<ApiResult<String>>();

    final first = cubit.runCommand<String>(() => completer.future);
    final duplicate = cubit.runCommand<String>(
      () async => ApiResult<String>.success('duplicate'),
    );

    expect(await duplicate, isNull);
    completer.complete(ApiResult<String>.success('approved'));
    expect((await first)?.data, 'approved');
    await cubit.close();
  });
}

class _SingleCustomerRepository implements CustomersRepository {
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
      total: 1,
      items: [
        CustomerProfile(
          id: '123e4567-e89b-12d3-a456-426614174000',
          tenantId: 'tenant-1',
          companyId: 'company-1',
          customerCode: 'C-001',
          customerRef: 'REF-001',
          name: 'Test customer',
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
