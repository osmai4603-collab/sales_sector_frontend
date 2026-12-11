import '../models/models.dart';
import '../network/network_api.dart';
import '../network/network_result.dart';
import 'api_paths.dart';

/// Sales reporting module (`/api/v1/reports/*`).
class ReportsApi {
  const ReportsApi(this._api);

  final NetworkAPI _api;

  Future<ApiResult<SalesSummary>> salesSummary({
    required DateTime from,
    required DateTime to,
    RequestContext? context,
  }) {
    return _api.get<SalesSummary>(
      endpoint: SalesApiPaths.salesSummary,
      queryParameters: {'from': formatApiDate(from), 'to': formatApiDate(to)},
      headers: context?.headers,
      fromJson: SalesSummary.fromJson,
    );
  }

  Future<ApiResult<FulfillmentBacklog>> fulfillmentBacklog({
    RequestContext? context,
  }) {
    return _api.get<FulfillmentBacklog>(
      endpoint: SalesApiPaths.fulfillmentBacklog,
      headers: context?.headers,
      fromJson: FulfillmentBacklog.fromJson,
    );
  }

  Future<ApiResult<List<CommercialAging>>> commercialAging({
    int page = 1,
    int pageSize = 50,
    RequestContext? context,
  }) {
    return _api.getList<CommercialAging>(
      endpoint: SalesApiPaths.commercialAging,
      queryParameters: {'page': page, 'page_size': pageSize},
      headers: context?.headers,
      fromJson: CommercialAging.fromJson,
    );
  }
}
