import 'package:sales_api/sales_api.dart';

abstract interface class PaymentsRepository {
  Future<ApiResult<PageResult<Payment>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  });
  Future<ApiResult<Payment>> get(String id, {RequestContext? context});
  Future<ApiResult<Payment>> record(Payment request, {RequestContext? context});
  Future<ApiResult<Payment>> allocate(
    String paymentId,
    AllocatePaymentRequest request, {
    RequestContext? context,
  });
  Future<ApiResult<Payment>> recordAdvance(
    Payment request, {
    RequestContext? context,
  });
  Future<ApiResult<Refund>> recordRefund(
    Refund request, {
    RequestContext? context,
  });
}

class PaymentsRepositoryImpl implements PaymentsRepository {
  const PaymentsRepositoryImpl(this._api);
  final PaymentsApi _api;

  @override
  Future<ApiResult<PageResult<Payment>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  }) => _api.list(
    page: page,
    pageSize: pageSize,
    status: status,
    context: context,
  );
  @override
  Future<ApiResult<Payment>> get(String id, {RequestContext? context}) =>
      _api.get(id, context: context);
  @override
  Future<ApiResult<Payment>> record(
    Payment request, {
    RequestContext? context,
  }) => _api.record(request, context: context);
  @override
  Future<ApiResult<Payment>> allocate(
    String paymentId,
    AllocatePaymentRequest request, {
    RequestContext? context,
  }) => _api.allocate(paymentId, request, context: context);
  @override
  Future<ApiResult<Payment>> recordAdvance(
    Payment request, {
    RequestContext? context,
  }) => _api.recordAdvance(request, context: context);
  @override
  Future<ApiResult<Refund>> recordRefund(
    Refund request, {
    RequestContext? context,
  }) => _api.recordRefund(request, context: context);
}
