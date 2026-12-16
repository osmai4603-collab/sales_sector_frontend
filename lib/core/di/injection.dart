import 'package:get_it/get_it.dart';
import 'package:sales_api/sales_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../repositories/repositories.dart';
import '../../application/features/features.dart';
import '../auth/auth_service.dart';
import '../config/app_config.dart';
import '../network/network.dart';
import '../network/network_config.dart';
import '../network/session_controller.dart';
import '../network/token_storage_provider.dart';
import '../themes/sales_core_theme.dart';
import '../themes/sales_theme.dart';
import '../../ui/widgets/global_error_controller.dart';

/// Global service locator used across the application.
final GetIt sl = GetIt.instance;

/// Boots the core application services (storage, session, network and theme).
///
/// Every dependency is registered only once, which keeps repeated calls safe
/// in tests and after hot restarts.
Future<void> configureDependencies({
  GetIt? locator,
  String? baseUrl,
  SalesTheme? theme,
  SharedPreferences? preferences,
  SessionController? sessionController,
  TokenProvider? tokenProvider,
  AppConfig? appConfig,
  GlobalErrorController? globalErrorController,
}) async {
  final getIt = locator ?? sl;
  final resolvedAppConfig =
      appConfig ?? AppConfig.fromEnvironment(allowTestDefault: true);
  final resolvedBaseUrl = baseUrl == null
      ? resolvedAppConfig.apiBaseUrl
      : resolvedAppConfig.copyWith(apiBaseUrl: baseUrl).apiBaseUrl;

  final resolvedPreferences =
      preferences ?? await SharedPreferences.getInstance();

  if (!getIt.isRegistered<SharedPreferences>()) {
    getIt.registerSingleton<SharedPreferences>(resolvedPreferences);
  }

  if (!getIt.isRegistered<SalesTheme>()) {
    getIt.registerLazySingleton<SalesTheme>(
      () => theme ?? const SalesCoreTheme(),
    );
  }

  if (!getIt.isRegistered<SessionController>()) {
    getIt.registerLazySingleton<SessionController>(
      () => sessionController ?? SessionController(),
    );
  }

  if (!getIt.isRegistered<GlobalErrorController>()) {
    getIt.registerSingleton<GlobalErrorController>(
      globalErrorController ?? GlobalErrorController(),
    );
  }

  if (!getIt.isRegistered<TokenProvider>()) {
    final resolvedTokenProvider =
        tokenProvider ??
        TokenStorageProvider(
          getIt<SharedPreferences>(),
          getIt<SessionController>(),
        );
    getIt.registerSingleton<TokenProvider>(resolvedTokenProvider);
  }

  if (!getIt.isRegistered<TokenStorageProvider>()) {
    final provider = getIt<TokenProvider>();
    if (provider is TokenStorageProvider) {
      getIt.registerSingleton<TokenStorageProvider>(provider);
    }
  }
  if (getIt.isRegistered<TokenStorageProvider>()) {
    await getIt<TokenStorageProvider>().migrateLegacyStorage();
  }

  if (!getIt.isRegistered<NetworkConfig>()) {
    getIt.registerLazySingleton<NetworkConfig>(
      () => NetworkConfig(baseUrl: resolvedBaseUrl),
    );
  }

  if (!getIt.isRegistered<NetworkAPI>()) {
    getIt.registerLazySingleton<NetworkAPI>(
      () => SalesNetworkApi(
        getIt<NetworkConfig>(),
        authDelegate: getIt<TokenProvider>(),
        sessionController: getIt<SessionController>(),
        onError: (error) {
          getIt<GlobalErrorController>().show(
            GlobalErrorData(
              status: error.statusCode ?? 0,
              code: error.code?.toString(),
              message: error.message,
              correlationId: error.correlationId,
            ),
          );
        },
        refreshHandler: () async {
          if (!getIt.isRegistered<AuthService>()) return false;
          return getIt<AuthService>().refreshToken();
        },
      ),
    );
  }

  if (!getIt.isRegistered<SalesClient>()) {
    final client = SalesClient(getIt<NetworkAPI>());
    await client.init();
    getIt.registerSingleton<SalesClient>(client);
  }

  _registerRepositories(getIt);
  _registerControllers(getIt);
  if (!getIt.isRegistered<AuthService>() &&
      getIt.isRegistered<TokenStorageProvider>() &&
      getIt.isRegistered<AuthRepository>()) {
    getIt.registerLazySingleton<AuthService>(
      () => AuthService(getIt<AuthRepository>(), getIt<TokenStorageProvider>()),
    );
  }
}

void _registerControllers(GetIt getIt) {
  if (!getIt.isRegistered<CustomersController>()) {
    getIt.registerFactory<CustomersController>(
      () => CustomersController(
        repository: getIt<CustomersRepository>(),
        globalErrorController: getIt<GlobalErrorController>(),
      ),
    );
  }
  if (!getIt.isRegistered<CatalogController>()) {
    getIt.registerFactory<CatalogController>(
      () => CatalogController(
        repository: getIt<CatalogRepository>(),
        globalErrorController: getIt<GlobalErrorController>(),
      ),
    );
  }
  if (!getIt.isRegistered<PricingController>()) {
    getIt.registerFactory<PricingController>(
      () => PricingController(
        repository: getIt<PricingRepository>(),
        globalErrorController: getIt<GlobalErrorController>(),
      ),
    );
  }
  if (!getIt.isRegistered<QuotationsController>()) {
    getIt.registerFactory<QuotationsController>(
      () => QuotationsController(
        repository: getIt<QuotationsRepository>(),
        globalErrorController: getIt<GlobalErrorController>(),
      ),
    );
  }
  if (!getIt.isRegistered<OrdersController>()) {
    getIt.registerFactory<OrdersController>(
      () => OrdersController(
        repository: getIt<OrdersRepository>(),
        globalErrorController: getIt<GlobalErrorController>(),
      ),
    );
  }
  if (!getIt.isRegistered<FulfillmentController>()) {
    getIt.registerFactory<FulfillmentController>(
      () => FulfillmentController(
        repository: getIt<FulfillmentRepository>(),
        globalErrorController: getIt<GlobalErrorController>(),
      ),
    );
  }
  if (!getIt.isRegistered<InvoicingController>()) {
    getIt.registerFactory<InvoicingController>(
      () => InvoicingController(
        repository: getIt<InvoicingRepository>(),
        globalErrorController: getIt<GlobalErrorController>(),
      ),
    );
  }
  if (!getIt.isRegistered<PaymentsController>()) {
    getIt.registerFactory<PaymentsController>(
      () => PaymentsController(
        repository: getIt<PaymentsRepository>(),
        globalErrorController: getIt<GlobalErrorController>(),
      ),
    );
  }
  if (!getIt.isRegistered<ReturnsController>()) {
    getIt.registerFactory<ReturnsController>(
      () => ReturnsController(
        repository: getIt<ReturnsRepository>(),
        globalErrorController: getIt<GlobalErrorController>(),
      ),
    );
  }
  if (!getIt.isRegistered<ReportsController>()) {
    getIt.registerFactory<ReportsController>(
      () => ReportsController(
        repository: getIt<ReportsRepository>(),
        globalErrorController: getIt<GlobalErrorController>(),
      ),
    );
  }
}

void _registerRepositories(GetIt getIt) {
  if (!getIt.isRegistered<AuthRepository>()) {
    getIt.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(getIt<SalesClient>()),
    );
  }
  if (!getIt.isRegistered<CustomersRepository>()) {
    getIt.registerLazySingleton<CustomersRepository>(
      () => CustomersRepositoryImpl(getIt<SalesClient>().customers),
    );
  }
  if (!getIt.isRegistered<CatalogRepository>()) {
    getIt.registerLazySingleton<CatalogRepository>(
      () => CatalogRepositoryImpl(getIt<SalesClient>().catalog),
    );
  }
  if (!getIt.isRegistered<PricingRepository>()) {
    getIt.registerLazySingleton<PricingRepository>(
      () => PricingRepositoryImpl(getIt<SalesClient>().pricing),
    );
  }
  if (!getIt.isRegistered<QuotationsRepository>()) {
    getIt.registerLazySingleton<QuotationsRepository>(
      () => QuotationsRepositoryImpl(getIt<SalesClient>().quotations),
    );
  }
  if (!getIt.isRegistered<OrdersRepository>()) {
    getIt.registerLazySingleton<OrdersRepository>(
      () => OrdersRepositoryImpl(getIt<SalesClient>().orders),
    );
  }
  if (!getIt.isRegistered<FulfillmentRepository>()) {
    getIt.registerLazySingleton<FulfillmentRepository>(
      () => FulfillmentRepositoryImpl(getIt<SalesClient>().fulfillment),
    );
  }
  if (!getIt.isRegistered<InvoicingRepository>()) {
    getIt.registerLazySingleton<InvoicingRepository>(
      () => InvoicingRepositoryImpl(getIt<SalesClient>().invoicing),
    );
  }
  if (!getIt.isRegistered<PaymentsRepository>()) {
    getIt.registerLazySingleton<PaymentsRepository>(
      () => PaymentsRepositoryImpl(getIt<SalesClient>().payments),
    );
  }
  if (!getIt.isRegistered<ReturnsRepository>()) {
    getIt.registerLazySingleton<ReturnsRepository>(
      () => ReturnsRepositoryImpl(getIt<SalesClient>().returns),
    );
  }
  if (!getIt.isRegistered<ReportsRepository>()) {
    getIt.registerLazySingleton<ReportsRepository>(
      () => ReportsRepositoryImpl(getIt<SalesClient>().reports),
    );
  }
  if (!getIt.isRegistered<ObservabilityRepository>()) {
    getIt.registerLazySingleton<ObservabilityRepository>(
      () => ObservabilityRepositoryImpl(getIt<SalesClient>().observability),
    );
  }
}
