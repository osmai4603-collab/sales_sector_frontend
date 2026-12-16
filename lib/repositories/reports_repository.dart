import 'package:sales_api/sales_api.dart';

abstract interface class ReportsRepository {
  Future<ApiResult<SalesSummary>> salesSummary({
    required DateTime from,
    required DateTime to,
    RequestContext? context,
  });
  Future<ApiResult<FulfillmentBacklog>> fulfillmentBacklog({
    RequestContext? context,
  });
  Future<ApiResult<List<CommercialAging>>> commercialAging({
    int page = 1,
    int pageSize = 50,
    RequestContext? context,
  });
}

class ReportsRepositoryImpl implements ReportsRepository {
  const ReportsRepositoryImpl(this._api);
  final ReportsApi _api;

  @override
  Future<ApiResult<SalesSummary>> salesSummary({
    required DateTime from,
    required DateTime to,
    RequestContext? context,
  }) => _api.salesSummary(from: from, to: to, context: context);
  @override
  Future<ApiResult<FulfillmentBacklog>> fulfillmentBacklog({
    RequestContext? context,
  }) => _api.fulfillmentBacklog(context: context);
  @override
  Future<ApiResult<List<CommercialAging>>> commercialAging({
    int page = 1,
    int pageSize = 50,
    RequestContext? context,
  }) => _api.commercialAging(page: page, pageSize: pageSize, context: context);
}
