import '../../core/utils/decimal_money.dart';

class CustomerAddressViewModel {
  const CustomerAddressViewModel({
    this.id,
    required this.addressType,
    required this.line1,
    required this.city,
    required this.countryCode,
    this.postalCode,
    this.isBillingDefault = false,
  });

  final String? id;
  final String addressType;
  final String line1;
  final String city;
  final String countryCode;
  final String? postalCode;
  final bool isBillingDefault;
}

class CustomerViewModel {
  const CustomerViewModel({
    required this.id,
    required this.customerCode,
    required this.customerRef,
    required this.name,
    required this.defaultCurrency,
    required this.paymentTermsDays,
    required this.status,
    this.tenantId,
    this.companyId,
    this.addresses = const [],
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String? tenantId;
  final String? companyId;
  final String customerCode;
  final String customerRef;
  final String name;
  final String defaultCurrency;
  final int paymentTermsDays;
  final String status;
  final List<CustomerAddressViewModel> addresses;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}

class CreateCustomerInput {
  const CreateCustomerInput({
    required this.customerCode,
    required this.customerRef,
    required this.name,
    required this.defaultCurrency,
    this.paymentTermsDays = 0,
    this.tenantId,
    this.companyId,
    this.address,
  });

  final String customerCode;
  final String customerRef;
  final String name;
  final String defaultCurrency;
  final int paymentTermsDays;
  final String? tenantId;
  final String? companyId;
  final CustomerAddressViewModel? address;
}

class SellableItemViewModel {
  const SellableItemViewModel({
    required this.id,
    required this.sku,
    required this.itemRef,
    required this.name,
    required this.itemType,
    required this.baseUomId,
    required this.isSellable,
    this.taxCode,
    this.tenantId,
    this.companyId,
  });

  final String id;
  final String? tenantId;
  final String? companyId;
  final String sku;
  final String itemRef;
  final String name;
  final String itemType;
  final String baseUomId;
  final String? taxCode;
  final bool isSellable;
}

class CreateProductInput {
  const CreateProductInput({
    required this.sku,
    required this.itemRef,
    required this.name,
    required this.itemType,
    required this.baseUomId,
    this.taxCode,
    this.isSellable = true,
    this.tenantId,
    this.companyId,
  });

  final String sku;
  final String itemRef;
  final String name;
  final String itemType;
  final String baseUomId;
  final String? taxCode;
  final bool isSellable;
  final String? tenantId;
  final String? companyId;
}

class PricingLineInputViewModel {
  const PricingLineInputViewModel({
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.lineDiscountPct,
    required this.taxRate,
  });

  final String productId;
  final DecimalMoney quantity;
  final DecimalMoney unitPrice;
  final DecimalMoney lineDiscountPct;
  final DecimalMoney taxRate;
}

class PricingRequestViewModel {
  const PricingRequestViewModel({
    required this.currency,
    required this.lines,
    required this.documentDiscountPct,
    required this.maxRoleDiscountPct,
    this.role,
  });

  final String currency;
  final List<PricingLineInputViewModel> lines;
  final DecimalMoney documentDiscountPct;
  final DecimalMoney maxRoleDiscountPct;
  final String? role;
}

class LinePricingViewModel {
  const LinePricingViewModel({
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.lineDiscount,
    required this.tax,
    required this.net,
    required this.total,
  });

  final String productId;
  final DecimalMoney quantity;
  final DecimalMoney unitPrice;
  final DecimalMoney lineDiscount;
  final DecimalMoney tax;
  final DecimalMoney net;
  final DecimalMoney total;
}

class PricingBreakdownViewModel {
  const PricingBreakdownViewModel({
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
  final DecimalMoney subtotal;
  final DecimalMoney lineDiscountTotal;
  final DecimalMoney documentDiscountTotal;
  final DecimalMoney taxTotal;
  final DecimalMoney total;
  final List<LinePricingViewModel> lines;
  final bool requiresDiscountApproval;
}

class QuotationLineViewModel {
  const QuotationLineViewModel({
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.lineDiscountPct,
    required this.taxRate,
    required this.lineTotal,
    this.id,
    this.uomId,
  });

  final String? id;
  final String productId;
  final String? uomId;
  final DecimalMoney quantity;
  final DecimalMoney unitPrice;
  final DecimalMoney lineDiscountPct;
  final DecimalMoney taxRate;
  final DecimalMoney lineTotal;
}

class QuotationViewModel {
  const QuotationViewModel({
    required this.id,
    required this.customerId,
    required this.quotationNumber,
    required this.status,
    required this.currency,
    required this.subtotal,
    required this.discountTotal,
    required this.taxTotal,
    required this.total,
    required this.lines,
    this.issueDate,
    this.validUntil,
    this.convertedOrderId,
  });

  final String id;
  final String customerId;
  final String quotationNumber;
  final String status;
  final DateTime? issueDate;
  final DateTime? validUntil;
  final String currency;
  final DecimalMoney subtotal;
  final DecimalMoney discountTotal;
  final DecimalMoney taxTotal;
  final DecimalMoney total;
  final List<QuotationLineViewModel> lines;
  final String? convertedOrderId;
}

class CreateQuotationInput {
  const CreateQuotationInput({
    required this.customerId,
    required this.currency,
    required this.issueDate,
    required this.validUntil,
    required this.lines,
    this.quotationNumber,
    this.tenantId,
    this.companyId,
  });

  final String customerId;
  final String currency;
  final DateTime issueDate;
  final DateTime validUntil;
  final List<QuotationLineViewModel> lines;
  final String? quotationNumber;
  final String? tenantId;
  final String? companyId;
}

class OrderLineViewModel {
  const OrderLineViewModel({
    required this.productId,
    required this.orderedQuantity,
    required this.unitPrice,
    required this.deliveredQuantity,
    required this.invoicedQuantity,
    required this.lineDiscountPct,
    required this.taxRate,
    required this.netAmount,
    this.id,
    this.uomId,
    this.taxCode,
  });

  final String? id;
  final String productId;
  final String? uomId;
  final DecimalMoney orderedQuantity;
  final DecimalMoney deliveredQuantity;
  final DecimalMoney invoicedQuantity;
  final DecimalMoney unitPrice;
  final DecimalMoney lineDiscountPct;
  final DecimalMoney taxRate;
  final String? taxCode;
  final DecimalMoney netAmount;
}

class OrderApprovalViewModel {
  const OrderApprovalViewModel({
    this.id,
    required this.approvalType,
    required this.status,
    required this.requestedBy,
    this.decidedBy,
  });

  final String? id;
  final String approvalType;
  final String status;
  final String requestedBy;
  final String? decidedBy;
}

class SalesOrderViewModel {
  const SalesOrderViewModel({
    required this.id,
    required this.customerId,
    required this.orderNumber,
    required this.currency,
    required this.orderStatus,
    required this.fulfillmentStatus,
    required this.invoicingStatus,
    required this.paymentStatus,
    required this.invoicingPolicy,
    required this.version,
    required this.subtotal,
    required this.discountTotal,
    required this.taxTotal,
    required this.total,
    required this.lines,
    required this.approvals,
    required this.snapshotLocked,
  });

  final String id;
  final String customerId;
  final String orderNumber;
  final String currency;
  final String orderStatus;
  final String fulfillmentStatus;
  final String invoicingStatus;
  final String paymentStatus;
  final String invoicingPolicy;
  final int version;
  final DecimalMoney subtotal;
  final DecimalMoney discountTotal;
  final DecimalMoney taxTotal;
  final DecimalMoney total;
  final List<OrderLineViewModel> lines;
  final List<OrderApprovalViewModel> approvals;
  final bool snapshotLocked;
}

class DeliveryLineViewModel {
  const DeliveryLineViewModel({
    required this.orderLineId,
    required this.quantity,
    this.id,
  });

  final String? id;
  final String orderLineId;
  final DecimalMoney quantity;
}

class DeliveryViewModel {
  const DeliveryViewModel({
    required this.orderId,
    required this.lines,
    this.id,
    this.deliveryNumber,
    this.status,
  });

  final String? id;
  final String orderId;
  final String? deliveryNumber;
  final String? status;
  final List<DeliveryLineViewModel> lines;
}

class InvoiceLineViewModel {
  const InvoiceLineViewModel({
    required this.orderLineId,
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.discount,
    required this.tax,
    required this.netAmount,
    this.id,
  });

  final String? id;
  final String orderLineId;
  final String productId;
  final DecimalMoney quantity;
  final DecimalMoney unitPrice;
  final DecimalMoney discount;
  final DecimalMoney tax;
  final DecimalMoney netAmount;
}

class SalesInvoiceViewModel {
  const SalesInvoiceViewModel({
    required this.id,
    required this.customerId,
    required this.orderId,
    required this.currency,
    required this.commercialStatus,
    required this.accountingStatus,
    required this.subtotal,
    required this.discountTotal,
    required this.taxTotal,
    required this.total,
    required this.lines,
    this.invoiceNumber,
    this.createdBy = '',
  });

  final String id;
  final String customerId;
  final String orderId;
  final String? invoiceNumber;
  final String createdBy;
  final String currency;
  final String commercialStatus;
  final String accountingStatus;
  final DecimalMoney subtotal;
  final DecimalMoney discountTotal;
  final DecimalMoney taxTotal;
  final DecimalMoney total;
  final List<InvoiceLineViewModel> lines;
}

class InvoiceAdjustmentLineViewModel {
  const InvoiceAdjustmentLineViewModel({
    required this.invoiceLineId,
    required this.quantity,
  });

  final String invoiceLineId;
  final DecimalMoney quantity;
}

class PaymentAllocationViewModel {
  const PaymentAllocationViewModel({
    required this.invoiceId,
    required this.allocatedAmount,
    this.id,
  });

  final String? id;
  final String invoiceId;
  final DecimalMoney allocatedAmount;
}

class PaymentViewModel {
  const PaymentViewModel({
    required this.id,
    required this.customerId,
    required this.paymentType,
    required this.amount,
    required this.currency,
    required this.allocations,
    this.idempotencyKey,
  });

  final String id;
  final String customerId;
  final String paymentType;
  final DecimalMoney amount;
  final String currency;
  final String? idempotencyKey;
  final List<PaymentAllocationViewModel> allocations;
}

class RefundViewModel {
  const RefundViewModel({
    required this.id,
    required this.customerId,
    required this.paymentId,
    required this.amount,
    required this.reason,
    this.creditNoteId,
  });

  final String id;
  final String customerId;
  final String paymentId;
  final String? creditNoteId;
  final DecimalMoney amount;
  final String reason;
}

class ReturnLineViewModel {
  const ReturnLineViewModel({
    required this.quantity,
    required this.unitPrice,
    required this.discount,
    required this.taxRate,
    required this.netAmount,
    this.id,
    this.invoiceLineId,
    this.orderLineId,
  });

  final String? id;
  final String? invoiceLineId;
  final String? orderLineId;
  final DecimalMoney quantity;
  final DecimalMoney unitPrice;
  final DecimalMoney discount;
  final DecimalMoney taxRate;
  final DecimalMoney netAmount;
}

class SalesReturnViewModel {
  const SalesReturnViewModel({
    required this.id,
    required this.status,
    required this.reason,
    required this.lines,
    this.originalInvoiceId,
    this.deliveryId,
    this.returnNumber,
  });

  final String id;
  final String? originalInvoiceId;
  final String? deliveryId;
  final String? returnNumber;
  final String status;
  final String reason;
  final List<ReturnLineViewModel> lines;
}

class SalesSummaryViewModel {
  const SalesSummaryViewModel({
    required this.amount,
    required this.quantity,
    required this.operational,
    required this.fromDate,
    required this.toDate,
  });

  final DecimalMoney amount;
  final DecimalMoney quantity;
  final bool operational;
  final String fromDate;
  final String toDate;
}

class CommercialAgingViewModel {
  const CommercialAgingViewModel({
    required this.invoiceId,
    required this.openAmount,
    required this.asOf,
    required this.ageDays,
    required this.operational,
  });

  final String invoiceId;
  final DecimalMoney openAmount;
  final String asOf;
  final int ageDays;
  final bool operational;
}
