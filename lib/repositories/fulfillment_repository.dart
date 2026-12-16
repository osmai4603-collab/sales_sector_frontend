import 'package:sales_api/sales_api.dart';

abstract interface class FulfillmentRepository {
  Future<ApiResult<PageResult<Delivery>>> list({
    int page = 1,
    int pageSize = 20,
    String? orderId,
    RequestContext? context,
  });
  Future<ApiResult<Delivery>> get(String id, {RequestContext? context});
  Future<ApiResult<Delivery>> record(
    String orderId,
    RecordDeliveryRequest request, {
    RequestContext? context,
  });
}

class FulfillmentRepositoryImpl implements FulfillmentRepository {
  const FulfillmentRepositoryImpl(this._api);
  final FulfillmentApi _api;

  @override
  Future<ApiResult<PageResult<Delivery>>> list({
    int page = 1,
    int pageSize = 20,
    String? orderId,
    RequestContext? context,
  }) => _api.list(
    page: page,
    pageSize: pageSize,
    orderId: orderId,
    context: context,
  );
  @override
  Future<ApiResult<Delivery>> get(String id, {RequestContext? context}) =>
      _api.get(id, context: context);
  @override
  Future<ApiResult<Delivery>> record(
    String orderId,
    RecordDeliveryRequest request, {
    RequestContext? context,
  }) => _api.record(orderId, request, context: context);
}
