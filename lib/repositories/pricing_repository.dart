import 'package:sales_api/sales_api.dart';

abstract interface class PricingRepository {
  Future<ApiResult<PricingBreakdown>> quote(
    PricingRequest request, {
    RequestContext? context,
  });
}

class PricingRepositoryImpl implements PricingRepository {
  const PricingRepositoryImpl(this._api);

  final PricingApi _api;

  @override
  Future<ApiResult<PricingBreakdown>> quote(
    PricingRequest request, {
    RequestContext? context,
  }) => _api.quote(request, context: context);
}
