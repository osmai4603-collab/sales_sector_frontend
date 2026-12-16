import 'package:sales_api/sales_api.dart';

import '../../core/utils/decimal_money.dart';
import '../models/view_models.dart';
import 'decimal_mapper.dart';

class PaymentsMapper {
  const PaymentsMapper._();

  static PaymentAllocationViewModel allocationFromApi(PaymentAllocation api) {
    return PaymentAllocationViewModel(
      id: api.id.isEmpty ? null : api.id,
      invoiceId: api.invoiceId,
      allocatedAmount: decimalFromApi(api.allocatedAmount, places: 6),
    );
  }

  static PaymentViewModel fromApi(Payment api) {
    return PaymentViewModel(
      id: api.id,
      customerId: api.customerId,
      paymentType: api.paymentType,
      amount: decimalFromApi(api.amount, places: 6),
      currency: api.currency,
      idempotencyKey: api.idempotencyKey.isEmpty ? null : api.idempotencyKey,
      allocations: api.allocations
          .map(allocationFromApi)
          .toList(growable: false),
    );
  }

  static Payment toRequest(PaymentViewModel input) {
    return Payment(
      id: input.id,
      customerId: input.customerId,
      paymentType: input.paymentType,
      amount: decimalToApi(input.amount),
      currency: input.currency,
      idempotencyKey: input.idempotencyKey ?? '',
      allocations: input.allocations
          .map(
            (allocation) => PaymentAllocation(
              id: allocation.id ?? '',
              invoiceId: allocation.invoiceId,
              allocatedAmount: decimalToApi(allocation.allocatedAmount),
            ),
          )
          .toList(growable: false),
    );
  }

  static AllocatePaymentRequest allocateToRequest({
    required String invoiceId,
    required DecimalMoney decimalAmount,
    String? allocationId,
  }) {
    return AllocatePaymentRequest(
      invoiceId: invoiceId,
      amount: decimalToApi(decimalAmount),
      allocationId: allocationId,
    );
  }

  static Refund toRefundRequest(RefundViewModel input) {
    return Refund(
      id: input.id,
      customerId: input.customerId,
      paymentId: input.paymentId,
      creditNoteId: input.creditNoteId ?? '',
      amount: decimalToApi(input.amount),
      reason: input.reason,
    );
  }
}

typedef PaymentMapper = PaymentsMapper;
