import 'package:sales_api/sales_api.dart';

import '../models/view_models.dart';
import 'decimal_mapper.dart';

class InvoicingMapper {
  const InvoicingMapper._();

  static InvoiceLineViewModel lineFromApi(InvoiceLine api) {
    return InvoiceLineViewModel(
      id: api.id.isEmpty ? null : api.id,
      orderLineId: api.orderLineId,
      productId: api.productId,
      quantity: decimalFromApi(api.quantity, places: 6),
      unitPrice: decimalFromApi(api.unitPrice, places: 6),
      discount: decimalFromApi(api.discount, places: 6),
      tax: decimalFromApi(api.tax, places: 6),
      netAmount: decimalFromApi(api.netAmount, places: 6),
    );
  }

  static SalesInvoiceViewModel fromApi(SalesInvoice api) {
    return SalesInvoiceViewModel(
      id: api.id,
      customerId: api.customerId,
      orderId: api.orderId,
      invoiceNumber: api.invoiceNumber.isEmpty ? null : api.invoiceNumber,
      createdBy: api.createdBy,
      currency: api.currency,
      commercialStatus: api.commercialStatus,
      accountingStatus: api.accountingStatus,
      subtotal: decimalFromApi(api.subtotal, places: 6),
      discountTotal: decimalFromApi(api.discountTotal, places: 6),
      taxTotal: decimalFromApi(api.taxTotal, places: 6),
      total: decimalFromApi(api.total, places: 6),
      lines: api.lines.map(lineFromApi).toList(growable: false),
    );
  }

  static CreateInvoiceRequest toRequest({
    required SalesInvoiceViewModel invoice,
    required String policy,
  }) {
    return CreateInvoiceRequest(
      policy: policy,
      invoice: SalesInvoice(
        id: invoice.id,
        customerId: invoice.customerId,
        orderId: invoice.orderId,
        invoiceNumber: invoice.invoiceNumber ?? '',
        currency: invoice.currency,
        commercialStatus: invoice.commercialStatus,
        accountingStatus: invoice.accountingStatus,
        subtotal: decimalToApi(invoice.subtotal),
        discountTotal: decimalToApi(invoice.discountTotal),
        taxTotal: decimalToApi(invoice.taxTotal),
        total: decimalToApi(invoice.total),
        lines: invoice.lines
            .map(
              (line) => InvoiceLine(
                id: line.id ?? '',
                orderLineId: line.orderLineId,
                productId: line.productId,
                quantity: decimalToApi(line.quantity),
                unitPrice: decimalToApi(line.unitPrice),
                discount: decimalToApi(line.discount),
                tax: decimalToApi(line.tax),
                netAmount: decimalToApi(line.netAmount),
              ),
            )
            .toList(growable: false),
      ),
    );
  }

  static InvoiceAdjustmentLine toAdjustmentRequest(
    InvoiceAdjustmentLineViewModel input,
  ) {
    return InvoiceAdjustmentLine(
      invoiceLineId: input.invoiceLineId,
      quantity: decimalToApi(input.quantity),
    );
  }
}

typedef InvoiceMapper = InvoicingMapper;
