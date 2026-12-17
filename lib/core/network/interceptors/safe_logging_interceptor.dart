import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class SafeLoggingInterceptor extends Interceptor {
  SafeLoggingInterceptor({void Function(String message)? log})
    : _log = log ?? debugPrint;

  final void Function(String message) _log;

  static const _redacted = '[REDACTED]';
  static const _sensitiveKeys = {
    'access_token',
    'accesstoken',
    'refresh_token',
    'refreshtoken',
    'id_token',
    'idtoken',
    'authorization',
    'password',
    'passwd',
    'client_secret',
    'clientsecret',
    'secret',
    'cookie',
    'set-cookie',
    'api_key',
    'apikey',
  };

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _write('→ ${options.method} ${options.uri.path}', {
      if (options.queryParameters.isNotEmpty)
        'query': _sanitize(options.queryParameters),
      if (options.headers.isNotEmpty) 'headers': _sanitize(options.headers),
      if (options.data != null) 'body': _sanitize(options.data),
    });
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final request = response.requestOptions;
    _write(
      '← ${response.statusCode ?? '-'} ${request.method} ${request.uri.path}',
      {if (response.data != null) 'body': _sanitize(response.data)},
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final request = err.requestOptions;
    _write('✕ ${request.method} ${request.uri.path}', {
      if (err.response?.statusCode != null) 'status': err.response!.statusCode,
      if (err.response?.data != null) 'body': _sanitize(err.response!.data),
      if (err.message != null) 'error': _sanitize(err.message),
    });
    handler.next(err);
  }

  void _write(String title, Map<String, Object?> details) {
    _log('[DIO] $title ${jsonEncode(details)}');
  }

  Object? _sanitize(Object? value, {String? key, int depth = 0}) {
    if (key != null && _isSensitiveKey(key)) return _redacted;
    if (depth >= 8) return '[MAX DEPTH]';
    if (value == null || value is num || value is bool) return value;
    if (value is String) return _redactTokenStrings(value);
    if (value is Uint8List) return '[BINARY ${value.length} bytes]';
    if (value is FormData) {
      return {
        'fields': _sanitize(
          Map<String, Object?>.fromEntries(value.fields),
          depth: depth + 1,
        ),
        'fileCount': value.files.length,
      };
    }
    if (value is MultipartFile) return '[BINARY FILE]';
    if (value is Map) {
      return {
        for (final entry in value.entries)
          entry.key.toString(): _sanitize(
            entry.value,
            key: entry.key.toString(),
            depth: depth + 1,
          ),
      };
    }
    if (value is Iterable) {
      return [for (final item in value) _sanitize(item, depth: depth + 1)];
    }
    return value.runtimeType.toString();
  }

  bool _isSensitiveKey(String key) {
    final normalized = key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9_-]'), '');
    return _sensitiveKeys.contains(normalized) ||
        normalized.contains('password') ||
        normalized.contains('token') ||
        normalized.contains('secret') ||
        normalized.contains('authorization') ||
        normalized.contains('cookie') ||
        normalized.contains('apikey');
  }

  String _redactTokenStrings(String value) {
    return value.replaceAll(
      RegExp(r'\beyJ[a-zA-Z0-9_-]*\.[a-zA-Z0-9_-]+\.[a-zA-Z0-9_-]+\b'),
      _redacted,
    );
  }
}
