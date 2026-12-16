import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:sales_api/sales_api.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/retry_interceptor.dart';
import 'network_config.dart';
import 'session_controller.dart';
import 'token_storage_provider.dart';

enum ContentType {
  applicationJson('application/json');

  final String value;
  const ContentType(this.value);
}

enum AcceptType {
  applicationJson('application/json');

  final String value;
  const AcceptType(this.value);
}

final class SalesNetworkApi implements NetworkAPI {
  late final Dio _dio;
  late final NetworkConfig _config;
  final TokenProvider _authDelegate;
  final SessionController? _sessionController;
  final void Function(ApiError error)? onError;
  final Future<bool> Function()? refreshHandler;

  SalesNetworkApi(
    this._config, {
    required this._authDelegate,
    this._sessionController,
    this.onError,
    this.refreshHandler,
    List<Interceptor>? customInterceptors,
  }) {
    _dio = Dio(
      BaseOptions(
        baseUrl: _config.baseUrl,
        connectTimeout: _config.connectTimeout,
        receiveTimeout: _config.receiveTimeout,
        headers: {
          'Content-Type': ContentType.applicationJson.value,
          'Accept': AcceptType.applicationJson.value,
          ...?_config.defaultHeaders,
        },
      ),
    );

    _dio.interceptors.add(
      AuthInterceptor(
        _authDelegate,
        _dio,
        () async => await refreshHandler?.call() ?? false,
        unauthenticatedPaths: _config.unauthenticatedPaths,
      ),
    );
    _dio.interceptors.add(
      RetryInterceptor(dio: _dio, maxRetries: _config.maxRetries),
    );

    if (customInterceptors != null) {
      _dio.interceptors.addAll(customInterceptors);
    }

    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          request: false,
          requestHeader: false,
          requestBody: false,
          responseHeader: false,
          responseBody: false,
          error: false,
          logPrint: (_) {},
        ),
      );
    }
  }

  @override
  Future<ApiResult<void>> delete({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    data,
  }) async {
    try {
      await _dio.delete(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
      return const ApiSuccess(null);
    } on DioException catch (e) {
      return ApiFailure(_mapAndPublish(e));
    } catch (e) {
      return ApiFailure(_publishUnknown(e));
    }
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
  }) async {
    try {
      final file = await MultipartFile.fromFile(filePath, filename: fileName);
      final formData = FormData.fromMap({...?fields, fieldName: file});
      final response = await _dio.post<Map<String, dynamic>>(
        endpoint,
        data: formData,
        queryParameters: queryParameters,
        options: Options(
          contentType: Headers.multipartFormDataContentType,
          headers: headers,
        ),
        onSendProgress: onProgress == null
            ? null
            : (sent, total) {
                if (total > 0) onProgress(sent / total);
              },
      );
      return ApiSuccess(_responseMap(response.data));
    } on DioException catch (e) {
      return ApiFailure(_mapAndPublish(e));
    } catch (e) {
      return ApiFailure(_publishUnknown(e));
    }
  }

  @override
  Future<ApiResult<Uint8List>> downloadFile({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final response = await _dio.get<List<int>>(
        endpoint,
        queryParameters: queryParameters,
        options: Options(responseType: ResponseType.bytes, headers: headers),
      );
      return ApiSuccess(Uint8List.fromList(response.data ?? const <int>[]));
    } on DioException catch (e) {
      return ApiFailure(_mapAndPublish(e));
    } catch (e) {
      return ApiFailure(_publishUnknown(e));
    }
  }

  @override
  Future<ApiResult<T>> get<T>({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
      return ApiSuccess(fromJson(_responseMap(response.data)));
    } on DioException catch (e) {
      return ApiFailure(_mapAndPublish(e));
    } catch (e) {
      return ApiFailure(_publishUnknown(e));
    }
  }

  @override
  Future<ApiResult<String>> getText({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final response = await _dio.get<String>(
        endpoint,
        queryParameters: queryParameters,
        options: Options(responseType: ResponseType.plain, headers: headers),
      );
      return ApiSuccess(response.data ?? '');
    } on DioException catch (e) {
      return ApiFailure(_mapAndPublish(e));
    } catch (e) {
      return ApiFailure(_publishUnknown(e));
    }
  }

  @override
  Future<ApiResult<List<T>>> getList<T>({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
      final data = response.data;
      if (data == null) {
        return ApiSuccess(<T>[]);
      }

      // `response.data` is dynamic, so passing `fromJson` straight to `map`
      // resolves the call at runtime, where `List.map` demands a
      // `(dynamic) => dynamic` and rejects a `(Map<String, dynamic>) => T`.
      // Wrapping it in a closure keeps the call statically typed, and lets each
      // element be normalised to a string-keyed map first.
      final List<dynamic> items = data is List ? data : [data];

      return ApiSuccess(
        items
            .map((item) => fromJson(Map<String, dynamic>.from(item as Map)))
            .toList(growable: false),
      );
    } on DioException catch (e) {
      return ApiFailure(_mapAndPublish(e));
    } catch (e) {
      return ApiFailure(_publishUnknown(e));
    }
  }

  @override
  Future<ApiResult<T>> patch<T>({
    required String endpoint,
    data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    try {
      final response = await _dio.patch(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
      return ApiSuccess(fromJson(_responseMap(response.data)));
    } on DioException catch (e) {
      return ApiFailure(_mapAndPublish(e));
    } catch (e) {
      return ApiFailure(_publishUnknown(e));
    }
  }

  @override
  Future<ApiResult<T>> post<T>({
    required String endpoint,
    data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    void Function(int sent, int total)? onSendProgress,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    try {
      final response = await _dio.post(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers),
        onSendProgress: onSendProgress,
      );
      return ApiSuccess(fromJson(_responseMap(response.data)));
    } on DioException catch (e) {
      return ApiFailure(_mapAndPublish(e));
    } catch (e) {
      return ApiFailure(_publishUnknown(e));
    }
  }

  @override
  Future<ApiResult<T>> put<T>({
    required String endpoint,
    data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    try {
      final response = await _dio.put(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
      return ApiSuccess(fromJson(_responseMap(response.data)));
    } on DioException catch (e) {
      return ApiFailure(_mapAndPublish(e));
    } catch (e) {
      return ApiFailure(_publishUnknown(e));
    }
  }

  @override
  Future<ApiResult<T>> head<T>({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required T Function(dynamic) fromJson,
  }) async {
    try {
      final response = await _dio.head(
        endpoint,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
      return ApiSuccess(fromJson(response.data));
    } on DioException catch (e) {
      return ApiFailure(_mapAndPublish(e));
    } catch (e) {
      return ApiFailure(_publishUnknown(e));
    }
  }

  ApiError _mapAndPublish(DioException exception) {
    final error = mapDioError(exception);
    if (error is NetworkError ||
        error is TimeoutError ||
        error is UncertainResultError ||
        error is AuthError ||
        error is PermissionError ||
        error is ServerError ||
        error is UnknownError) {
      onError?.call(error);
    }
    return error;
  }

  ApiError _publishUnknown(Object exception) {
    final error = UnknownError(exception);
    onError?.call(error);
    return error;
  }

  ApiError mapDioError(DioException error) {
    if (error.requestOptions.extra['uncertain_result'] == true) {
      final payload = _responsePayload(error.response);
      final details = Map<String, dynamic>.from(_details(payload))
        ..['uncertain_result'] = true
        ..['method'] = error.requestOptions.method.toUpperCase()
        ..['requires_verification'] = true;
      final message =
          error.requestOptions.extra['uncertain_result_message'] as String? ??
          'The write result is uncertain. Verify the operation before retrying.';

      return UncertainResultError(
        message: message,
        code: 'uncertain_result',
        statusCode: error.response?.statusCode,
        correlationId: _correlationId(error.response),
        details: details,
      );
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      final payload = _responsePayload(error.response);
      return TimeoutError(
        message: _message(payload, 'Request timed out'),
        code: _code(payload) ?? 'request_timeout',
        correlationId: _correlationId(error.response),
        details: _details(payload),
      );
    }
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.unknown) {
      return const NetworkError();
    }
    if (error.response != null) {
      final statusCode = error.response!.statusCode ?? 500;
      final response = error.response!;
      final payload = _responsePayload(response);
      final code = _code(payload);
      final correlationId = _correlationId(response);
      final details = _details(payload);
      final message = _message(payload, _statusMessage(statusCode));
      if (statusCode == 401) {
        return AuthError(message, code, correlationId, details);
      }
      if (statusCode == 302) {
        return const ValidationError(
          "Login successful, it'll redirect to login page to perform the autologin",
        );
      }
      if (statusCode == 403) {
        return PermissionError(
          message,
          code: code ?? 'forbidden',
          correlationId: correlationId,
          details: details,
        );
      }
      if (statusCode == 404) {
        return ResourceError(
          message,
          code: code ?? 'not_found',
          correlationId: correlationId,
          details: details,
        );
      }
      if (statusCode == 501) {
        return FeatureError(
          message,
          code: code ?? 'feature_disabled',
          correlationId: correlationId,
          details: details,
        );
      }
      if (statusCode == 400) {
        return ValidationError(
          message,
          code: code ?? 'bad_request',
          correlationId: correlationId,
          statusCode: statusCode,
          details: details,
        );
      }
      if (statusCode == 409) {
        return ConflictError(
          message,
          code: code ?? 'conflict',
          correlationId: correlationId,
          details: details,
        );
      }
      if (statusCode == 422) {
        return DomainRuleError(
          message,
          code: code ?? 'unprocessable_entity',
          correlationId: correlationId,
          details: details,
        );
      }
      return ServerError(
        statusCode: statusCode,
        code:
            code ??
            (statusCode == 503
                ? 'service_unavailable'
                : statusCode == 504
                ? 'gateway_timeout'
                : 'internal_error'),
        message: message,
        correlationId: correlationId,
        details: details,
      );
    }
    return UnknownError(error);
  }

  static Map<String, dynamic> _responsePayload(Response? response) {
    final data = response?.data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return const <String, dynamic>{};
  }

  static String? _code(Map<String, dynamic> payload) {
    final value = payload['code'];
    return value is String && value.trim().isNotEmpty ? value.trim() : null;
  }

  static String _message(Map<String, dynamic> payload, String fallback) {
    final value = payload['message'];
    return value is String && value.trim().isNotEmpty ? value.trim() : fallback;
  }

  static Map<String, dynamic> _details(Map<String, dynamic> payload) {
    final value = payload['details'];
    if (value is Map) return Map<String, dynamic>.from(value);
    return const <String, dynamic>{};
  }

  static String? _correlationId(Response? response) {
    final payload = _responsePayload(response);
    final bodyValue = payload['correlation_id'];
    if (bodyValue is String && bodyValue.trim().isNotEmpty) {
      return bodyValue.trim();
    }
    final headerValue = response?.headers.value('x-correlation-id');
    return headerValue != null && headerValue.trim().isNotEmpty
        ? headerValue.trim()
        : null;
  }

  static String _statusMessage(int statusCode) {
    return switch (statusCode) {
      400 => 'Bad Request',
      401 => 'Authentication required',
      403 => 'You do not have permission',
      404 => 'Resource not found',
      408 => 'Request timed out',
      409 => 'The request conflicts with the current state',
      422 => 'The request violates a domain rule',
      500 => 'Internal server error',
      501 => 'Feature is disabled',
      503 => 'Service unavailable',
      504 => 'Gateway timed out',
      _ => 'Request failed',
    };
  }

  static Map<String, dynamic> _responseMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    // Successful commands that return no body still use the typed parsing API.
    if (data == null) return const <String, dynamic>{};
    throw const FormatException('Expected a JSON object response');
  }

  @override
  Future<void> onLogin(UserAuth token) async {
    if (token.accessToken.isNotEmpty) {
      if (_authDelegate is TokenStorageProvider) {
        await _authDelegate.saveAuthTokens(
          accessToken: token.accessToken,
          refreshToken: token.refreshToken,
          idToken: token.idToken,
          expiresAt: DateTime.now().add(Duration(seconds: token.expiresIn)),
        );
      } else {
        await _authDelegate.saveToken(token.accessToken);
      }
      _sessionController?.emit(SessionEvent.restored);
    }
  }

  @override
  Future<void> onLogout() async {
    final hasToken = (await _authDelegate.getAuthToken()) != null;
    await _authDelegate.clearToken();
    if (hasToken) {
      _sessionController?.emit(SessionEvent.loggedOut);
    }
  }

  @override
  Future<void> onRefreshToken(UserAuth token) async {
    if (token.accessToken.isNotEmpty) {
      if (_authDelegate is TokenStorageProvider) {
        final provider = _authDelegate;
        final existingRefresh = await provider.getRefreshToken();
        final existingId = await provider.getIdToken();
        await provider.saveAuthTokens(
          accessToken: token.accessToken,
          refreshToken: token.refreshToken.isNotEmpty
              ? token.refreshToken
              : existingRefresh ?? '',
          idToken: token.idToken.isNotEmpty ? token.idToken : existingId ?? '',
          expiresAt: DateTime.now().add(Duration(seconds: token.expiresIn)),
        );
      } else {
        await _authDelegate.saveToken(token.accessToken);
      }
    }
  }
}
