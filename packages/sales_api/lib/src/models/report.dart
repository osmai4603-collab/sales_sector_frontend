import 'json_utils.dart';

class SalesSummary {
  const SalesSummary({
    required this.tenantId,
    required this.companyId,
    required this.amount,
    required this.quantity,
    required this.operational,
    required this.fromDate,
    required this.toDate,
  });

  final String tenantId;
  final String companyId;
  final String amount;
  final String quantity;
  final bool operational;
  final String fromDate;
  final String toDate;

  factory SalesSummary.fromJson(Map<String, dynamic> json) {
    return SalesSummary(
      tenantId: stringValue(json, const ['tenant_id', 'TenantID']),
      companyId: stringValue(json, const ['company_id', 'CompanyID']),
      amount: decimalValue(json, const ['amount', 'Amount']),
      quantity: decimalValue(json, const ['quantity', 'Quantity']),
      operational: boolValue(json, const ['operational', 'Operational']),
      fromDate: stringValue(json, const ['from_date', 'FromDate']),
      toDate: stringValue(json, const ['to_date', 'ToDate']),
    );
  }
}

class FulfillmentBacklog {
  const FulfillmentBacklog({
    required this.tenantId,
    required this.companyId,
    required this.pendingDeliveries,
    required this.pendingInvoices,
    required this.operational,
  });

  final String tenantId;
  final String companyId;
  final int pendingDeliveries;
  final int pendingInvoices;
  final bool operational;

  factory FulfillmentBacklog.fromJson(Map<String, dynamic> json) {
    return FulfillmentBacklog(
      tenantId: stringValue(json, const ['tenant_id', 'TenantID']),
      companyId: stringValue(json, const ['company_id', 'CompanyID']),
      pendingDeliveries: intValue(json, const [
        'pending_deliveries',
        'PendingDeliveries',
      ]),
      pendingInvoices: intValue(json, const [
        'pending_invoices',
        'PendingInvoices',
      ]),
      operational: boolValue(json, const ['operational', 'Operational']),
    );
  }
}

class CommercialAging {
  const CommercialAging({
    required this.tenantId,
    required this.companyId,
    required this.invoiceId,
    required this.openAmount,
    required this.asOf,
    required this.ageDays,
    required this.operational,
    required this.source,
  });

  final String tenantId;
  final String companyId;
  final String invoiceId;
  final String openAmount;
  final String asOf;
  final int ageDays;
  final bool operational;
  final String source;

  factory CommercialAging.fromJson(Map<String, dynamic> json) {
    return CommercialAging(
      tenantId: stringValue(json, const ['tenant_id', 'TenantID']),
      companyId: stringValue(json, const ['company_id', 'CompanyID']),
      invoiceId: stringValue(json, const ['invoice_id', 'InvoiceID']),
      openAmount: decimalValue(json, const ['open_amount', 'OpenAmount']),
      asOf: stringValue(json, const ['as_of', 'AsOf']),
      ageDays: intValue(json, const ['age_days', 'AgeDays']),
      operational: boolValue(json, const ['operational', 'Operational']),
      source: stringValue(json, const ['source', 'Source']),
    );
  }
}

/// Credit exposure snapshot declared by the OpenAPI components.
class CreditExposure {
  const CreditExposure({
    required this.tenantId,
    required this.companyId,
    required this.customerRef,
    required this.currency,
    required this.openArBalance,
    required this.overdueAmount,
    required this.oldestOverdueDays,
    required this.asOf,
    required this.sourceSequence,
  });

  final String tenantId;
  final String companyId;
  final String customerRef;
  final String currency;
  final String openArBalance;
  final String overdueAmount;
  final int oldestOverdueDays;
  final DateTime? asOf;
  final int sourceSequence;

  factory CreditExposure.fromJson(Map<String, dynamic> json) {
    return CreditExposure(
      tenantId: stringValue(json, const ['tenant_id', 'TenantID']),
      companyId: stringValue(json, const ['company_id', 'CompanyID']),
      customerRef: stringValue(json, const ['customer_ref', 'CustomerRef']),
      currency: stringValue(json, const ['currency', 'Currency']),
      openArBalance: decimalValue(json, const [
        'open_ar_balance',
        'OpenARBalance',
      ]),
      overdueAmount: decimalValue(json, const [
        'overdue_amount',
        'OverdueAmount',
      ]),
      oldestOverdueDays: intValue(json, const [
        'oldest_overdue_days',
        'OldestOverdueDays',
      ]),
      asOf: dateTimeValue(json, const ['as_of', 'AsOf']),
      sourceSequence: intValue(json, const [
        'source_sequence',
        'SourceSequence',
      ]),
    );
  }
}
