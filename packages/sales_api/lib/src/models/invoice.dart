import 'json_utils.dart';

abstract final class CommercialStatus {
  static const draft = 'DRAFT';
  static const approved = 'APPROVED';
  static const commercialPosted = 'COMMERCIAL_POSTED';
  static const cancelled = 'CANCELLED';
  static const credited = 'CREDITED';
}

abstract final class AccountingStatus {
  static const pending = 'PENDING';
  static const accepted = 'ACCEPTED';
  static const posted = 'POSTED';
  static const partiallyPosted = 'PARTIALLY_POSTED';
  static const rejected = 'REJECTED';
  static const reconciliationRequired = 'RECONCILIATION_REQUIRED';
}

class InvoiceLine {
  const InvoiceLine({
    required this.orderLineId,
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    this.id = '',
    this.discount = '0',
    this.tax = '0',
    this.netAmount = '0',
  });

  final String id;
  final String orderLineId;
  final String productId;
  final String quantity;
  final String unitPrice;
  final String discount;
  final String tax;
  final String netAmount;

  factory InvoiceLine.fromJson(Map<String, dynamic> json) {
    return InvoiceLine(
      id: stringValue(json, const ['id', 'ID']),
      orderLineId: stringValue(json, const ['order_line_id', 'OrderLineID']),
      productId: stringValue(json, const ['product_id', 'ProductID']),
      quantity: decimalValue(json, const ['quantity', 'Quantity']),
      unitPrice: decimalValue(json, const ['unit_price', 'UnitPrice']),
      discount: decimalValue(json, const ['discount', 'Discount']),
      tax: decimalValue(json, const ['tax', 'Tax']),
      netAmount: decimalValue(json, const ['net_amount', 'NetAmount']),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    'order_line_id': orderLineId,
    'product_id': productId,
    'quantity': quantity,
    'unit_price': unitPrice,
    'discount': discount,
    'tax': tax,
    'net_amount': netAmount,
  };
}

class SalesInvoice {
  const SalesInvoice({
    required this.customerId,
    required this.orderId,
    required this.currency,
    required this.lines,
    this.id = '',
    this.tenantId = '',
    this.companyId = '',
    this.invoiceNumber = '',
    this.commercialStatus = CommercialStatus.draft,
    this.accountingStatus = AccountingStatus.pending,
    this.subtotal = '0',
    this.discountTotal = '0',
    this.taxTotal = '0',
    this.total = '0',
    this.createdBy = '',
    this.postedBy = '',
    this.postedSnapshot,
  });

  final String id;
  final String tenantId;
  final String companyId;
  final String customerId;
  final String orderId;
  final String invoiceNumber;
  final String currency;
  final String commercialStatus;
  final String accountingStatus;
  final String subtotal;
  final String discountTotal;
  final String taxTotal;
  final String total;
  final List<InvoiceLine> lines;
  final String createdBy;
  final String postedBy;
  final String? postedSnapshot;

  factory SalesInvoice.fromJson(Map<String, dynamic> json) {
    return SalesInvoice(
      id: stringValue(json, const ['id', 'ID']),
      tenantId: stringValue(json, const ['tenant_id', 'TenantID']),
      companyId: stringValue(json, const ['company_id', 'CompanyID']),
      customerId: stringValue(json, const ['customer_id', 'CustomerID']),
      orderId: stringValue(json, const ['order_id', 'OrderID']),
      invoiceNumber: stringValue(json, const [
        'invoice_number',
        'InvoiceNumber',
      ]),
      currency: stringValue(json, const ['currency', 'Currency']),
      commercialStatus: stringValue(json, const [
        'commercial_status',
        'CommercialStatus',
      ], fallback: CommercialStatus.draft),
      accountingStatus: stringValue(json, const [
        'accounting_status',
        'AccountingStatus',
      ], fallback: AccountingStatus.pending),
      subtotal: decimalValue(json, const ['subtotal', 'Subtotal']),
      discountTotal: decimalValue(json, const [
        'discount_total',
        'DiscountTotal',
      ]),
      taxTotal: decimalValue(json, const ['tax_total', 'TaxTotal']),
      total: decimalValue(json, const ['total', 'Total']),
      lines: jsonMapList(
        pick(json, const ['lines', 'Lines']),
      ).map(InvoiceLine.fromJson).toList(growable: false),
      createdBy: stringValue(json, const ['created_by', 'CreatedBy']),
      postedBy: stringValue(json, const ['posted_by', 'PostedBy']),
      postedSnapshot: optionalString(json, const [
        'posted_snapshot',
        'PostedSnapshot',
      ]),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    if (tenantId.isNotEmpty) 'tenant_id': tenantId,
    if (companyId.isNotEmpty) 'company_id': companyId,
    'customer_id': customerId,
    'order_id': orderId,
    if (invoiceNumber.isNotEmpty) 'invoice_number': invoiceNumber,
    'currency': currency,
    'commercial_status': commercialStatus,
    'accounting_status': accountingStatus,
    'subtotal': subtotal,
    'discount_total': discountTotal,
    'tax_total': taxTotal,
    'total': total,
    'lines': lines.map((line) => line.toJson()).toList(),
    if (createdBy.isNotEmpty) 'created_by': createdBy,
    if (postedBy.isNotEmpty) 'posted_by': postedBy,
  };
}

class InvoiceAdjustmentLine {
  const InvoiceAdjustmentLine({
    required this.invoiceLineId,
    required this.quantity,
  });

  final String invoiceLineId;
  final String quantity;

  factory InvoiceAdjustmentLine.fromJson(Map<String, dynamic> json) {
    return InvoiceAdjustmentLine(
      invoiceLineId: stringValue(json, const [
        'invoice_line_id',
        'InvoiceLineID',
      ]),
      quantity: decimalValue(json, const ['quantity', 'Quantity']),
    );
  }

  Map<String, dynamic> toJson() => {
    'invoice_line_id': invoiceLineId,
    'quantity': quantity,
  };
}

class CreditNote {
  const CreditNote({
    required this.customerId,
    required this.originalInvoiceId,
    required this.currency,
    required this.lines,
    this.id = '',
    this.tenantId = '',
    this.companyId = '',
    this.creditNoteNumber = '',
    this.commercialStatus = CommercialStatus.draft,
    this.total = '0',
  });

  final String id;
  final String tenantId;
  final String companyId;
  final String customerId;
  final String originalInvoiceId;
  final String creditNoteNumber;
  final String currency;
  final String commercialStatus;
  final String total;
  final List<InvoiceAdjustmentLine> lines;

  factory CreditNote.fromJson(Map<String, dynamic> json) {
    return CreditNote(
      id: stringValue(json, const ['id', 'ID']),
      tenantId: stringValue(json, const ['tenant_id', 'TenantID']),
      companyId: stringValue(json, const ['company_id', 'CompanyID']),
      customerId: stringValue(json, const ['customer_id', 'CustomerID']),
      originalInvoiceId: stringValue(json, const [
        'original_invoice_id',
        'OriginalInvoiceID',
      ]),
      creditNoteNumber: stringValue(json, const [
        'credit_note_number',
        'CreditNoteNumber',
      ]),
      currency: stringValue(json, const ['currency', 'Currency']),
      commercialStatus: stringValue(json, const [
        'commercial_status',
        'CommercialStatus',
      ], fallback: CommercialStatus.draft),
      total: decimalValue(json, const ['total', 'Total']),
      lines: jsonMapList(
        pick(json, const ['lines', 'Lines']),
      ).map(InvoiceAdjustmentLine.fromJson).toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    if (tenantId.isNotEmpty) 'tenant_id': tenantId,
    if (companyId.isNotEmpty) 'company_id': companyId,
    'customer_id': customerId,
    'original_invoice_id': originalInvoiceId,
    if (creditNoteNumber.isNotEmpty) 'credit_note_number': creditNoteNumber,
    'currency': currency,
    'commercial_status': commercialStatus,
    'total': total,
    'lines': lines.map((line) => line.toJson()).toList(),
  };
}

class DebitNote {
  const DebitNote({
    required this.customerId,
    required this.originalInvoiceId,
    required this.currency,
    required this.lines,
    this.id = '',
    this.tenantId = '',
    this.companyId = '',
    this.debitNoteNumber = '',
    this.commercialStatus = CommercialStatus.draft,
    this.total = '0',
  });

  final String id;
  final String tenantId;
  final String companyId;
  final String customerId;
  final String originalInvoiceId;
  final String debitNoteNumber;
  final String currency;
  final String commercialStatus;
  final String total;
  final List<InvoiceAdjustmentLine> lines;

  factory DebitNote.fromJson(Map<String, dynamic> json) {
    return DebitNote(
      id: stringValue(json, const ['id', 'ID']),
      tenantId: stringValue(json, const ['tenant_id', 'TenantID']),
      companyId: stringValue(json, const ['company_id', 'CompanyID']),
      customerId: stringValue(json, const ['customer_id', 'CustomerID']),
      originalInvoiceId: stringValue(json, const [
        'original_invoice_id',
        'OriginalInvoiceID',
      ]),
      debitNoteNumber: stringValue(json, const [
        'debit_note_number',
        'DebitNoteNumber',
      ]),
      currency: stringValue(json, const ['currency', 'Currency']),
      commercialStatus: stringValue(json, const [
        'commercial_status',
        'CommercialStatus',
      ], fallback: CommercialStatus.draft),
      total: decimalValue(json, const ['total', 'Total']),
      lines: jsonMapList(
        pick(json, const ['lines', 'Lines']),
      ).map(InvoiceAdjustmentLine.fromJson).toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    if (tenantId.isNotEmpty) 'tenant_id': tenantId,
    if (companyId.isNotEmpty) 'company_id': companyId,
    'customer_id': customerId,
    'original_invoice_id': originalInvoiceId,
    if (debitNoteNumber.isNotEmpty) 'debit_note_number': debitNoteNumber,
    'currency': currency,
    'commercial_status': commercialStatus,
    'total': total,
    'lines': lines.map((line) => line.toJson()).toList(),
  };
}

class CreateInvoiceRequest {
  const CreateInvoiceRequest({required this.invoice, required this.policy});

  final SalesInvoice invoice;
  final String policy;

  Map<String, dynamic> toJson() => {
    'invoice': invoice.toJson(),
    'policy': policy,
  };
}

class ApproveInvoiceRequest {
  const ApproveInvoiceRequest(this.approverId);

  final String approverId;

  Map<String, dynamic> toJson() => {'approver_id': approverId};
}

class CreateCreditNoteRequest {
  const CreateCreditNoteRequest({
    required this.creditNote,
    required this.original,
  });

  final CreditNote creditNote;
  final SalesInvoice original;

  Map<String, dynamic> toJson() => {
    'credit_note': creditNote.toJson(),
    'original': original.toJson(),
  };
}
