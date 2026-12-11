import '../models/models.dart';
import '../network/network_api.dart';
import '../network/network_result.dart';
import 'api_paths.dart';

/// Catalog module: sellable products and units of measure.
class CatalogApi {
  const CatalogApi(this._api);

  final NetworkAPI _api;

  Future<ApiResult<List<UnitOfMeasure>>> listUoms({RequestContext? context}) {
    return _api.getList<UnitOfMeasure>(
      endpoint: SalesApiPaths.uoms,
      headers: context?.headers,
      fromJson: UnitOfMeasure.fromJson,
    );
  }

  Future<ApiResult<List<SellableItem>>> listProducts({
    RequestContext? context,
  }) {
    return _api.getList<SellableItem>(
      endpoint: SalesApiPaths.products,
      headers: context?.headers,
      fromJson: SellableItem.fromJson,
    );
  }

  Future<ApiResult<SellableItem>> getProduct(
    String id, {
    RequestContext? context,
  }) {
    return _api.get<SellableItem>(
      endpoint: SalesApiPaths.product(id),
      headers: context?.headers,
      fromJson: SellableItem.fromJson,
    );
  }

  Future<ApiResult<SellableItem>> createProduct(
    CreateProductRequest request, {
    RequestContext? context,
  }) {
    return _api.post<SellableItem>(
      endpoint: SalesApiPaths.products,
      data: request.toJson(),
      headers: commandHeaders(context),
      fromJson: SellableItem.fromJson,
    );
  }
}
