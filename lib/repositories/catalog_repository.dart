import 'package:sales_api/sales_api.dart';

abstract interface class CatalogRepository {
  Future<ApiResult<List<UnitOfMeasure>>> listUoms({RequestContext? context});
  Future<ApiResult<List<SellableItem>>> listProducts({RequestContext? context});
  Future<ApiResult<SellableItem>> getProduct(
    String id, {
    RequestContext? context,
  });
  Future<ApiResult<SellableItem>> createProduct(
    CreateProductRequest request, {
    RequestContext? context,
  });
}

class CatalogRepositoryImpl implements CatalogRepository {
  const CatalogRepositoryImpl(this._api);

  final CatalogApi _api;

  @override
  Future<ApiResult<List<UnitOfMeasure>>> listUoms({RequestContext? context}) =>
      _api.listUoms(context: context);

  @override
  Future<ApiResult<List<SellableItem>>> listProducts({
    RequestContext? context,
  }) => _api.listProducts(context: context);

  @override
  Future<ApiResult<SellableItem>> getProduct(
    String id, {
    RequestContext? context,
  }) => _api.getProduct(id, context: context);

  @override
  Future<ApiResult<SellableItem>> createProduct(
    CreateProductRequest request, {
    RequestContext? context,
  }) => _api.createProduct(request, context: context);
}
