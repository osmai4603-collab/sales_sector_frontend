import '../models/models.dart';
import '../network/network_api.dart';
import '../network/network_result.dart';
import 'api_paths.dart';

/// Returns module: request, approve, inspect, complete and reject returns.
class ReturnsApi {
  const ReturnsApi(this._api);

  final NetworkAPI _api;

  Future<ApiResult<PageResult<SalesReturn>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  }) {
    return _api.get<PageResult<SalesReturn>>(
      endpoint: SalesApiPaths.returns,
      queryParameters: pageQuery(
        page: page,
        pageSize: pageSize,
        status: status,
      ),
      headers: context?.headers,
      fromJson: (json) => PageResult.fromJson(json, SalesReturn.fromJson),
    );
  }

  Future<ApiResult<SalesReturn>> get(String id, {RequestContext? context}) {
    return _api.get<SalesReturn>(
      endpoint: SalesApiPaths.salesReturn(id),
      headers: context?.headers,
      fromJson: SalesReturn.fromJson,
    );
  }

  Future<ApiResult<SalesReturn>> request(
    SalesReturn request, {
    RequestContext? context,
  }) {
    return _api.post<SalesReturn>(
      endpoint: SalesApiPaths.returns,
      data: request.toJson(),
      headers: commandHeaders(context),
      fromJson: SalesReturn.fromJson,
    );
  }

  Future<ApiResult<SalesReturn>> approve(String id, {RequestContext? context}) {
    return _api.post<SalesReturn>(
      endpoint: SalesApiPaths.approveReturn(id),
      headers: commandHeaders(context),
      fromJson: SalesReturn.fromJson,
    );
  }

  Future<ApiResult<SalesReturn>> inspect(String id, {RequestContext? context}) {
    return _api.post<SalesReturn>(
      endpoint: SalesApiPaths.inspectReturn(id),
      headers: commandHeaders(context),
      fromJson: SalesReturn.fromJson,
    );
  }

  Future<ApiResult<SalesReturn>> complete(
    String id, {
    RequestContext? context,
  }) {
    return _api.post<SalesReturn>(
      endpoint: SalesApiPaths.completeReturn(id),
      headers: commandHeaders(context),
      fromJson: SalesReturn.fromJson,
    );
  }

  Future<ApiResult<SalesReturn>> reject(String id, {RequestContext? context}) {
    return _api.post<SalesReturn>(
      endpoint: SalesApiPaths.rejectReturn(id),
      headers: commandHeaders(context),
      fromJson: SalesReturn.fromJson,
    );
  }
}
