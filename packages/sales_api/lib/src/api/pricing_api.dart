import '../models/models.dart';
import '../network/network_api.dart';
import '../network/network_result.dart';
import 'api_paths.dart';

/// Exact pricing engine (`POST /api/v1/pricing/quotes`).
class PricingApi {
  const PricingApi(this._api);

  final NetworkAPI _api;

  Future<ApiResult<PricingBreakdown>> quote(
    PricingRequest request, {
    RequestContext? context,
  }) {
    return _api.post<PricingBreakdown>(
      endpoint: SalesApiPaths.pricingQuotes,
      data: request.toJson(),
      headers: commandHeaders(context),
      fromJson: PricingBreakdown.fromJson,
    );
  }
}
