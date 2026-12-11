import 'package:dio/dio.dart';
import 'package:sales_api/sales_api.dart';

class AuthInterceptor extends Interceptor {
  final TokenProvider _authDelegate;
  final List<String> unauthenticatedPaths;

  AuthInterceptor(
    this._authDelegate, {
    this.unauthenticatedPaths = const ['/auth/login', '/auth/refresh'],
  });

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final isUnauthenticated = unauthenticatedPaths.any(
      (p) => options.path.endsWith(p),
    );

    if (!isUnauthenticated) {
      final token = await _authDelegate.getAuthToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      await _authDelegate.onAuthenticationError();
    }
    handler.next(err);
  }
}
