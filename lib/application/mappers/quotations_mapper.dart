import 'package:sales_api/sales_api.dart';

import '../models/view_models.dart';
import 'decimal_mapper.dart';

class QuotationsMapper {
  const QuotationsMapper._();

  static QuotationLineViewModel lineFromApi(QuotationLine api) {
    return QuotationLineViewModel(
      id: api.id.isEmpty ? null : api.id,
      productId: api.productId,
      uomId: api.uomId.isEmpty ? null : api.uomId,
      quantity: decimalFromApi(api.quantity, places: 6),
      unitPrice: decimalFromApi(api.unitPrice, places: 6),
      lineDiscountPct: decimalFromApi(api.lineDiscountPct, places: 6),
      taxRate: decimalFromApi(api.taxRate, places: 6),
      lineTotal: decimalFromApi(api.lineTotal, places: 6),
    );
  }

  static QuotationViewModel fromApi(Quotation api) {
    return QuotationViewModel(
      id: api.id,
      customerId: api.customerId,
      quotationNumber: api.quotationNumber,
      status: api.status,
      issueDate: api.issueDate?.toUtc(),
      validUntil: api.validUntil?.toUtc(),
      currency: api.currency,
      subtotal: decimalFromApi(api.subtotal, places: 6),
      discountTotal: decimalFromApi(api.discountTotal, places: 6),
      taxTotal: decimalFromApi(api.taxTotal, places: 6),
      total: decimalFromApi(api.total, places: 6),
      lines: api.lines.map(lineFromApi).toList(growable: false),
      convertedOrderId: api.convertedOrderId,
    );
  }

  static CreateQuotationRequest toRequest(CreateQuotationInput input) {
    return CreateQuotationRequest(
      customerId: input.customerId,
      currency: input.currency,
      issueDate: input.issueDate.toUtc(),
      validUntil: input.validUntil.toUtc(),
      quotationNumber: input.quotationNumber ?? '',
      tenantId: input.tenantId,
      companyId: input.companyId,
      lines: input.lines
          .map(
            (line) => QuotationLine(
              id: line.id ?? '',
              productId: line.productId,
              uomId: line.uomId ?? '',
              quantity: decimalToApi(line.quantity),
              unitPrice: decimalToApi(line.unitPrice),
              lineDiscountPct: decimalToApi(line.lineDiscountPct),
              taxRate: decimalToApi(line.taxRate),
              lineTotal: decimalToApi(line.lineTotal),
            ),
          )
          .toList(growable: false),
    );
  }
}

typedef QuotationMapper = QuotationsMapper;
