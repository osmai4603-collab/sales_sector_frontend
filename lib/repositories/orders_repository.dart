import 'package:sales_api/sales_api.dart';

abstract interface class OrdersRepository {
  Future<ApiResult<PageResult<SalesOrder>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  });
  Future<ApiResult<SalesOrder>> get(String id, {RequestContext? context});
  Future<ApiResult<SalesOrder>> create(
    SalesOrder request, {
    RequestContext? context,
  });
  Future<ApiResult<SalesOrder>> confirm(String id, {RequestContext? context});
  Future<ApiResult<SalesOrder>> approve(
    String id,
    ApproveOrderRequest request, {
    RequestContext? context,
  });
  Future<ApiResult<SalesOrder>> cancel(String id, {RequestContext? context});
}

class OrdersRepositoryImpl implements OrdersRepository {
  const OrdersRepositoryImpl(this._api);
  final OrdersApi _api;

  @override
  Future<ApiResult<PageResult<SalesOrder>>> list({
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
  Future<ApiResult<SalesOrder>> get(String id, {RequestContext? context}) =>
      _api.get(id, context: context);
  @override
  Future<ApiResult<SalesOrder>> create(
    SalesOrder request, {
    RequestContext? context,
  }) => _api.create(request, context: context);
  @override
  Future<ApiResult<SalesOrder>> confirm(String id, {RequestContext? context}) =>
      _api.confirm(id, context: context);
  @override
  Future<ApiResult<SalesOrder>> approve(
    String id,
    ApproveOrderRequest request, {
    RequestContext? context,
  }) => _api.approve(id, request, context: context);
  @override
  Future<ApiResult<SalesOrder>> cancel(String id, {RequestContext? context}) =>
      _api.cancel(id, context: context);
}
