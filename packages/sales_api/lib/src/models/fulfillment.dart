import 'json_utils.dart';

abstract final class DeliveryStatus {
  static const recorded = 'Recorded';
}

class DeliveryLine {
  const DeliveryLine({
    required this.orderLineId,
    required this.quantity,
    this.id = '',
  });

  final String id;
  final String orderLineId;
  final String quantity;

  factory DeliveryLine.fromJson(Map<String, dynamic> json) {
    return DeliveryLine(
      id: stringValue(json, const ['id', 'ID']),
      orderLineId: stringValue(json, const ['order_line_id', 'OrderLineID']),
      quantity: decimalValue(json, const ['quantity', 'Quantity']),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    'order_line_id': orderLineId,
    'quantity': quantity,
  };
}

class Delivery {
  const Delivery({
    required this.orderId,
    required this.lines,
    this.id = '',
    this.tenantId = '',
    this.companyId = '',
    this.deliveryNumber = '',
    this.status = DeliveryStatus.recorded,
  });

  final String id;
  final String tenantId;
  final String companyId;
  final String orderId;
  final String deliveryNumber;
  final String status;
  final List<DeliveryLine> lines;

  factory Delivery.fromJson(Map<String, dynamic> json) {
    return Delivery(
      id: stringValue(json, const ['id', 'ID']),
      tenantId: stringValue(json, const ['tenant_id', 'TenantID']),
      companyId: stringValue(json, const ['company_id', 'CompanyID']),
      orderId: stringValue(json, const ['order_id', 'OrderID']),
      deliveryNumber: stringValue(json, const [
        'delivery_number',
        'DeliveryNumber',
      ]),
      status: stringValue(json, const [
        'status',
        'Status',
      ], fallback: DeliveryStatus.recorded),
      lines: jsonMapList(
        pick(json, const ['lines', 'Lines']),
      ).map(DeliveryLine.fromJson).toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    if (tenantId.isNotEmpty) 'tenant_id': tenantId,
    if (companyId.isNotEmpty) 'company_id': companyId,
    'order_id': orderId,
    if (deliveryNumber.isNotEmpty) 'delivery_number': deliveryNumber,
    'status': status,
    'lines': lines.map((line) => line.toJson()).toList(),
  };
}

/// `POST /orders/{id}/deliveries` wraps the delivery in a `delivery` object.
class RecordDeliveryRequest {
  const RecordDeliveryRequest(this.delivery);

  final Delivery delivery;

  Map<String, dynamic> toJson() => {'delivery': delivery.toJson()};
}
