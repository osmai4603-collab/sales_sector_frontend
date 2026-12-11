import 'json_utils.dart';

/// A single line sent to `POST /pricing/quotes`.
class PricingLineQuote {
  const PricingLineQuote({
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.lineDiscountPct,
    required this.taxRate,
  });

  final String productId;
  final String quantity;
  final String unitPrice;
  final String lineDiscountPct;
  final String taxRate;

  Map<String, dynamic> toJson() => {
    'ProductID': productId,
    'Quantity': quantity,
    'UnitPrice': unitPrice,
    'LineDiscountPct': lineDiscountPct,
    'TaxRate': taxRate,
  };
}

class PricingRequest {
  const PricingRequest({
    required this.currency,
    required this.lines,
    this.documentDiscountPct = '0',
    this.maxRoleDiscountPct = '0',
    this.role = '',
  });

  final String currency;
  final List<PricingLineQuote> lines;
  final String documentDiscountPct;
  final String maxRoleDiscountPct;
  final String role;

  Map<String, dynamic> toJson() => {
    'Currency': currency,
    'Lines': lines.map((line) => line.toJson()).toList(),
    'DocumentDiscountPct': documentDiscountPct,
    'MaxRoleDiscountPct': maxRoleDiscountPct,
    'Role': role,
  };
}

class LinePricing {
  const LinePricing({
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.lineDiscount,
    required this.tax,
    required this.net,
    required this.total,
  });

  final String productId;
  final String quantity;
  final String unitPrice;
  final String lineDiscount;
  final String tax;
  final String net;
  final String total;

  factory LinePricing.fromJson(Map<String, dynamic> json) {
    return LinePricing(
      productId: stringValue(json, const ['product_id', 'ProductID']),
      quantity: decimalValue(json, const ['quantity', 'Quantity']),
      unitPrice: decimalValue(json, const ['unit_price', 'UnitPrice']),
      lineDiscount: decimalValue(json, const ['line_discount', 'LineDiscount']),
      tax: decimalValue(json, const ['tax', 'Tax']),
      net: decimalValue(json, const ['net', 'Net']),
      total: decimalValue(json, const ['total', 'Total']),
    );
  }

  Map<String, dynamic> toJson() => {
    'ProductID': productId,
    'Quantity': quantity,
    'UnitPrice': unitPrice,
    'LineDiscount': lineDiscount,
    'Tax': tax,
    'Net': net,
    'Total': total,
  };
}

class PricingBreakdown {
  const PricingBreakdown({
    required this.currency,
    required this.subtotal,
    required this.lineDiscountTotal,
    required this.documentDiscountTotal,
    required this.taxTotal,
    required this.total,
    required this.lines,
    required this.requiresDiscountApproval,
  });

  final String currency;
  final String subtotal;
  final String lineDiscountTotal;
  final String documentDiscountTotal;
  final String taxTotal;
  final String total;
  final List<LinePricing> lines;
  final bool requiresDiscountApproval;

  factory PricingBreakdown.fromJson(Map<String, dynamic> json) {
    return PricingBreakdown(
      currency: stringValue(json, const ['currency', 'Currency']),
      subtotal: decimalValue(json, const ['subtotal', 'Subtotal']),
      lineDiscountTotal: decimalValue(json, const [
        'line_discount_total',
        'LineDiscountTotal',
      ]),
      documentDiscountTotal: decimalValue(json, const [
        'document_discount_total',
        'DocumentDiscountTotal',
      ]),
      taxTotal: decimalValue(json, const ['tax_total', 'TaxTotal']),
      total: decimalValue(json, const ['total', 'Total']),
      lines: jsonMapList(
        pick(json, const ['lines', 'Lines']),
      ).map(LinePricing.fromJson).toList(growable: false),
      requiresDiscountApproval: boolValue(json, const [
        'requires_discount_approval',
        'RequiresDiscountApproval',
      ]),
    );
  }
}
