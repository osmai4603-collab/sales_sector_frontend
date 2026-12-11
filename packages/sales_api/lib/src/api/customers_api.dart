import '../models/models.dart';
import '../network/network_api.dart';
import '../network/network_result.dart';
import 'api_paths.dart';

/// Customers module of the sales API (`/api/v1/customers`).
class CustomersApi {
  const CustomersApi(this._api);

  final NetworkAPI _api;

  Future<ApiResult<PageResult<CustomerProfile>>> list({
    int page = 1,
    int pageSize = 20,
    String? query,
    String? status,
    RequestContext? context,
  }) {
    return _api.get<PageResult<CustomerProfile>>(
      endpoint: SalesApiPaths.customers,
      queryParameters: pageQuery(
        page: page,
        pageSize: pageSize,
        query: query,
        status: status,
      ),
      headers: context?.headers,
      fromJson: (json) => PageResult.fromJson(json, CustomerProfile.fromJson),
    );
  }

  Future<ApiResult<CustomerProfile>> get(String id, {RequestContext? context}) {
    return _api.get<CustomerProfile>(
      endpoint: SalesApiPaths.customer(id),
      headers: context?.headers,
      fromJson: CustomerProfile.fromJson,
    );
  }

  Future<ApiResult<CustomerProfile>> create(
    CreateCustomerRequest request, {
    RequestContext? context,
  }) {
    return _api.post<CustomerProfile>(
      endpoint: SalesApiPaths.customers,
      data: request.toJson(),
      headers: commandHeaders(context),
      fromJson: CustomerProfile.fromJson,
    );
  }

  Future<ApiResult<CustomerProfile>> changeStatus(
    String id,
    String status, {
    RequestContext? context,
  }) {
    return _api.patch<CustomerProfile>(
      endpoint: SalesApiPaths.customerStatus(id),
      data: ChangeCustomerStatusRequest(status).toJson(),
      headers: context?.headers,
      fromJson: CustomerProfile.fromJson,
    );
  }
}
