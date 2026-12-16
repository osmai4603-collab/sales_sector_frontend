import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:sales_sector_frontend/core/di/injection.dart';
import 'package:sales_sector_frontend/application/features/features.dart';
import 'package:sales_sector_frontend/repositories/repositories.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'configureDependencies registers all repositories safely on repeat calls',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final locator = GetIt.asNewInstance();

      await configureDependencies(locator: locator, preferences: preferences);
      await configureDependencies(locator: locator, preferences: preferences);

      expect(locator<AuthRepository>(), isA<AuthRepositoryImpl>());
      expect(locator<CustomersRepository>(), isA<CustomersRepositoryImpl>());
      expect(locator<CatalogRepository>(), isA<CatalogRepositoryImpl>());
      expect(locator<PricingRepository>(), isA<PricingRepositoryImpl>());
      expect(locator<QuotationsRepository>(), isA<QuotationsRepositoryImpl>());
      expect(locator<OrdersRepository>(), isA<OrdersRepositoryImpl>());
      expect(
        locator<FulfillmentRepository>(),
        isA<FulfillmentRepositoryImpl>(),
      );
      expect(locator<InvoicingRepository>(), isA<InvoicingRepositoryImpl>());
      expect(locator<PaymentsRepository>(), isA<PaymentsRepositoryImpl>());
      expect(locator<ReturnsRepository>(), isA<ReturnsRepositoryImpl>());
      expect(locator<ReportsRepository>(), isA<ReportsRepositoryImpl>());
      expect(
        locator<ObservabilityRepository>(),
        isA<ObservabilityRepositoryImpl>(),
      );
      expect(locator<CustomersController>(), isA<CustomersController>());
      expect(locator<CatalogController>(), isA<CatalogController>());
      expect(locator<PricingController>(), isA<PricingController>());
      expect(locator<QuotationsController>(), isA<QuotationsController>());
      expect(locator<OrdersController>(), isA<OrdersController>());
      expect(locator<FulfillmentController>(), isA<FulfillmentController>());
      expect(locator<InvoicingController>(), isA<InvoicingController>());
      expect(locator<PaymentsController>(), isA<PaymentsController>());
      expect(locator<ReturnsController>(), isA<ReturnsController>());
      expect(locator<ReportsController>(), isA<ReportsController>());

      await locator.reset();
    },
  );
}
