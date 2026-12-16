import 'package:sales_api/sales_api.dart';

abstract interface class CustomersRepository {
  Future<ApiResult<PageResult<CustomerProfile>>> list({
    int page = 1,
    int pageSize = 20,
    String? query,
    String? status,
    RequestContext? context,
  });
  Future<ApiResult<CustomerProfile>> get(String id, {RequestContext? context});
  Future<ApiResult<CustomerProfile>> create(
    CreateCustomerRequest request, {
    RequestContext? context,
  });
  Future<ApiResult<CustomerProfile>> changeStatus(
    String id,
    String status, {
    RequestContext? context,
  });
}

class CustomersRepositoryImpl implements CustomersRepository {
  const CustomersRepositoryImpl(this._api);

  final CustomersApi _api;

  @override
  Future<ApiResult<PageResult<CustomerProfile>>> list({
    int page = 1,
    int pageSize = 20,
    String? query,
    String? status,
    RequestContext? context,
  }) {
    return _api.list(
      page: page,
      pageSize: pageSize,
      query: query,
      status: status,
      context: context,
    );
  }

  @override
  Future<ApiResult<CustomerProfile>> get(
    String id, {
    RequestContext? context,
  }) => _api.get(id, context: context);

  @override
  Future<ApiResult<CustomerProfile>> create(
    CreateCustomerRequest request, {
    RequestContext? context,
  }) => _api.create(request, context: context);

  @override
  Future<ApiResult<CustomerProfile>> changeStatus(
    String id,
    String status, {
    RequestContext? context,
  }) => _api.changeStatus(id, status, context: context);
}
