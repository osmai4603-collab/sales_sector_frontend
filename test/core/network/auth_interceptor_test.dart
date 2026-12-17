import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sales_api/sales_api.dart';
import 'package:sales_sector_frontend/core/network/interceptors/auth_interceptor.dart';

class _TokenProvider implements TokenProvider {
  String? token;
  int authErrors = 0;

  @override
  Future<void> clearToken() async {
    token = null;
  }

  @override
  Future<String?> getAuthToken() async => token;

  @override
  Future<void> onAuthenticationError() async {
    authErrors++;
  }

  @override
  Future<void> saveToken(String token) async {
    this.token = token;
  }
}

class _AuthAdapter implements HttpClientAdapter {
  _AuthAdapter(this.statusCode);

  final int statusCode;
  final List<String?> authorizationHeaders = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    authorizationHeaders.add(options.headers['Authorization'] as String?);
    if (statusCode >= 400) {
      return ResponseBody.fromString(
        '{}',
        statusCode,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString(
      '{}',
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('adds Bearer Authorization and excludes login route', () async {
    final provider = _TokenProvider()..token = 'access-token';
    final dio = Dio();
    final adapter = _AuthAdapter(200);
    dio.httpClientAdapter = adapter;
    dio.interceptors.add(AuthInterceptor(provider, dio, () async => false));

    await dio.get<Object>('/api/v1/customers');
    await dio.post<Object>('/auth/login');

    expect(adapter.authorizationHeaders[0], 'Bearer access-token');
    expect(adapter.authorizationHeaders[1], isNull);
  });

  test(
    'refreshes once and retries 401 with the refreshed Bearer token',
    () async {
      final provider = _TokenProvider()..token = 'expired-token';
      final dio = Dio();
      final adapter = _SequenceAuthAdapter();
      dio.httpClientAdapter = adapter;
      dio.interceptors.add(
        AuthInterceptor(provider, dio, () async {
          await provider.saveToken('fresh-token');
          return true;
        }),
      );

      final response = await dio.get<Object>('/api/v1/customers');

      expect(response.statusCode, 200);
      expect(adapter.authorizationHeaders, [
        'Bearer expired-token',
        'Bearer fresh-token',
      ]);
      expect(provider.authErrors, 0);
    },
  );

  test('clears authentication after a failed refresh', () async {
    final provider = _TokenProvider()..token = 'expired-token';
    final dio = Dio();
    final adapter = _AuthAdapter(401);
    dio.httpClientAdapter = adapter;
    dio.interceptors.add(AuthInterceptor(provider, dio, () async => false));

    await expectLater(
      dio.get<Object>('/api/v1/customers'),
      throwsA(isA<DioException>()),
    );

    expect(provider.authErrors, 1);
  });
}

class _SequenceAuthAdapter implements HttpClientAdapter {
  final List<String?> authorizationHeaders = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final authorization = options.headers['Authorization'] as String?;
    authorizationHeaders.add(authorization);
    final statusCode = authorizationHeaders.length == 1 ? 401 : 200;
    return ResponseBody.fromString(
      '{}',
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
