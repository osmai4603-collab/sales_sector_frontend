import 'json_utils.dart';

abstract final class OrderStatus {
  static const draft = 'Draft';
  static const pending = 'Pending';
  static const confirmed = 'Confirmed';
  static const closed = 'Closed';
  static const cancelled = 'Cancelled';
}

abstract final class FulfillmentStatus {
  static const notStarted = 'Not Started';
  static const partial = 'Partial';
  static const completed = 'Completed';
}

abstract final class InvoicingStatus {
  static const notInvoiced = 'Not Invoiced';
  static const partial = 'Partial';
  static const fullyInvoiced = 'Fully Invoiced';
}

abstract final class PaymentStatus {
  static const unpaid = 'Unpaid';
  static const partial = 'Partial';
  static const paid = 'Paid';
}

abstract final class InvoicingPolicy {
  static const ordered = 'ORDERED';
  static const delivered = 'DELIVERED';
}

class OrderLine {
  const OrderLine({
    required this.productId,
    required this.orderedQuantity,
    required this.unitPrice,
    this.id = '',
    this.uomId = '',
    this.deliveredQuantity = '0',
    this.invoicedQuantity = '0',
    this.lineDiscountPct = '0',
    this.taxRate = '0',
    this.taxCode = '',
    this.netAmount = '0',
  });

  final String id;
  final String productId;
  final String uomId;
  final String orderedQuantity;
  final String deliveredQuantity;
  final String invoicedQuantity;
  final String unitPrice;
  final String lineDiscountPct;
  final String taxRate;
  final String taxCode;
  final String netAmount;

  factory OrderLine.fromJson(Map<String, dynamic> json) {
    return OrderLine(
      id: stringValue(json, const ['id', 'ID']),
      productId: stringValue(json, const ['product_id', 'ProductID']),
      uomId: stringValue(json, const ['uom_id', 'UOMID']),
      orderedQuantity: decimalValue(json, const [
        'ordered_quantity',
        'OrderedQuantity',
      ]),
      deliveredQuantity: decimalValue(json, const [
        'delivered_quantity',
        'DeliveredQuantity',
      ]),
      invoicedQuantity: decimalValue(json, const [
        'invoiced_quantity',
        'InvoicedQuantity',
      ]),
      unitPrice: decimalValue(json, const ['unit_price', 'UnitPrice']),
      lineDiscountPct: decimalValue(json, const [
        'line_discount_pct',
        'LineDiscountPct',
      ]),
      taxRate: decimalValue(json, const ['tax_rate', 'TaxRate']),
      taxCode: stringValue(json, const ['tax_code', 'TaxCode']),
      netAmount: decimalValue(json, const ['net_amount', 'NetAmount']),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    'product_id': productId,
    if (uomId.isNotEmpty) 'uom_id': uomId,
    'ordered_quantity': orderedQuantity,
    'delivered_quantity': deliveredQuantity,
    'invoiced_quantity': invoicedQuantity,
    'unit_price': unitPrice,
    'line_discount_pct': lineDiscountPct,
    'tax_rate': taxRate,
    'tax_code': taxCode,
    'net_amount': netAmount,
  };
}

class OrderApproval {
  const OrderApproval({
    this.id = '',
    this.approvalType = '',
    this.status = '',
    this.requestedBy = '',
    this.decidedBy = '',
  });

  final String id;
  final String approvalType;
  final String status;
  final String requestedBy;
  final String decidedBy;

  factory OrderApproval.fromJson(Map<String, dynamic> json) {
    return OrderApproval(
      id: stringValue(json, const ['id', 'ID']),
      approvalType: stringValue(json, const ['approval_type', 'ApprovalType']),
      status: stringValue(json, const ['status', 'Status']),
      requestedBy: stringValue(json, const ['requested_by', 'RequestedBy']),
      decidedBy: stringValue(json, const ['decided_by', 'DecidedBy']),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    'approval_type': approvalType,
    'status': status,
    'requested_by': requestedBy,
    'decided_by': decidedBy,
  };
}

class SalesOrder {
  const SalesOrder({
    required this.customerId,
    required this.currency,
    required this.invoicingPolicy,
    required this.lines,
    this.id = '',
    this.tenantId = '',
    this.companyId = '',
    this.orderNumber = '',
    this.orderStatus = OrderStatus.draft,
    this.fulfillmentStatus = FulfillmentStatus.notStarted,
    this.invoicingStatus = InvoicingStatus.notInvoiced,
    this.paymentStatus = PaymentStatus.unpaid,
    this.version = 1,
    this.subtotal = '0',
    this.discountTotal = '0',
    this.taxTotal = '0',
    this.total = '0',
    this.approvals = const [],
    this.snapshotLocked = false,
  });

  final String id;
  final String tenantId;
  final String companyId;
  final String customerId;
  final String orderNumber;
  final String currency;
  final String orderStatus;
  final String fulfillmentStatus;
  final String invoicingStatus;
  final String paymentStatus;
  final String invoicingPolicy;
  final int version;
  final String subtotal;
  final String discountTotal;
  final String taxTotal;
  final String total;
  final List<OrderLine> lines;
  final List<OrderApproval> approvals;
  final bool snapshotLocked;

  factory SalesOrder.fromJson(Map<String, dynamic> json) {
    return SalesOrder(
      id: stringValue(json, const ['id', 'ID']),
      tenantId: stringValue(json, const ['tenant_id', 'TenantID']),
      companyId: stringValue(json, const ['company_id', 'CompanyID']),
      customerId: stringValue(json, const ['customer_id', 'CustomerID']),
      orderNumber: stringValue(json, const ['order_number', 'OrderNumber']),
      currency: stringValue(json, const ['currency', 'Currency']),
      orderStatus: stringValue(json, const [
        'order_status',
        'OrderStatus',
      ], fallback: OrderStatus.draft),
      fulfillmentStatus: stringValue(json, const [
        'fulfillment_status',
        'FulfillmentStatus',
      ], fallback: FulfillmentStatus.notStarted),
      invoicingStatus: stringValue(json, const [
        'invoicing_status',
        'InvoicingStatus',
      ], fallback: InvoicingStatus.notInvoiced),
      paymentStatus: stringValue(json, const [
        'payment_status',
        'PaymentStatus',
      ], fallback: PaymentStatus.unpaid),
      invoicingPolicy: stringValue(json, const [
        'invoicing_policy',
        'InvoicingPolicy',
      ], fallback: InvoicingPolicy.ordered),
      version: intValue(json, const ['version', 'Version'], fallback: 1),
      subtotal: decimalValue(json, const ['subtotal', 'Subtotal']),
      discountTotal: decimalValue(json, const [
        'discount_total',
        'DiscountTotal',
      ]),
      taxTotal: decimalValue(json, const ['tax_total', 'TaxTotal']),
      total: decimalValue(json, const ['total', 'Total']),
      lines: jsonMapList(
        pick(json, const ['lines', 'Lines']),
      ).map(OrderLine.fromJson).toList(growable: false),
      approvals: jsonMapList(
        pick(json, const ['approvals', 'Approvals']),
      ).map(OrderApproval.fromJson).toList(growable: false),
      snapshotLocked: boolValue(json, const [
        'snapshot_locked',
        'SnapshotLocked',
      ]),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    if (tenantId.isNotEmpty) 'tenant_id': tenantId,
    if (companyId.isNotEmpty) 'company_id': companyId,
    'customer_id': customerId,
    if (orderNumber.isNotEmpty) 'order_number': orderNumber,
    'currency': currency,
    'order_status': orderStatus,
    'fulfillment_status': fulfillmentStatus,
    'invoicing_status': invoicingStatus,
    'payment_status': paymentStatus,
    'invoicing_policy': invoicingPolicy,
    'version': version,
    'subtotal': subtotal,
    'discount_total': discountTotal,
    'tax_total': taxTotal,
    'total': total,
    'lines': lines.map((line) => line.toJson()).toList(),
    'approvals': approvals.map((approval) => approval.toJson()).toList(),
    'snapshot_locked': snapshotLocked,
  };
}

class ApproveOrderRequest {
  const ApproveOrderRequest({
    required this.approvalType,
    required this.requestedBy,
    required this.decidedBy,
  });

  final String approvalType;
  final String requestedBy;
  final String decidedBy;

  Map<String, dynamic> toJson() => {
    'approval_type': approvalType,
    'requested_by': requestedBy,
    'decided_by': decidedBy,
  };
}
