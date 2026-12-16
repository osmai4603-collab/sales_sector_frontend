import 'package:sales_api/sales_api.dart';

import '../models/view_models.dart';
import 'decimal_mapper.dart';

class FulfillmentMapper {
  const FulfillmentMapper._();

  static DeliveryLineViewModel lineFromApi(DeliveryLine api) {
    return DeliveryLineViewModel(
      id: api.id.isEmpty ? null : api.id,
      orderLineId: api.orderLineId,
      quantity: decimalFromApi(api.quantity, places: 6),
    );
  }

  static DeliveryViewModel fromApi(Delivery api) {
    return DeliveryViewModel(
      id: api.id.isEmpty ? null : api.id,
      orderId: api.orderId,
      deliveryNumber: api.deliveryNumber.isEmpty ? null : api.deliveryNumber,
      status: api.status.isEmpty ? null : api.status,
      lines: api.lines.map(lineFromApi).toList(growable: false),
    );
  }

  static RecordDeliveryRequest toRequest(DeliveryViewModel input) {
    return RecordDeliveryRequest(
      Delivery(
        id: input.id ?? '',
        orderId: input.orderId,
        deliveryNumber: input.deliveryNumber ?? '',
        status: input.status ?? DeliveryStatus.recorded,
        lines: input.lines
            .map(
              (line) => DeliveryLine(
                id: line.id ?? '',
                orderLineId: line.orderLineId,
                quantity: decimalToApi(line.quantity),
              ),
            )
            .toList(growable: false),
      ),
    );
  }
}

typedef DeliveryMapper = FulfillmentMapper;
