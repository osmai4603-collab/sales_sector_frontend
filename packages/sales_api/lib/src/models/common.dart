import 'dart:math';

import 'json_utils.dart';

/// Optional request metadata required by the sales API.
///
/// The backend derives the tenant/company scope from the JWT, but the OpenAPI
/// contract declares `X-Tenant-ID` and `X-Company-ID` headers, so they are
/// forwarded when known. `X-Correlation-ID` is echoed back in error responses
/// and `Idempotency-Key` is mandatory for command endpoints.
class RequestContext {
  const RequestContext({
    this.tenantId,
    this.companyId,
    this.correlationId,
    this.idempotencyKey,
  });

  final String? tenantId;
  final String? companyId;
  final String? correlationId;
  final String? idempotencyKey;

  Map<String, dynamic> get headers => {
    if (tenantId != null && tenantId!.isNotEmpty) 'X-Tenant-ID': tenantId,
    if (companyId != null && companyId!.isNotEmpty) 'X-Company-ID': companyId,
    if (correlationId != null && correlationId!.isNotEmpty)
      'X-Correlation-ID': correlationId,
    if (idempotencyKey != null && idempotencyKey!.isNotEmpty)
      'Idempotency-Key': idempotencyKey,
  };

  RequestContext copyWith({
    String? tenantId,
    String? companyId,
    String? correlationId,
    String? idempotencyKey,
  }) {
    return RequestContext(
      tenantId: tenantId ?? this.tenantId,
      companyId: companyId ?? this.companyId,
      correlationId: correlationId ?? this.correlationId,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    );
  }
}

/// A page as returned by every list endpoint:
/// `{ "page": 1, "page_size": 20, "total": 42, "items": [...] }`.
class PageResult<T> {
  const PageResult({
    required this.page,
    required this.pageSize,
    required this.total,
    required this.items,
  });

  final int page;
  final int pageSize;
  final int total;
  final List<T> items;

  bool get hasMore => page * pageSize < total;

  factory PageResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) itemFromJson,
  ) {
    return PageResult<T>(
      page: intValue(json, const ['page', 'Page'], fallback: 1),
      pageSize: intValue(json, const [
        'page_size',
        'pageSize',
        'PageSize',
      ], fallback: 20),
      total: intValue(json, const ['total', 'Total']),
      items: jsonMapList(
        pick(json, const ['items', 'Items']),
      ).map(itemFromJson).toList(growable: false),
    );
  }
}

/// Unified error body documented by `docs/openapi/v1/errors-contract.md`.
class SalesApiErrorBody {
  const SalesApiErrorBody({
    required this.code,
    required this.message,
    this.correlationId,
    this.details = const {},
  });

  final String code;
  final String message;
  final String? correlationId;
  final Map<String, dynamic> details;

  factory SalesApiErrorBody.fromJson(Map<String, dynamic> json) {
    return SalesApiErrorBody(
      code: stringValue(json, const ['code', 'Code']),
      message: stringValue(json, const ['message', 'Message']),
      correlationId: optionalString(json, const [
        'correlation_id',
        'correlationId',
        'CorrelationID',
      ]),
      details:
          optionalJsonMap(pick(json, const ['details', 'Details'])) ?? const {},
    );
  }
}

/// Generates a client-side idempotency key for command endpoints.
String generateIdempotencyKey() {
  final micros = DateTime.now().microsecondsSinceEpoch;
  final salt = Random().nextInt(0x7fffffff);
  return 'sales-$micros-$salt';
}

/// Request headers for idempotent command endpoints. Always includes an
/// `Idempotency-Key`; a caller-supplied one is preserved so retries stay safe.
Map<String, dynamic> commandHeaders(RequestContext? context) {
  final headers = <String, dynamic>{...?context?.headers};
  headers.putIfAbsent('Idempotency-Key', generateIdempotencyKey);
  return headers;
}

/// Builds the standard pagination query string.
Map<String, dynamic> pageQuery({
  int page = 1,
  int pageSize = 20,
  String? status,
  String? query,
  String? customerId,
  String? orderId,
}) {
  return {
    'page': page,
    'page_size': pageSize,
    if (status != null && status.isNotEmpty) 'status': status,
    if (query != null && query.isNotEmpty) 'q': query,
    if (customerId != null && customerId.isNotEmpty) 'customer_id': customerId,
    if (orderId != null && orderId.isNotEmpty) 'order_id': orderId,
  };
}
