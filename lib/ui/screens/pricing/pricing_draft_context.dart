import '../../../application/models/view_models.dart';
import '../../../core/utils/decimal_money.dart';

class PricingDraftLine {
  const PricingDraftLine({
    required this.productId,
    required this.sku,
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.lineDiscountPct,
    required this.taxRate,
  });

  final String productId;
  final String sku;
  final String name;
  final DecimalMoney quantity;
  final DecimalMoney unitPrice;
  final DecimalMoney lineDiscountPct;
  final DecimalMoney taxRate;
}

class PricingDraftContext {
  const PricingDraftContext({
    this.customerId,
    this.currency,
    this.lines = const [],
    this.result,
  });

  final String? customerId;
  final String? currency;
  final List<PricingDraftLine> lines;
  final PricingBreakdownViewModel? result;

  bool get hasMeaningfulData =>
      (customerId != null && customerId!.trim().isNotEmpty) ||
      (currency != null && currency!.trim().isNotEmpty) ||
      lines.isNotEmpty;
}
