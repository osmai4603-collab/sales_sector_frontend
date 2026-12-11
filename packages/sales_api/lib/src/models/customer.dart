import 'json_utils.dart';

/// Customer lifecycle statuses used by the backend.
abstract final class CustomerStatus {
  static const active = 'Active';
  static const suspended = 'Suspended';
  static const blocked = 'Blocked';
}

class CustomerAddress {
  const CustomerAddress({
    required this.addressType,
    required this.line1,
    required this.city,
    required this.countryCode,
    this.id = '',
    this.postalCode = '',
    this.isBillingDefault = false,
  });

  final String id;
  final String addressType;
  final String line1;
  final String city;
  final String countryCode;
  final String postalCode;
  final bool isBillingDefault;

  factory CustomerAddress.fromJson(Map<String, dynamic> json) {
    return CustomerAddress(
      id: stringValue(json, const ['id', 'ID']),
      addressType: stringValue(json, const ['address_type', 'AddressType']),
      line1: stringValue(json, const ['line1', 'Line1']),
      city: stringValue(json, const ['city', 'City']),
      countryCode: stringValue(json, const ['country_code', 'CountryCode']),
      postalCode: stringValue(json, const ['postal_code', 'PostalCode']),
      isBillingDefault: boolValue(json, const [
        'is_billing_default',
        'IsBillingDefault',
      ]),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'ID': id,
    'AddressType': addressType,
    'Line1': line1,
    'City': city,
    'CountryCode': countryCode,
    'PostalCode': postalCode,
    'IsBillingDefault': isBillingDefault,
  };
}

class CustomerProfile {
  const CustomerProfile({
    required this.id,
    required this.tenantId,
    required this.companyId,
    required this.customerCode,
    required this.customerRef,
    required this.name,
    required this.defaultCurrency,
    required this.paymentTermsDays,
    required this.status,
    this.addresses = const [],
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String tenantId;
  final String companyId;
  final String customerCode;
  final String customerRef;
  final String name;
  final String defaultCurrency;
  final int paymentTermsDays;
  final String status;
  final List<CustomerAddress> addresses;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isActive => status == CustomerStatus.active;

  factory CustomerProfile.fromJson(Map<String, dynamic> json) {
    return CustomerProfile(
      id: stringValue(json, const ['id', 'ID']),
      tenantId: stringValue(json, const ['tenant_id', 'TenantID']),
      companyId: stringValue(json, const ['company_id', 'CompanyID']),
      customerCode: stringValue(json, const ['customer_code', 'CustomerCode']),
      customerRef: stringValue(json, const ['customer_ref', 'CustomerRef']),
      name: stringValue(json, const ['name', 'Name']),
      defaultCurrency: stringValue(json, const [
        'default_currency',
        'DefaultCurrency',
      ]),
      paymentTermsDays: intValue(json, const [
        'payment_terms_days',
        'PaymentTermsDays',
      ]),
      status: stringValue(json, const ['status', 'Status']),
      addresses: jsonMapList(
        pick(json, const ['addresses', 'Addresses']),
      ).map(CustomerAddress.fromJson).toList(growable: false),
      createdAt: dateTimeValue(json, const ['created_at', 'CreatedAt']),
      updatedAt: dateTimeValue(json, const ['updated_at', 'UpdatedAt']),
    );
  }

  Map<String, dynamic> toJson() => {
    'ID': id,
    'TenantID': tenantId,
    'CompanyID': companyId,
    'CustomerCode': customerCode,
    'CustomerRef': customerRef,
    'Name': name,
    'DefaultCurrency': defaultCurrency,
    'PaymentTermsDays': paymentTermsDays,
    'Status': status,
    'Addresses': addresses.map((address) => address.toJson()).toList(),
    if (createdAt != null) 'CreatedAt': formatApiDateTime(createdAt!),
    if (updatedAt != null) 'UpdatedAt': formatApiDateTime(updatedAt!),
  };
}

class CreateCustomerRequest {
  const CreateCustomerRequest({
    required this.customerCode,
    required this.customerRef,
    required this.name,
    required this.defaultCurrency,
    this.paymentTermsDays = 0,
    this.tenantId,
    this.companyId,
    this.address,
  });

  final String customerCode;
  final String customerRef;
  final String name;
  final String defaultCurrency;
  final int paymentTermsDays;
  final String? tenantId;
  final String? companyId;
  final CustomerAddress? address;

  Map<String, dynamic> toJson() => {
    if (tenantId != null && tenantId!.isNotEmpty) 'TenantID': tenantId,
    if (companyId != null && companyId!.isNotEmpty) 'CompanyID': companyId,
    'CustomerCode': customerCode,
    'CustomerRef': customerRef,
    'Name': name,
    'DefaultCurrency': defaultCurrency,
    'PaymentTermsDays': paymentTermsDays,
    if (address != null) 'Address': address!.toJson(),
  };
}

class ChangeCustomerStatusRequest {
  const ChangeCustomerStatusRequest(this.status);

  final String status;

  Map<String, dynamic> toJson() => {'status': status};
}
