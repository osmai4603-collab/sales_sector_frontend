import 'package:sales_api/sales_api.dart';

import '../models/view_models.dart';
import 'decimal_mapper.dart';

class ReturnsMapper {
  const ReturnsMapper._();

  static ReturnLineViewModel lineFromApi(ReturnLine api) {
    return ReturnLineViewModel(
      id: api.id.isEmpty ? null : api.id,
      invoiceLineId: api.invoiceLineId.isEmpty ? null : api.invoiceLineId,
      orderLineId: api.orderLineId.isEmpty ? null : api.orderLineId,
      quantity: decimalFromApi(api.quantity, places: 6),
      unitPrice: decimalFromApi(api.unitPrice, places: 6),
      discount: decimalFromApi(api.discount, places: 6),
      taxRate: decimalFromApi(api.taxRate, places: 6),
      netAmount: decimalFromApi(api.netAmount, places: 6),
    );
  }

  static SalesReturnViewModel fromApi(SalesReturn api) {
    return SalesReturnViewModel(
      id: api.id,
      originalInvoiceId: api.originalInvoiceId.isEmpty
          ? null
          : api.originalInvoiceId,
      deliveryId: api.deliveryId.isEmpty ? null : api.deliveryId,
      returnNumber: api.returnNumber.isEmpty ? null : api.returnNumber,
      status: api.status,
      reason: api.reason,
      lines: api.lines.map(lineFromApi).toList(growable: false),
    );
  }

  static SalesReturn toRequest(SalesReturnViewModel input) {
    return SalesReturn(
      id: input.id,
      originalInvoiceId: input.originalInvoiceId ?? '',
      deliveryId: input.deliveryId ?? '',
      returnNumber: input.returnNumber ?? '',
      status: input.status,
      reason: input.reason,
      lines: input.lines
          .map(
            (line) => ReturnLine(
              id: line.id ?? '',
              invoiceLineId: line.invoiceLineId ?? '',
              orderLineId: line.orderLineId ?? '',
              quantity: decimalToApi(line.quantity),
              unitPrice: decimalToApi(line.unitPrice),
              discount: decimalToApi(line.discount),
              taxRate: decimalToApi(line.taxRate),
              netAmount: decimalToApi(line.netAmount),
            ),
          )
          .toList(growable: false),
    );
  }
}

typedef ReturnMapper = ReturnsMapper;
