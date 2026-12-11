import '../models/models.dart';
import '../network/network_api.dart';
import '../network/network_result.dart';
import 'api_paths.dart';

/// Payments module: payments, allocations, advances and refunds.
class PaymentsApi {
  const PaymentsApi(this._api);

  final NetworkAPI _api;

  Future<ApiResult<PageResult<Payment>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  }) {
    return _api.get<PageResult<Payment>>(
      endpoint: SalesApiPaths.payments,
      queryParameters: pageQuery(
        page: page,
        pageSize: pageSize,
        status: status,
      ),
      headers: context?.headers,
      fromJson: (json) => PageResult.fromJson(json, Payment.fromJson),
    );
  }

  Future<ApiResult<Payment>> get(String id, {RequestContext? context}) {
    return _api.get<Payment>(
      endpoint: SalesApiPaths.payment(id),
      headers: context?.headers,
      fromJson: Payment.fromJson,
    );
  }

  Future<ApiResult<Payment>> record(
    Payment request, {
    RequestContext? context,
  }) {
    final headers = commandHeaders(context);
    final body = request.toJson();
    if ((body['idempotency_key'] as String?)?.isEmpty ?? true) {
      body['idempotency_key'] = headers['Idempotency-Key'];
    }
    return _api.post<Payment>(
      endpoint: SalesApiPaths.payments,
      data: body,
      headers: headers,
      fromJson: Payment.fromJson,
    );
  }

  Future<ApiResult<Payment>> allocate(
    String paymentId,
    AllocatePaymentRequest request, {
    RequestContext? context,
  }) {
    return _api.post<Payment>(
      endpoint: SalesApiPaths.allocatePayment(paymentId),
      data: request.toJson(),
      headers: commandHeaders(context),
      fromJson: Payment.fromJson,
    );
  }

  Future<ApiResult<Payment>> recordAdvance(
    Payment request, {
    RequestContext? context,
  }) {
    final headers = commandHeaders(context);
    final body = request.toJson();
    if ((body['idempotency_key'] as String?)?.isEmpty ?? true) {
      body['idempotency_key'] = headers['Idempotency-Key'];
    }
    return _api.post<Payment>(
      endpoint: SalesApiPaths.advances,
      data: body,
      headers: headers,
      fromJson: Payment.fromJson,
    );
  }

  Future<ApiResult<Refund>> recordRefund(
    Refund request, {
    RequestContext? context,
  }) {
    return _api.post<Refund>(
      endpoint: SalesApiPaths.refunds,
      data: request.toJson(),
      headers: commandHeaders(context),
      fromJson: Refund.fromJson,
    );
  }
}
