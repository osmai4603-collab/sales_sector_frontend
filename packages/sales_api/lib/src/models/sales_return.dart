import 'json_utils.dart';

abstract final class ReturnStatus {
  static const requested = 'Requested';
  static const approved = 'Approved';
  static const inspected = 'Inspected';
  static const completed = 'Completed';
  static const rejected = 'Rejected';
}

class ReturnLine {
  const ReturnLine({
    required this.quantity,
    this.id = '',
    this.invoiceLineId = '',
    this.orderLineId = '',
    this.unitPrice = '0',
    this.discount = '0',
    this.taxRate = '0',
    this.netAmount = '0',
  });

  final String id;
  final String invoiceLineId;
  final String orderLineId;
  final String quantity;
  final String unitPrice;
  final String discount;
  final String taxRate;
  final String netAmount;

  factory ReturnLine.fromJson(Map<String, dynamic> json) {
    return ReturnLine(
      id: stringValue(json, const ['id', 'ID']),
      invoiceLineId: stringValue(json, const [
        'invoice_line_id',
        'InvoiceLineID',
      ]),
      orderLineId: stringValue(json, const ['order_line_id', 'OrderLineID']),
      quantity: decimalValue(json, const ['quantity', 'Quantity']),
      unitPrice: decimalValue(json, const ['unit_price', 'UnitPrice']),
      discount: decimalValue(json, const ['discount', 'Discount']),
      taxRate: decimalValue(json, const ['tax_rate', 'TaxRate']),
      netAmount: decimalValue(json, const ['net_amount', 'NetAmount']),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    if (invoiceLineId.isNotEmpty) 'invoice_line_id': invoiceLineId,
    if (orderLineId.isNotEmpty) 'order_line_id': orderLineId,
    'quantity': quantity,
    'unit_price': unitPrice,
    'discount': discount,
    'tax_rate': taxRate,
    'net_amount': netAmount,
  };
}

class SalesReturn {
  const SalesReturn({
    required this.reason,
    required this.lines,
    this.id = '',
    this.tenantId = '',
    this.companyId = '',
    this.originalInvoiceId = '',
    this.deliveryId = '',
    this.returnNumber = '',
    this.status = ReturnStatus.requested,
  });

  final String id;
  final String tenantId;
  final String companyId;
  final String originalInvoiceId;
  final String deliveryId;
  final String returnNumber;
  final String status;
  final String reason;
  final List<ReturnLine> lines;

  factory SalesReturn.fromJson(Map<String, dynamic> json) {
    return SalesReturn(
      id: stringValue(json, const ['id', 'ID']),
      tenantId: stringValue(json, const ['tenant_id', 'TenantID']),
      companyId: stringValue(json, const ['company_id', 'CompanyID']),
      originalInvoiceId: stringValue(json, const [
        'original_invoice_id',
        'OriginalInvoiceID',
      ]),
      deliveryId: stringValue(json, const ['delivery_id', 'DeliveryID']),
      returnNumber: stringValue(json, const ['return_number', 'ReturnNumber']),
      status: stringValue(json, const [
        'status',
        'Status',
      ], fallback: ReturnStatus.requested),
      reason: stringValue(json, const ['reason', 'Reason']),
      lines: jsonMapList(
        pick(json, const ['lines', 'Lines']),
      ).map(ReturnLine.fromJson).toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    if (tenantId.isNotEmpty) 'tenant_id': tenantId,
    if (companyId.isNotEmpty) 'company_id': companyId,
    if (originalInvoiceId.isNotEmpty) 'original_invoice_id': originalInvoiceId,
    if (deliveryId.isNotEmpty) 'delivery_id': deliveryId,
    if (returnNumber.isNotEmpty) 'return_number': returnNumber,
    'status': status,
    'reason': reason,
    'lines': lines.map((line) => line.toJson()).toList(),
  };
}
