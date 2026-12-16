import 'package:sales_api/sales_api.dart';

import '../models/view_models.dart';
import 'decimal_mapper.dart';

class PricingMapper {
  const PricingMapper._();

  static LinePricingViewModel lineFromApi(LinePricing api) {
    return LinePricingViewModel(
      productId: api.productId,
      quantity: decimalFromApi(api.quantity, places: 6),
      unitPrice: decimalFromApi(api.unitPrice, places: 6),
      lineDiscount: decimalFromApi(api.lineDiscount, places: 6),
      tax: decimalFromApi(api.tax, places: 6),
      net: decimalFromApi(api.net, places: 6),
      total: decimalFromApi(api.total, places: 6),
    );
  }

  static PricingBreakdownViewModel fromApi(PricingBreakdown api) {
    return PricingBreakdownViewModel(
      currency: api.currency,
      subtotal: decimalFromApi(api.subtotal, places: 6),
      lineDiscountTotal: decimalFromApi(api.lineDiscountTotal, places: 6),
      documentDiscountTotal: decimalFromApi(
        api.documentDiscountTotal,
        places: 6,
      ),
      taxTotal: decimalFromApi(api.taxTotal, places: 6),
      total: decimalFromApi(api.total, places: 6),
      lines: api.lines.map(lineFromApi).toList(growable: false),
      requiresDiscountApproval: api.requiresDiscountApproval,
    );
  }

  static PricingRequest toRequest(PricingRequestViewModel input) {
    return PricingRequest(
      currency: input.currency,
      documentDiscountPct: decimalToApi(input.documentDiscountPct),
      maxRoleDiscountPct: decimalToApi(input.maxRoleDiscountPct),
      role: input.role ?? '',
      lines: input.lines
          .map(
            (line) => PricingLineQuote(
              productId: line.productId,
              quantity: decimalToApi(line.quantity),
              unitPrice: decimalToApi(line.unitPrice),
              lineDiscountPct: decimalToApi(line.lineDiscountPct),
              taxRate: decimalToApi(line.taxRate),
            ),
          )
          .toList(growable: false),
    );
  }
}

typedef PriceMapper = PricingMapper;
