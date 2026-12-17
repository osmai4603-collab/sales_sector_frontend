import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sales_sector_frontend/core/network/interceptors/retry_interceptor.dart';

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
    final index = requestCount;
    requestCount++;
    final response =
        responses[index < responses.length ? index : responses.length - 1];

    if (response is DioException) {
      throw response.copyWith(requestOptions: options);
    }
    if (response is _MockResponse) {
      return ResponseBody.fromString(
        response.body,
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
  const _MockResponse(this.statusCode, [this.body = '{}']);

  final int statusCode;
  final String body;
}

DioException receiveTimeout(RequestOptions options) => DioException(
  requestOptions: options,
  type: DioExceptionType.receiveTimeout,
);

DioException connectionError(RequestOptions options) => DioException(
  requestOptions: options,
  type: DioExceptionType.connectionError,
);

void main() {
  test('does not retry POST or PATCH on receive timeout or 500', () async {
    for (final method in ['POST', 'PATCH']) {
      for (final failure in ['receiveTimeout', '500']) {
        final dio = Dio();
        final adapter = _SequenceAdapter([
          failure == 'receiveTimeout'
              ? receiveTimeout(RequestOptions(path: '/test', method: method))
              : const _MockResponse(500),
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
          dio.request<Object>('/test', options: Options(method: method)),
          throwsA(isA<DioException>()),
        );

        expect(adapter.requestCount, 1, reason: '$method $failure');
      }
    }
  });

  test('does not retry DELETE on a 5xx response', () async {
    final dio = Dio();
    final adapter = _SequenceAdapter([const _MockResponse(503)]);
    dio.httpClientAdapter = adapter;
    dio.interceptors.add(
      RetryInterceptor(dio: dio, maxRetries: 3, initialDelay: Duration.zero),
    );

    await expectLater(
      dio.request<Object>('/test', options: Options(method: 'DELETE')),
      throwsA(isA<DioException>()),
    );

    expect(adapter.requestCount, 1);
  });

  test('marks unsafe send timeout as uncertain without retrying', () async {
    final dio = Dio();
    final adapter = _SequenceAdapter([
      DioException(
        requestOptions: RequestOptions(path: '/test', method: 'POST'),
        type: DioExceptionType.sendTimeout,
      ),
    ]);
    dio.httpClientAdapter = adapter;
    dio.interceptors.add(
      RetryInterceptor(dio: dio, maxRetries: 3, initialDelay: Duration.zero),
    );

    DioException? caught;
    try {
      await dio.post<Object>('/test');
    } on DioException catch (error) {
      caught = error;
    }

    expect(caught, isNotNull);
    expect(caught!.requestOptions.extra['uncertain_result'], isTrue);
    expect(adapter.requestCount, 1);
  });

  test('GET retries 500 responses with backoff', () async {
    final dio = Dio();
    final adapter = _SequenceAdapter([
      const _MockResponse(500),
      const _MockResponse(200, '{"ok":true}'),
    ]);
    dio.httpClientAdapter = adapter;
    dio.interceptors.add(
      RetryInterceptor(dio: dio, maxRetries: 3, initialDelay: Duration.zero),
    );

    final response = await dio.get<Object>('/test');

    expect(response.statusCode, 200);
    expect(adapter.requestCount, 2);
  });

  test(
    'does not retry unsafe POST connection errors even with idempotency key',
    () async {
      final dio = Dio();
      final adapter = _SequenceAdapter([
        connectionError(RequestOptions(path: '/test', method: 'POST')),
      ]);
      dio.httpClientAdapter = adapter;
      dio.interceptors.add(
        RetryInterceptor(dio: dio, maxRetries: 3, initialDelay: Duration.zero),
      );

      DioException? caught;
      try {
        await dio.post<Object>(
          '/test',
          options: Options(headers: {'Idempotency-Key': 'fixed-key'}),
        );
      } on DioException catch (error) {
        caught = error;
      }

      expect(caught, isNotNull);
      expect(caught!.requestOptions.extra['uncertain_result'], isTrue);
      expect(adapter.requestCount, 1);
    },
  );

  test(
    'marks unsafe connection error without idempotency key as uncertain',
    () async {
      final dio = Dio();
      final adapter = _SequenceAdapter([
        connectionError(RequestOptions(path: '/test', method: 'POST')),
      ]);
      dio.httpClientAdapter = adapter;
      dio.interceptors.add(
        RetryInterceptor(dio: dio, maxRetries: 3, initialDelay: Duration.zero),
      );

      DioException? caught;
      try {
        await dio.post<Object>('/test');
      } on DioException catch (error) {
        caught = error;
      }

      expect(caught, isNotNull);
      expect(caught!.requestOptions.extra['uncertain_result'], isTrue);
      expect(adapter.requestCount, 1);
    },
  );
}
