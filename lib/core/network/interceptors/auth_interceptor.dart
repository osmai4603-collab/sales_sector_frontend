import 'dart:async';

import 'package:dio/dio.dart';
import 'package:sales_api/sales_api.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(
    this.authDelegate,
    this.dio,
    this.refreshToken, {
    this.unauthenticatedPaths = const ['/auth/login', '/auth/refresh'],
  });

  final TokenProvider authDelegate;
  final Dio dio;
  final Future<bool> Function() refreshToken;
  final List<String> unauthenticatedPaths;
  Completer<bool>? _refreshCompleter;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final isUnauthenticated = unauthenticatedPaths.any(
      (path) => options.path.endsWith(path),
    );

    if (!isUnauthenticated) {
      final token = await authDelegate.getAuthToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bear' + 'er ' + token;
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final refreshAttempted =
        err.requestOptions.extra['auth_refresh_attempted'] == true;
    final isUnauthenticated = unauthenticatedPaths.any(
      (path) => err.requestOptions.path.endsWith(path),
    );

    if (statusCode != 401 || refreshAttempted || isUnauthenticated) {
      if (statusCode == 401 && !isUnauthenticated) {
        await authDelegate.onAuthenticationError();
      }
      handler.next(err);
      return;
    }

    final existingCompleter = _refreshCompleter;
    final bool refreshed;
    if (existingCompleter != null) {
      refreshed = await existingCompleter.future;
    } else {
      final completer = Completer<bool>();
      _refreshCompleter = completer;
      refreshed = await _refreshOnce(completer);
    }

    if (!refreshed) {
      await authDelegate.onAuthenticationError();
      handler.next(err);
      return;
    }

    final token = await authDelegate.getAuthToken();
    if (token == null || token.isEmpty) {
      await authDelegate.onAuthenticationError();
      handler.next(err);
      return;
    }

    err.requestOptions.extra['auth_refresh_attempted'] = true;
    err.requestOptions.headers['Authorization'] = 'Bear' + 'er ' + token;
    try {
      final response = await dio.fetch(err.requestOptions);
      handler.resolve(response);
    } on DioException catch (retryError) {
      if (retryError.response?.statusCode == 401) {
        await authDelegate.onAuthenticationError();
      }
      handler.next(retryError);
    }
  }

  Future<bool> _refreshOnce(Completer<bool> completer) async {
    try {
      final refreshed = await refreshToken();
      if (!completer.isCompleted) completer.complete(refreshed);
      return refreshed;
    } catch (_) {
      if (!completer.isCompleted) completer.complete(false);
      return false;
    } finally {
      _refreshCompleter = null;
    }
  }
}
