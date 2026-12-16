import 'package:sales_api/sales_api.dart';

import '../models/view_models.dart';
import 'decimal_mapper.dart';

class OrdersMapper {
  const OrdersMapper._();

  static OrderLineViewModel lineFromApi(OrderLine api) {
    return OrderLineViewModel(
      id: api.id.isEmpty ? null : api.id,
      productId: api.productId,
      uomId: api.uomId.isEmpty ? null : api.uomId,
      orderedQuantity: decimalFromApi(api.orderedQuantity, places: 6),
      deliveredQuantity: decimalFromApi(api.deliveredQuantity, places: 6),
      invoicedQuantity: decimalFromApi(api.invoicedQuantity, places: 6),
      unitPrice: decimalFromApi(api.unitPrice, places: 6),
      lineDiscountPct: decimalFromApi(api.lineDiscountPct, places: 6),
      taxRate: decimalFromApi(api.taxRate, places: 6),
      taxCode: api.taxCode.isEmpty ? null : api.taxCode,
      netAmount: decimalFromApi(api.netAmount, places: 6),
    );
  }

  static SalesOrderViewModel fromApi(SalesOrder api) {
    return SalesOrderViewModel(
      id: api.id,
      customerId: api.customerId,
      orderNumber: api.orderNumber,
      currency: api.currency,
      orderStatus: api.orderStatus,
      fulfillmentStatus: api.fulfillmentStatus,
      invoicingStatus: api.invoicingStatus,
      paymentStatus: api.paymentStatus,
      invoicingPolicy: api.invoicingPolicy,
      version: api.version,
      subtotal: decimalFromApi(api.subtotal, places: 6),
      discountTotal: decimalFromApi(api.discountTotal, places: 6),
      taxTotal: decimalFromApi(api.taxTotal, places: 6),
      total: decimalFromApi(api.total, places: 6),
      lines: api.lines.map(lineFromApi).toList(growable: false),
      approvals: api.approvals
          .map(
            (approval) => OrderApprovalViewModel(
              id: approval.id.isEmpty ? null : approval.id,
              approvalType: approval.approvalType,
              status: approval.status,
              requestedBy: approval.requestedBy,
              decidedBy: approval.decidedBy.isEmpty ? null : approval.decidedBy,
            ),
          )
          .toList(growable: false),
      snapshotLocked: api.snapshotLocked,
    );
  }

  static SalesOrder toRequest(SalesOrderViewModel input) {
    return SalesOrder(
      id: input.id,
      customerId: input.customerId,
      orderNumber: input.orderNumber,
      currency: input.currency,
      orderStatus: input.orderStatus,
      fulfillmentStatus: input.fulfillmentStatus,
      invoicingStatus: input.invoicingStatus,
      paymentStatus: input.paymentStatus,
      invoicingPolicy: input.invoicingPolicy,
      version: input.version,
      subtotal: decimalToApi(input.subtotal),
      discountTotal: decimalToApi(input.discountTotal),
      taxTotal: decimalToApi(input.taxTotal),
      total: decimalToApi(input.total),
      snapshotLocked: input.snapshotLocked,
      lines: input.lines
          .map(
            (line) => OrderLine(
              id: line.id ?? '',
              productId: line.productId,
              uomId: line.uomId ?? '',
              orderedQuantity: decimalToApi(line.orderedQuantity),
              deliveredQuantity: decimalToApi(line.deliveredQuantity),
              invoicedQuantity: decimalToApi(line.invoicedQuantity),
              unitPrice: decimalToApi(line.unitPrice),
              lineDiscountPct: decimalToApi(line.lineDiscountPct),
              taxRate: decimalToApi(line.taxRate),
              taxCode: line.taxCode ?? '',
              netAmount: decimalToApi(line.netAmount),
            ),
          )
          .toList(growable: false),
      approvals: input.approvals
          .map(
            (approval) => OrderApproval(
              id: approval.id ?? '',
              approvalType: approval.approvalType,
              status: approval.status,
              requestedBy: approval.requestedBy,
              decidedBy: approval.decidedBy ?? '',
            ),
          )
          .toList(growable: false),
    );
  }
}

typedef OrderMapper = OrdersMapper;
