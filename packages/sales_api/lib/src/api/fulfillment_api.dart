import '../models/models.dart';
import '../network/network_api.dart';
import '../network/network_result.dart';
import 'api_paths.dart';

/// Fulfillment module (`/api/v1/deliveries` and order deliveries).
class FulfillmentApi {
  const FulfillmentApi(this._api);

  final NetworkAPI _api;

  Future<ApiResult<PageResult<Delivery>>> list({
    int page = 1,
    int pageSize = 20,
    String? orderId,
    RequestContext? context,
  }) {
    return _api.get<PageResult<Delivery>>(
      endpoint: SalesApiPaths.deliveries,
      queryParameters: pageQuery(
        page: page,
        pageSize: pageSize,
        orderId: orderId,
      ),
      headers: context?.headers,
      fromJson: (json) => PageResult.fromJson(json, Delivery.fromJson),
    );
  }

  Future<ApiResult<Delivery>> get(String id, {RequestContext? context}) {
    return _api.get<Delivery>(
      endpoint: SalesApiPaths.delivery(id),
      headers: context?.headers,
      fromJson: Delivery.fromJson,
    );
  }

  Future<ApiResult<Delivery>> record(
    String orderId,
    RecordDeliveryRequest request, {
    RequestContext? context,
  }) {
    return _api.post<Delivery>(
      endpoint: SalesApiPaths.orderDeliveries(orderId),
      data: request.toJson(),
      headers: commandHeaders(context),
      fromJson: Delivery.fromJson,
    );
  }
}
