import 'json_utils.dart';

abstract final class QuotationStatus {
  static const draft = 'Draft';
  static const sent = 'Sent';
  static const confirmed = 'Confirmed';
  static const expired = 'Expired';
  static const cancelled = 'Cancelled';
  static const converted = 'Converted';
}

class QuotationLine {
  const QuotationLine({
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    this.id = '',
    this.uomId = '',
    this.lineDiscountPct = '0',
    this.taxRate = '0',
    this.lineTotal = '0',
  });

  final String id;
  final String productId;
  final String uomId;
  final String quantity;
  final String unitPrice;
  final String lineDiscountPct;
  final String taxRate;
  final String lineTotal;

  factory QuotationLine.fromJson(Map<String, dynamic> json) {
    return QuotationLine(
      id: stringValue(json, const ['id', 'ID']),
      productId: stringValue(json, const ['product_id', 'ProductID']),
      uomId: stringValue(json, const ['uom_id', 'UOMID']),
      quantity: decimalValue(json, const ['quantity', 'Quantity']),
      unitPrice: decimalValue(json, const ['unit_price', 'UnitPrice']),
      lineDiscountPct: decimalValue(json, const [
        'line_discount_pct',
        'LineDiscountPct',
      ]),
      taxRate: decimalValue(json, const ['tax_rate', 'TaxRate']),
      lineTotal: decimalValue(json, const ['line_total', 'LineTotal']),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'ID': id,
    'ProductID': productId,
    if (uomId.isNotEmpty) 'UOMID': uomId,
    'Quantity': quantity,
    'UnitPrice': unitPrice,
    'LineDiscountPct': lineDiscountPct,
    'TaxRate': taxRate,
    'LineTotal': lineTotal,
  };
}

class Quotation {
  const Quotation({
    required this.id,
    required this.tenantId,
    required this.companyId,
    required this.customerId,
    required this.quotationNumber,
    required this.status,
    required this.currency,
    required this.subtotal,
    required this.discountTotal,
    required this.taxTotal,
    required this.total,
    this.issueDate,
    this.validUntil,
    this.lines = const [],
    this.convertedOrderId,
  });

  final String id;
  final String tenantId;
  final String companyId;
  final String customerId;
  final String quotationNumber;
  final String status;
  final DateTime? issueDate;
  final DateTime? validUntil;
  final String currency;
  final String subtotal;
  final String discountTotal;
  final String taxTotal;
  final String total;
  final List<QuotationLine> lines;
  final String? convertedOrderId;

  bool get isExpired => status == QuotationStatus.expired;

  factory Quotation.fromJson(Map<String, dynamic> json) {
    return Quotation(
      id: stringValue(json, const ['id', 'ID']),
      tenantId: stringValue(json, const ['tenant_id', 'TenantID']),
      companyId: stringValue(json, const ['company_id', 'CompanyID']),
      customerId: stringValue(json, const ['customer_id', 'CustomerID']),
      quotationNumber: stringValue(json, const [
        'quotation_number',
        'QuotationNumber',
      ]),
      status: stringValue(json, const ['status', 'Status']),
      issueDate: dateTimeValue(json, const ['issue_date', 'IssueDate']),
      validUntil: dateTimeValue(json, const ['valid_until', 'ValidUntil']),
      currency: stringValue(json, const ['currency', 'Currency']),
      subtotal: decimalValue(json, const ['subtotal', 'Subtotal']),
      discountTotal: decimalValue(json, const [
        'discount_total',
        'DiscountTotal',
      ]),
      taxTotal: decimalValue(json, const ['tax_total', 'TaxTotal']),
      total: decimalValue(json, const ['total', 'Total']),
      lines: jsonMapList(
        pick(json, const ['lines', 'Lines']),
      ).map(QuotationLine.fromJson).toList(growable: false),
      convertedOrderId: optionalString(json, const [
        'converted_order_id',
        'ConvertedOrderID',
      ]),
    );
  }

  Map<String, dynamic> toJson() => {
    'ID': id,
    'TenantID': tenantId,
    'CompanyID': companyId,
    'CustomerID': customerId,
    'QuotationNumber': quotationNumber,
    'Status': status,
    if (issueDate != null) 'IssueDate': formatApiDateTime(issueDate!),
    if (validUntil != null) 'ValidUntil': formatApiDateTime(validUntil!),
    'Currency': currency,
    'Subtotal': subtotal,
    'DiscountTotal': discountTotal,
    'TaxTotal': taxTotal,
    'Total': total,
    'Lines': lines.map((line) => line.toJson()).toList(),
    if (convertedOrderId != null) 'ConvertedOrderID': convertedOrderId,
  };
}

class CreateQuotationRequest {
  const CreateQuotationRequest({
    required this.customerId,
    required this.currency,
    required this.issueDate,
    required this.validUntil,
    required this.lines,
    this.quotationNumber = '',
    this.tenantId,
    this.companyId,
  });

  final String customerId;
  final String currency;
  final DateTime issueDate;
  final DateTime validUntil;
  final List<QuotationLine> lines;
  final String quotationNumber;
  final String? tenantId;
  final String? companyId;

  Map<String, dynamic> toJson() => {
    if (tenantId != null && tenantId!.isNotEmpty) 'TenantID': tenantId,
    if (companyId != null && companyId!.isNotEmpty) 'CompanyID': companyId,
    'CustomerID': customerId,
    'QuotationNumber': quotationNumber,
    'IssueDate': formatApiDateTime(issueDate),
    'ValidUntil': formatApiDateTime(validUntil),
    'Currency': currency,
    'Lines': lines.map((line) => line.toJson()).toList(),
  };
}
