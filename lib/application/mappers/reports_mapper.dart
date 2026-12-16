import 'package:sales_api/sales_api.dart';

import '../models/view_models.dart';
import '../../../core/utils/currency_places.dart';
import 'decimal_mapper.dart';

class ReportsMapper {
  const ReportsMapper._();

  static SalesSummaryViewModel salesSummaryFromApi(SalesSummary api) {
    return SalesSummaryViewModel(
      amount: decimalFromApi(
        api.amount,
        places: CurrencyPlaces.placesFor('YER'),
      ),
      quantity: decimalFromApi(api.quantity, places: 6),
      operational: api.operational,
      fromDate: api.fromDate,
      toDate: api.toDate,
    );
  }

  static CommercialAgingViewModel commercialAgingFromApi(CommercialAging api) {
    return CommercialAgingViewModel(
      invoiceId: api.invoiceId,
      openAmount: decimalFromApi(
        api.openAmount,
        places: CurrencyPlaces.placesFor('YER'),
      ),
      asOf: api.asOf,
      ageDays: api.ageDays,
      operational: api.operational,
    );
  }
}

typedef ReportMapper = ReportsMapper;
