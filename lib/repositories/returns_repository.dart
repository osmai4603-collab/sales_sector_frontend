import 'package:sales_api/sales_api.dart';

abstract interface class ReturnsRepository {
  Future<ApiResult<PageResult<SalesReturn>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  });
  Future<ApiResult<SalesReturn>> get(String id, {RequestContext? context});
  Future<ApiResult<SalesReturn>> request(
    SalesReturn request, {
    RequestContext? context,
  });
  Future<ApiResult<SalesReturn>> approve(String id, {RequestContext? context});
  Future<ApiResult<SalesReturn>> inspect(String id, {RequestContext? context});
  Future<ApiResult<SalesReturn>> complete(String id, {RequestContext? context});
  Future<ApiResult<SalesReturn>> reject(String id, {RequestContext? context});
}

class ReturnsRepositoryImpl implements ReturnsRepository {
  const ReturnsRepositoryImpl(this._api);
  final ReturnsApi _api;

  @override
  Future<ApiResult<PageResult<SalesReturn>>> list({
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
  Future<ApiResult<SalesReturn>> get(String id, {RequestContext? context}) =>
      _api.get(id, context: context);
  @override
  Future<ApiResult<SalesReturn>> request(
    SalesReturn request, {
    RequestContext? context,
  }) => _api.request(request, context: context);
  @override
  Future<ApiResult<SalesReturn>> approve(
    String id, {
    RequestContext? context,
  }) => _api.approve(id, context: context);
  @override
  Future<ApiResult<SalesReturn>> inspect(
    String id, {
    RequestContext? context,
  }) => _api.inspect(id, context: context);
  @override
  Future<ApiResult<SalesReturn>> complete(
    String id, {
    RequestContext? context,
  }) => _api.complete(id, context: context);
  @override
  Future<ApiResult<SalesReturn>> reject(String id, {RequestContext? context}) =>
      _api.reject(id, context: context);
}
