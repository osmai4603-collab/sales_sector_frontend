import 'package:sales_api/sales_api.dart';

import '../models/view_models.dart';

class CustomersMapper {
  const CustomersMapper._();

  static CustomerAddressViewModel addressFromApi(CustomerAddress api) {
    return CustomerAddressViewModel(
      id: api.id.isEmpty ? null : api.id,
      addressType: api.addressType,
      line1: api.line1,
      city: api.city,
      countryCode: api.countryCode,
      postalCode: api.postalCode.isEmpty ? null : api.postalCode,
      isBillingDefault: api.isBillingDefault,
    );
  }

  static CustomerViewModel fromApi(CustomerProfile api) {
    return CustomerViewModel(
      id: api.id,
      tenantId: api.tenantId.isEmpty ? null : api.tenantId,
      companyId: api.companyId.isEmpty ? null : api.companyId,
      customerCode: api.customerCode,
      customerRef: api.customerRef,
      name: api.name,
      defaultCurrency: api.defaultCurrency,
      paymentTermsDays: api.paymentTermsDays,
      status: api.status,
      addresses: api.addresses.map(addressFromApi).toList(growable: false),
      createdAt: api.createdAt?.toUtc(),
      updatedAt: api.updatedAt?.toUtc(),
    );
  }

  static CreateCustomerRequest toRequest(CreateCustomerInput input) {
    return CreateCustomerRequest(
      customerCode: input.customerCode,
      customerRef: input.customerRef,
      name: input.name,
      defaultCurrency: input.defaultCurrency,
      paymentTermsDays: input.paymentTermsDays,
      tenantId: input.tenantId,
      companyId: input.companyId,
      address: input.address == null
          ? null
          : CustomerAddress(
              id: input.address!.id ?? '',
              addressType: input.address!.addressType,
              line1: input.address!.line1,
              city: input.address!.city,
              countryCode: input.address!.countryCode,
              postalCode: input.address!.postalCode ?? '',
              isBillingDefault: input.address!.isBillingDefault,
            ),
    );
  }
}

typedef CustomerMapper = CustomersMapper;
