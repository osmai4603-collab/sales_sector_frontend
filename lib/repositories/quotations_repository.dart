import 'package:sales_api/sales_api.dart';

abstract interface class QuotationsRepository {
  Future<ApiResult<PageResult<Quotation>>> list({
    int page = 1,
    int pageSize = 20,
    String? query,
    String? status,
    String? customerId,
    RequestContext? context,
  });
  Future<ApiResult<Quotation>> get(String id, {RequestContext? context});
  Future<ApiResult<Quotation>> create(
    CreateQuotationRequest request, {
    RequestContext? context,
  });
  Future<ApiResult<Quotation>> update(
    String id,
    CreateQuotationRequest request, {
    RequestContext? context,
  });
  Future<ApiResult<Quotation>> confirm(String id, {RequestContext? context});
  Future<ApiResult<Quotation>> send(String id, {RequestContext? context});
  Future<ApiResult<Quotation>> reject(String id, {RequestContext? context});
  Future<ApiResult<Quotation>> cancel(String id, {RequestContext? context});
  Future<ApiResult<Quotation>> convert(String id, {RequestContext? context});
}

class QuotationsRepositoryImpl implements QuotationsRepository {
  const QuotationsRepositoryImpl(this._api);
  final QuotationsApi _api;

  @override
  Future<ApiResult<PageResult<Quotation>>> list({
    int page = 1,
    int pageSize = 20,
    String? query,
    String? status,
    String? customerId,
    RequestContext? context,
  }) => _api.list(
    page: page,
    pageSize: pageSize,
    query: query,
    status: status,
    customerId: customerId,
    context: context,
  );
  @override
  Future<ApiResult<Quotation>> get(String id, {RequestContext? context}) =>
      _api.get(id, context: context);
  @override
  Future<ApiResult<Quotation>> create(
    CreateQuotationRequest request, {
    RequestContext? context,
  }) => _api.create(request, context: context);
  @override
  Future<ApiResult<Quotation>> update(
    String id,
    CreateQuotationRequest request, {
    RequestContext? context,
  }) => _api.update(id, request, context: context);
  @override
  Future<ApiResult<Quotation>> confirm(String id, {RequestContext? context}) =>
      _api.confirm(id, context: context);
  @override
  Future<ApiResult<Quotation>> send(String id, {RequestContext? context}) =>
      _api.send(id, context: context);
  @override
  Future<ApiResult<Quotation>> reject(String id, {RequestContext? context}) =>
      _api.reject(id, context: context);
  @override
  Future<ApiResult<Quotation>> cancel(String id, {RequestContext? context}) =>
      _api.cancel(id, context: context);
  @override
  Future<ApiResult<Quotation>> convert(String id, {RequestContext? context}) =>
      _api.convert(id, context: context);
}
