import '../models/models.dart';
import '../network/network_api.dart';
import '../network/network_result.dart';
import 'api_paths.dart';

/// Quotations module of the sales API.
class QuotationsApi {
  const QuotationsApi(this._api);

  final NetworkAPI _api;

  Future<ApiResult<PageResult<Quotation>>> list({
    int page = 1,
    int pageSize = 20,
    String? query,
    String? status,
    String? customerId,
    RequestContext? context,
  }) {
    return _api.get<PageResult<Quotation>>(
      endpoint: SalesApiPaths.quotations,
      queryParameters: pageQuery(
        page: page,
        pageSize: pageSize,
        query: query,
        status: status,
        customerId: customerId,
      ),
      headers: context?.headers,
      fromJson: (json) => PageResult.fromJson(json, Quotation.fromJson),
    );
  }

  Future<ApiResult<Quotation>> get(String id, {RequestContext? context}) {
    return _api.get<Quotation>(
      endpoint: SalesApiPaths.quotation(id),
      headers: context?.headers,
      fromJson: Quotation.fromJson,
    );
  }

  Future<ApiResult<Quotation>> create(
    CreateQuotationRequest request, {
    RequestContext? context,
  }) {
    return _api.post<Quotation>(
      endpoint: SalesApiPaths.quotations,
      data: request.toJson(),
      headers: commandHeaders(context),
      fromJson: Quotation.fromJson,
    );
  }

  Future<ApiResult<Quotation>> confirm(String id, {RequestContext? context}) {
    return _api.post<Quotation>(
      endpoint: SalesApiPaths.confirmQuotation(id),
      headers: commandHeaders(context),
      fromJson: Quotation.fromJson,
    );
  }
}
