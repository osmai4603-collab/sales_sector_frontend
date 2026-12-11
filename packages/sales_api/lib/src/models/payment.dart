import 'json_utils.dart';

abstract final class PaymentType {
  static const payment = 'PAYMENT';
  static const advance = 'ADVANCE';
}

class PaymentAllocation {
  const PaymentAllocation({
    required this.invoiceId,
    required this.allocatedAmount,
    this.id = '',
  });

  final String id;
  final String invoiceId;
  final String allocatedAmount;

  factory PaymentAllocation.fromJson(Map<String, dynamic> json) {
    return PaymentAllocation(
      id: stringValue(json, const ['id', 'ID']),
      invoiceId: stringValue(json, const ['invoice_id', 'InvoiceID']),
      allocatedAmount: decimalValue(json, const [
        'allocated_amount',
        'AllocatedAmount',
      ]),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    'invoice_id': invoiceId,
    'allocated_amount': allocatedAmount,
  };
}

class Payment {
  const Payment({
    required this.customerId,
    required this.amount,
    required this.currency,
    this.id = '',
    this.tenantId = '',
    this.companyId = '',
    this.paymentType = PaymentType.payment,
    this.idempotencyKey = '',
    this.allocations = const [],
  });

  final String id;
  final String tenantId;
  final String companyId;
  final String customerId;
  final String paymentType;
  final String amount;
  final String currency;
  final String idempotencyKey;
  final List<PaymentAllocation> allocations;

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: stringValue(json, const ['id', 'ID']),
      tenantId: stringValue(json, const ['tenant_id', 'TenantID']),
      companyId: stringValue(json, const ['company_id', 'CompanyID']),
      customerId: stringValue(json, const ['customer_id', 'CustomerID']),
      paymentType: stringValue(json, const [
        'payment_type',
        'PaymentType',
      ], fallback: PaymentType.payment),
      amount: decimalValue(json, const ['amount', 'Amount']),
      currency: stringValue(json, const ['currency', 'Currency']),
      idempotencyKey: stringValue(json, const [
        'idempotency_key',
        'IdempotencyKey',
      ]),
      allocations: jsonMapList(
        pick(json, const ['allocations', 'Allocations']),
      ).map(PaymentAllocation.fromJson).toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    if (tenantId.isNotEmpty) 'tenant_id': tenantId,
    if (companyId.isNotEmpty) 'company_id': companyId,
    'customer_id': customerId,
    'payment_type': paymentType,
    'amount': amount,
    'currency': currency,
    'idempotency_key': idempotencyKey,
    'allocations': allocations.map((item) => item.toJson()).toList(),
  };
}

class AllocatePaymentRequest {
  const AllocatePaymentRequest({
    required this.invoiceId,
    required this.amount,
    this.allocationId,
  });

  final String invoiceId;
  final String amount;
  final String? allocationId;

  Map<String, dynamic> toJson() => {
    'invoice_id': invoiceId,
    'amount': amount,
    if (allocationId != null && allocationId!.isNotEmpty)
      'allocation_id': allocationId,
  };
}

class Refund {
  const Refund({
    required this.customerId,
    required this.paymentId,
    required this.amount,
    this.id = '',
    this.tenantId = '',
    this.companyId = '',
    this.creditNoteId = '',
    this.reason = '',
  });

  final String id;
  final String tenantId;
  final String companyId;
  final String customerId;
  final String paymentId;
  final String creditNoteId;
  final String amount;
  final String reason;

  factory Refund.fromJson(Map<String, dynamic> json) {
    return Refund(
      id: stringValue(json, const ['id', 'ID']),
      tenantId: stringValue(json, const ['tenant_id', 'TenantID']),
      companyId: stringValue(json, const ['company_id', 'CompanyID']),
      customerId: stringValue(json, const ['customer_id', 'CustomerID']),
      paymentId: stringValue(json, const ['payment_id', 'PaymentID']),
      creditNoteId: stringValue(json, const ['credit_note_id', 'CreditNoteID']),
      amount: decimalValue(json, const ['amount', 'Amount']),
      reason: stringValue(json, const ['reason', 'Reason']),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    if (tenantId.isNotEmpty) 'tenant_id': tenantId,
    if (companyId.isNotEmpty) 'company_id': companyId,
    'customer_id': customerId,
    'payment_id': paymentId,
    'credit_note_id': creditNoteId,
    'amount': amount,
    'reason': reason,
  };
}
