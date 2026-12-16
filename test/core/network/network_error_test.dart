import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sales_api/sales_api.dart';
import 'package:sales_sector_frontend/core/network/network.dart';
import 'package:sales_sector_frontend/core/network/network_config.dart';
import 'package:sales_sector_frontend/core/themes/design_tokens.dart';
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';
import 'package:sales_sector_frontend/core/widgets/sales_notice_banner.dart';
import 'package:sales_sector_frontend/ui/widgets/global_error_controller.dart';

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

class _RejectRequestInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    handler.reject(
      DioException(
        requestOptions: options,
        response: Response<dynamic>(
          requestOptions: options,
          statusCode: 403,
          data: {
            'code': 'segregation_of_duties',
            'message': 'Duty conflict',
            'correlation_id': 'corr-403',
          },
        ),
        type: DioExceptionType.badResponse,
      ),
    );
  }
}

void main() {
  late SalesNetworkApi network;

  setUp(() {
    network = SalesNetworkApi(
      const NetworkConfig(baseUrl: 'https://api.example.com'),
      authDelegate: _FakeTokenProvider(),
    );
  });

  DioException httpError(int status, Map<String, dynamic> body) {
    return DioException(
      requestOptions: RequestOptions(path: '/test'),
      response: Response<dynamic>(
        requestOptions: RequestOptions(path: '/test'),
        statusCode: status,
        statusMessage: 'HTTP $status',
        data: body,
        headers: Headers.fromMap({
          'x-correlation-id': ['corr-header'],
        }),
      ),
      type: DioExceptionType.badResponse,
    );
  }

  test('maps 400 to validation error and extracts contract fields', () {
    final error = network.mapDioError(
      httpError(400, {
        'code': 'bad_request',
        'message': 'Invalid payload',
        'correlation_id': 'corr-400',
      }),
    );

    expect(error, isA<ValidationError>());
    expect(error.code, 'bad_request');
    expect(error.message, 'Invalid payload');
    expect(error.correlationId, 'corr-400');
    expect(error.statusCode, 400);
  });

  test('maps 403 permission and distinguishes SoD codes', () {
    final error = network.mapDioError(
      httpError(403, {
        'code': 'segregation_of_duties',
        'message': 'Duty conflict',
        'correlation_id': 'corr-403',
      }),
    );

    expect(error, isA<PermissionError>());
    expect(error.code, 'segregation_of_duties');
    expect(error.correlationId, 'corr-403');
  });

  test('maps 409 to conflict error', () {
    final error = network.mapDioError(
      httpError(409, {'code': 'conflict', 'message': 'State changed'}),
    );

    expect(error, isA<ConflictError>());
    expect(error.code, 'conflict');
    expect(error.correlationId, 'corr-header');
  });

  test('maps 422 to domain rule error', () {
    final error = network.mapDioError(
      httpError(422, {
        'code': 'credit_blocked',
        'message': 'Credit blocked',
        'details': {'available': 0},
      }),
    );

    expect(error, isA<DomainRuleError>());
    expect(error.code, 'credit_blocked');
    expect(error.details['available'], 0);
  });

  test('maps 401, 404 and 500 contract errors', () {
    final unauthorized = network.mapDioError(
      httpError(401, {'code': 'unauthorized', 'message': 'Login required'}),
    );
    final missing = network.mapDioError(
      httpError(404, {'code': 'not_found', 'message': 'Missing'}),
    );
    final server = network.mapDioError(
      httpError(500, {'code': 'internal_error', 'message': 'Unexpected'}),
    );

    expect(unauthorized, isA<AuthError>());
    expect(missing, isA<ResourceError>());
    expect(server, isA<ServerError>());
    expect(server.code, 'internal_error');
  });

  test('extracts correlation ID from X-Correlation-ID without body field', () {
    final error = network.mapDioError(
      httpError(500, {'code': 'internal_error', 'message': 'Unexpected'}),
    );

    expect(error.correlationId, 'corr-header');
  });

  test('maps uncertain write results to an explicit verification error', () {
    final requestOptions = RequestOptions(
      path: '/payments',
      method: 'POST',
      extra: {
        'uncertain_result': true,
        'uncertain_result_message':
            'The write result is uncertain. Verify the operation before retrying.',
      },
    );
    final error = network.mapDioError(
      DioException(
        requestOptions: requestOptions,
        response: Response<dynamic>(
          requestOptions: requestOptions,
          statusCode: 500,
          data: {'message': 'Unexpected'},
        ),
        type: DioExceptionType.badResponse,
      ),
    );

    expect(error, isA<UncertainResultError>());
    expect(error.code, 'uncertain_result');
    expect(error.details['uncertain_result'], isTrue);
    expect(error.details['method'], 'POST');
    expect(error.details['requires_verification'], isTrue);
  });

  test('publishes code and correlation ID through GlobalErrorController', () {
    final controller = GlobalErrorController();
    controller.show(
      const GlobalErrorData(
        status: 403,
        code: 'segregation_of_duties',
        message: 'Duty conflict',
        correlationId: 'corr-403',
      ),
    );

    expect(controller.error?.code, 'segregation_of_duties');
    expect(controller.error?.correlationId, 'corr-403');
  });

  test('publishes a mapped Dio error through the network callback', () async {
    GlobalErrorData? published;
    final connectedNetwork = SalesNetworkApi(
      const NetworkConfig(baseUrl: 'https://api.example.com'),
      authDelegate: _FakeTokenProvider(),
      onError: (error) {
        published = GlobalErrorData(
          status: error.statusCode ?? 0,
          code: error.code?.toString(),
          message: error.message,
          correlationId: error.correlationId,
        );
      },
      customInterceptors: [_RejectRequestInterceptor()],
    );

    final result = await connectedNetwork.get<Map<String, dynamic>>(
      endpoint: '/restricted',
      fromJson: (json) => json,
    );

    expect(result, isA<ApiFailure<Map<String, dynamic>>>());
    expect(published?.status, 403);
    expect(published?.code, 'segregation_of_duties');
    expect(published?.correlationId, 'corr-403');
  });

  testWidgets('SalesNoticeBanner renders error code and correlation ID', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: const SalesCoreTheme().light,
        home: const Scaffold(
          body: SalesNoticeBanner(
            message: 'Server failed',
            tone: SalesStatusTone.danger,
            errorCode: 'internal_error',
            correlationId: 'corr-500',
          ),
        ),
      ),
    );

    expect(find.text('internal_error'), findsOneWidget);
    expect(find.text('corr-500'), findsOneWidget);
  });
}
