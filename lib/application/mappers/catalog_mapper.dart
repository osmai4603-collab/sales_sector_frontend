import 'package:sales_api/sales_api.dart';

import '../models/view_models.dart';

class CatalogMapper {
  const CatalogMapper._();

  static SellableItemViewModel fromApi(SellableItem api) {
    return SellableItemViewModel(
      id: api.id,
      tenantId: api.tenantId.isEmpty ? null : api.tenantId,
      companyId: api.companyId.isEmpty ? null : api.companyId,
      sku: api.sku,
      itemRef: api.itemRef,
      name: api.name,
      itemType: api.itemType,
      baseUomId: api.baseUomId,
      taxCode: api.taxCode.isEmpty ? null : api.taxCode,
      isSellable: api.isSellable,
    );
  }

  static CreateProductRequest toRequest(CreateProductInput input) {
    return CreateProductRequest(
      sku: input.sku,
      itemRef: input.itemRef,
      name: input.name,
      itemType: input.itemType,
      baseUomId: input.baseUomId,
      taxCode: input.taxCode ?? '',
      isSellable: input.isSellable,
      tenantId: input.tenantId,
      companyId: input.companyId,
    );
  }
}

typedef CatalogProductMapper = CatalogMapper;
