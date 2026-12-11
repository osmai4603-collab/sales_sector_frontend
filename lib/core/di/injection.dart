import 'package:get_it/get_it.dart';
import 'package:sales_api/sales_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/network.dart';
import '../network/network_config.dart';
import '../network/session_controller.dart';
import '../network/token_storage_provider.dart';
import '../themes/sales_core_theme.dart';
import '../themes/sales_theme.dart';

/// Global service locator used across the application.
final GetIt sl = GetIt.instance;

/// Default backend address. Override it at build/run time with:
/// `--dart-define=API_BASE_URL=https://sales.example.com`
const String _defaultBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://127.0.0.1:8080',
);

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
}) async {
  final getIt = locator ?? sl;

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

  if (!getIt.isRegistered<NetworkConfig>()) {
    getIt.registerLazySingleton<NetworkConfig>(
      () => NetworkConfig(baseUrl: baseUrl ?? _defaultBaseUrl),
    );
  }

  if (!getIt.isRegistered<NetworkAPI>()) {
    getIt.registerLazySingleton<NetworkAPI>(
      () => SalesNetworkApi(
        getIt<NetworkConfig>(),
        authDelegate: getIt<TokenProvider>(),
        sessionController: getIt<SessionController>(),
      ),
    );
  }

  if (!getIt.isRegistered<SalesClient>()) {
    final client = SalesClient(getIt<NetworkAPI>());
    await client.init();
    getIt.registerSingleton<SalesClient>(client);
  }
}
