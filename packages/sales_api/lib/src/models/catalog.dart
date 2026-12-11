import 'json_utils.dart';

/// Sellable item categories.
abstract final class ItemType {
  static const goods = 'GOODS';
  static const service = 'SERVICE';
}

class UnitOfMeasure {
  const UnitOfMeasure({
    required this.id,
    required this.code,
    required this.name,
  });

  final String id;
  final String code;
  final String name;

  factory UnitOfMeasure.fromJson(Map<String, dynamic> json) {
    return UnitOfMeasure(
      id: stringValue(json, const ['id', 'ID']),
      code: stringValue(json, const ['code', 'Code']),
      name: stringValue(json, const ['name', 'Name']),
    );
  }

  Map<String, dynamic> toJson() => {'ID': id, 'Code': code, 'Name': name};
}

class SellableItem {
  const SellableItem({
    required this.id,
    required this.tenantId,
    required this.companyId,
    required this.sku,
    required this.itemRef,
    required this.name,
    required this.itemType,
    required this.baseUomId,
    required this.isSellable,
    this.taxCode = '',
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String tenantId;
  final String companyId;
  final String sku;
  final String itemRef;
  final String name;
  final String itemType;
  final String baseUomId;
  final String taxCode;
  final bool isSellable;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory SellableItem.fromJson(Map<String, dynamic> json) {
    return SellableItem(
      id: stringValue(json, const ['id', 'ID']),
      tenantId: stringValue(json, const ['tenant_id', 'TenantID']),
      companyId: stringValue(json, const ['company_id', 'CompanyID']),
      sku: stringValue(json, const ['sku', 'SKU']),
      itemRef: stringValue(json, const ['item_ref', 'ItemRef']),
      name: stringValue(json, const ['name', 'Name']),
      itemType: stringValue(json, const ['item_type', 'ItemType']),
      baseUomId: stringValue(json, const ['base_uom_id', 'BaseUOMID']),
      taxCode: stringValue(json, const ['tax_code', 'TaxCode']),
      isSellable: boolValue(json, const [
        'is_sellable',
        'IsSellable',
      ], fallback: true),
      createdAt: dateTimeValue(json, const ['created_at', 'CreatedAt']),
      updatedAt: dateTimeValue(json, const ['updated_at', 'UpdatedAt']),
    );
  }

  Map<String, dynamic> toJson() => {
    'ID': id,
    'TenantID': tenantId,
    'CompanyID': companyId,
    'SKU': sku,
    'ItemRef': itemRef,
    'Name': name,
    'ItemType': itemType,
    'BaseUOMID': baseUomId,
    'TaxCode': taxCode,
    'IsSellable': isSellable,
    if (createdAt != null) 'CreatedAt': formatApiDateTime(createdAt!),
    if (updatedAt != null) 'UpdatedAt': formatApiDateTime(updatedAt!),
  };
}

class CreateProductRequest {
  const CreateProductRequest({
    required this.sku,
    required this.itemRef,
    required this.name,
    required this.itemType,
    required this.baseUomId,
    this.taxCode = '',
    this.isSellable = true,
    this.tenantId,
    this.companyId,
  });

  final String sku;
  final String itemRef;
  final String name;
  final String itemType;
  final String baseUomId;
  final String taxCode;
  final bool isSellable;
  final String? tenantId;
  final String? companyId;

  Map<String, dynamic> toJson() => {
    if (tenantId != null && tenantId!.isNotEmpty) 'TenantID': tenantId,
    if (companyId != null && companyId!.isNotEmpty) 'CompanyID': companyId,
    'SKU': sku,
    'ItemRef': itemRef,
    'Name': name,
    'ItemType': itemType,
    'BaseUOMID': baseUomId,
    'TaxCode': taxCode,
    'IsSellable': isSellable,
  };
}
