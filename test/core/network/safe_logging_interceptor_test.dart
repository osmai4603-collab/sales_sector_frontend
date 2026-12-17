import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sales_sector_frontend/core/network/interceptors/safe_logging_interceptor.dart';

class _JsonAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      jsonEncode({'message': 'ok', 'access_token': 'response-secret'}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('logs request and response while redacting credentials', () async {
    final messages = <String>[];
    final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
    dio.httpClientAdapter = _JsonAdapter();
    dio.interceptors.add(SafeLoggingInterceptor(log: messages.add));

    await dio.post<Map<String, dynamic>>(
      '/login',
      data: {'username': 'sales-user', 'password': 'request-secret'},
      options: Options(headers: {'Authorization': 'Bearer header-secret'}),
    );

    expect(messages, hasLength(2));
    expect(messages.first, contains('POST /login'));
    expect(messages.first, contains('sales-user'));
    expect(messages.first, isNot(contains('request-secret')));
    expect(messages.first, isNot(contains('header-secret')));
    expect(messages.last, contains('200 POST /login'));
    expect(messages.last, contains('"message":"ok"'));
    expect(messages.last, isNot(contains('response-secret')));
    expect(messages.last, contains('[REDACTED]'));
    dio.close();
  });
}
