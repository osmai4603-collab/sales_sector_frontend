import '../models/models.dart';
import '../network/network_api.dart';
import '../network/network_result.dart';
import 'api_paths.dart';

/// Sales orders module (`/api/v1/orders`).
class OrdersApi {
  const OrdersApi(this._api);

  final NetworkAPI _api;

  Future<ApiResult<PageResult<SalesOrder>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  }) {
    return _api.get<PageResult<SalesOrder>>(
      endpoint: SalesApiPaths.orders,
      queryParameters: pageQuery(
        page: page,
        pageSize: pageSize,
        status: status,
      ),
      headers: context?.headers,
      fromJson: (json) => PageResult.fromJson(json, SalesOrder.fromJson),
    );
  }

  Future<ApiResult<SalesOrder>> get(String id, {RequestContext? context}) {
    return _api.get<SalesOrder>(
      endpoint: SalesApiPaths.order(id),
      headers: context?.headers,
      fromJson: SalesOrder.fromJson,
    );
  }

  Future<ApiResult<SalesOrder>> create(
    SalesOrder request, {
    RequestContext? context,
  }) {
    return _api.post<SalesOrder>(
      endpoint: SalesApiPaths.orders,
      data: request.toJson(),
      headers: commandHeaders(context),
      fromJson: SalesOrder.fromJson,
    );
  }

  Future<ApiResult<SalesOrder>> confirm(String id, {RequestContext? context}) {
    return _api.post<SalesOrder>(
      endpoint: SalesApiPaths.confirmOrder(id),
      headers: commandHeaders(context),
      fromJson: SalesOrder.fromJson,
    );
  }

  Future<ApiResult<SalesOrder>> approve(
    String id,
    ApproveOrderRequest request, {
    RequestContext? context,
  }) {
    return _api.post<SalesOrder>(
      endpoint: SalesApiPaths.approveOrder(id),
      data: request.toJson(),
      headers: commandHeaders(context),
      fromJson: SalesOrder.fromJson,
    );
  }

  Future<ApiResult<SalesOrder>> cancel(String id, {RequestContext? context}) {
    return _api.post<SalesOrder>(
      endpoint: SalesApiPaths.cancelOrder(id),
      headers: commandHeaders(context),
      fromJson: SalesOrder.fromJson,
    );
  }
}
