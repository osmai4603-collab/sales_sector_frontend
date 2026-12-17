// ignore_for_file: use_super_parameters

sealed class ApiError {
  const ApiError({
    this.code,
    required this.message,
    this.correlationId,
    this.statusCode,
    this.details = const <String, dynamic>{},
  });

  final Object? code;
  final String message;
  final String? correlationId;
  final int? statusCode;
  final Map<String, dynamic> details;
}

class NetworkError extends ApiError {
  const NetworkError([String message = 'Network connection failed'])
    : super(message: message);
}

class ServerError extends ApiError {
  const ServerError({
    Object? code,
    int? statusCode,
    required String message,
    String? correlationId,
    Map<String, dynamic> details = const <String, dynamic>{},
  }) : super(
         code: code ?? 'internal_error',
         message: message,
         correlationId: correlationId,
         statusCode: statusCode ?? (code is int ? code : 500),
         details: details,
       );
}

class AuthError extends ApiError {
  const AuthError([
    String message = 'Authentication required',
    String? code,
    String? correlationId,
    Map<String, dynamic> details = const <String, dynamic>{},
  ]) : super(
         code: code ?? 'unauthorized',
         message: message,
         correlationId: correlationId,
         statusCode: 401,
         details: details,
       );
}

class ValidationError extends ApiError {
  const ValidationError(
    String message, {
    String? code,
    String? correlationId,
    int statusCode = 400,
    Map<String, dynamic> details = const <String, dynamic>{},
  }) : super(
         code: code ?? 'bad_request',
         message: message,
         correlationId: correlationId,
         statusCode: statusCode,
         details: details,
       );
}

class TimeoutError extends ApiError {
  const TimeoutError({
    String message = 'Request timed out',
    String? code,
    String? correlationId,
    Map<String, dynamic> details = const <String, dynamic>{},
  }) : super(
         code: code ?? 'request_timeout',
         message: message,
         correlationId: correlationId,
         statusCode: 408,
         details: details,
       );
}

class PermissionError extends ApiError {
  const PermissionError(
    String message, {
    String? code,
    String? correlationId,
    Map<String, dynamic> details = const <String, dynamic>{},
  }) : super(
         code: code ?? 'forbidden',
         message: message,
         correlationId: correlationId,
         statusCode: 403,
         details: details,
       );
}

class ResourceError extends ApiError {
  const ResourceError(
    String message, {
    String? code,
    String? correlationId,
    Map<String, dynamic> details = const <String, dynamic>{},
  }) : super(
         code: code ?? 'not_found',
         message: message,
         correlationId: correlationId,
         statusCode: 404,
         details: details,
       );
}

class FeatureError extends ApiError {
  const FeatureError(
    String message, {
    String? code,
    String? correlationId,
    Map<String, dynamic> details = const <String, dynamic>{},
  }) : super(
         code: code,
         message: message,
         correlationId: correlationId,
         statusCode: 501,
         details: details,
       );
}

class UnknownError extends ApiError {
  final Object error;
  const UnknownError(this.error)
    : super(message: 'Unexpected error', code: 'unknown');
}

class UncertainResultError extends ApiError {
  const UncertainResultError({
    String message =
        'The write result is uncertain. Verify the operation before retrying.',
    Object? code,
    int? statusCode,
    String? correlationId,
    Map<String, dynamic> details = const <String, dynamic>{},
  }) : super(
         code: code ?? 'uncertain_result',
         message: message,
         correlationId: correlationId,
         statusCode: statusCode,
         details: details,
       );
}

class ConflictError extends ApiError {
  const ConflictError(
    String message, {
    String? code,
    String? correlationId,
    Map<String, dynamic> details = const <String, dynamic>{},
  }) : super(
         code: code ?? 'conflict',
         message: message,
         correlationId: correlationId,
         statusCode: 409,
         details: details,
       );
}

class DomainRuleError extends ApiError {
  const DomainRuleError(
    String message, {
    String? code,
    String? correlationId,
    Map<String, dynamic> details = const <String, dynamic>{},
  }) : super(
         code: code ?? 'unprocessable_entity',
         message: message,
         correlationId: correlationId,
         statusCode: 422,
         details: details,
       );
}
