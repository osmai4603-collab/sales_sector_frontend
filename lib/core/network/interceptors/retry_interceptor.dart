import 'dart:async';
import 'dart:math';
import 'package:dio/dio.dart';

class RetryInterceptor extends Interceptor {
  final Dio dio;
  final int maxRetries;
  final Duration initialDelay;

  static const _uncertainResultMessage =
      'The write result is uncertain. Verify the operation before retrying.';

  RetryInterceptor({
    required this.dio,
    this.maxRetries = 3,
    this.initialDelay = const Duration(milliseconds: 500),
  });

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final requestOptions = err.requestOptions;
    final retryCount = (requestOptions.extra['retry_count'] as int? ?? 0);

    if (_shouldRetry(err) && retryCount < maxRetries) {
      requestOptions.extra['retry_count'] = retryCount + 1;

      // Exponential backoff with jitter calculation
      final delayMs = (initialDelay.inMilliseconds * pow(2, retryCount))
          .toInt();
      final jitter = Random().nextInt(200);
      final totalDelay = Duration(milliseconds: delayMs + jitter);

      await Future.delayed(totalDelay);

      try {
        final response = await dio.fetch(requestOptions);
        return handler.resolve(response);
      } on DioException catch (retryErr) {
        return super.onError(retryErr, handler);
      }
    }

    if (_isUnsafeWrite(requestOptions.method) &&
        _isUncertainWriteFailure(err)) {
      requestOptions.extra['uncertain_result'] = true;
      requestOptions.extra['uncertain_result_message'] =
          _uncertainResultMessage;
    }

    return super.onError(err, handler);
  }

  bool _shouldRetry(DioException err) {
    final requestOptions = err.requestOptions;
    final isSafeMethod = _isSafeMethod(requestOptions.method);
    final isUnsafeWrite = _isUnsafeWrite(requestOptions.method);

    if (isUnsafeWrite) {
      if (err.type == DioExceptionType.connectionError) {
        return _hasIdempotencyKey(requestOptions);
      }
      return false;
    }

    if (!isSafeMethod) return false;

    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError) {
      return true;
    }

    final statusCode = err.response?.statusCode;
    if (statusCode != null) {
      return statusCode == 500 ||
          statusCode == 502 ||
          statusCode == 503 ||
          statusCode == 504;
    }
    return false;
  }

  bool _isSafeMethod(String method) =>
      const {'GET', 'HEAD', 'OPTIONS'}.contains(method.toUpperCase());

  bool _isUnsafeWrite(String method) =>
      const {'POST', 'PUT', 'PATCH', 'DELETE'}
          .contains(method.toUpperCase());

  bool _hasIdempotencyKey(RequestOptions options) {
    for (final entry in options.headers.entries) {
      if (entry.key.toLowerCase() == 'idempotency-key') {
        return entry.value is String &&
            (entry.value as String).trim().isNotEmpty;
      }
    }
    return false;
  }

  bool _isUncertainWriteFailure(DioException err) {
    if (err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout) {
      return true;
    }
    final statusCode = err.response?.statusCode;
    return statusCode != null && statusCode >= 500 && statusCode <= 599;
  }
}
