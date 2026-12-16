enum AppEnvironment { dev, staging, prod }

class AppConfig {
  final AppEnvironment environment;
  final String apiBaseUrl;
  final String oidcIssuer;
  final String oidcClientId;
  final String oidcRedirectUri;

  AppConfig._({
    required this.environment,
    required this.apiBaseUrl,
    required this.oidcIssuer,
    required this.oidcClientId,
    required this.oidcRedirectUri,
  });

  factory AppConfig({
    required AppEnvironment environment,
    String apiBaseUrl = '',
    String oidcIssuer = '',
    String oidcClientId = '',
    String oidcRedirectUri = '',
  }) {
    final resolvedApiBaseUrl =
        apiBaseUrl.trim().isEmpty && environment == AppEnvironment.dev
        ? 'http://127.0.0.1:8080'
        : apiBaseUrl.trim();
    final config = AppConfig._(
      environment: environment,
      apiBaseUrl: resolvedApiBaseUrl,
      oidcIssuer: oidcIssuer,
      oidcClientId: oidcClientId,
      oidcRedirectUri: oidcRedirectUri,
    );
    config._validate();
    return config;
  }

  factory AppConfig.fromValues({
    required String appEnvironment,
    required String apiBaseUrl,
    String oidcIssuer = '',
    String oidcClientId = '',
    String oidcRedirectUri = '',
  }) {
    final parsedEnvironment = _parseEnvironment(appEnvironment);
    return AppConfig(
      environment: parsedEnvironment,
      apiBaseUrl: apiBaseUrl,
      oidcIssuer: oidcIssuer,
      oidcClientId: oidcClientId,
      oidcRedirectUri: oidcRedirectUri,
    );
  }

  factory AppConfig.fromEnvironment({bool allowTestDefault = false}) {
    final appEnvironment = const String.fromEnvironment('APP_ENV');
    final apiBaseUrl = const String.fromEnvironment('API_BASE_URL');
    final oidcIssuer = const String.fromEnvironment('OIDC_ISSUER');
    final oidcClientId = const String.fromEnvironment('OIDC_CLIENT_ID');
    final oidcRedirectUri = const String.fromEnvironment('OIDC_REDIRECT_URI');

    if (appEnvironment.isEmpty) {
      if (allowTestDefault) {
        return AppConfig(
          environment: AppEnvironment.dev,
          apiBaseUrl: apiBaseUrl.isEmpty ? 'http://127.0.0.1:8080' : apiBaseUrl,
          oidcIssuer: oidcIssuer,
          oidcClientId: oidcClientId,
          oidcRedirectUri: oidcRedirectUri,
        );
      }
      throw StateError(
        'APP_ENV is required. Use APP_ENV=dev, APP_ENV=staging, or '
        'APP_ENV=prod.',
      );
    }

    return AppConfig.fromValues(
      appEnvironment: appEnvironment,
      apiBaseUrl: apiBaseUrl,
      oidcIssuer: oidcIssuer,
      oidcClientId: oidcClientId,
      oidcRedirectUri: oidcRedirectUri,
    );
  }

  AppConfig copyWith({
    AppEnvironment? environment,
    String? apiBaseUrl,
    String? oidcIssuer,
    String? oidcClientId,
    String? oidcRedirectUri,
  }) {
    return AppConfig(
      environment: environment ?? this.environment,
      apiBaseUrl: apiBaseUrl ?? this.apiBaseUrl,
      oidcIssuer: oidcIssuer ?? this.oidcIssuer,
      oidcClientId: oidcClientId ?? this.oidcClientId,
      oidcRedirectUri: oidcRedirectUri ?? this.oidcRedirectUri,
    );
  }

  bool get isProduction => environment == AppEnvironment.prod;

  void _validate() {
    if (apiBaseUrl.trim().isEmpty) {
      throw StateError(
        'API_BASE_URL is required for APP_ENV=${environment.name}.',
      );
    }

    if (environment == AppEnvironment.dev) {
      return;
    }

    final normalized = apiBaseUrl.trim();
    final uri = Uri.tryParse(normalized);
    final host = uri?.host.toLowerCase();
    final isLoopbackAddress =
        host == 'localhost' ||
        host == '127.0.0.1' ||
        host == '::1' ||
        normalized.toLowerCase().startsWith('localhost') ||
        normalized.toLowerCase().startsWith('127.0.0.1');

    if (isLoopbackAddress) {
      throw StateError(
        'API_BASE_URL must not use localhost or a loopback address in '
        '${environment.name}.',
      );
    }

    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        !uri.hasAuthority) {
      throw StateError(
        'API_BASE_URL must be an absolute HTTP(S) URL in '
        '${environment.name}.',
      );
    }
  }

  static AppEnvironment _parseEnvironment(String value) {
    switch (value.trim().toLowerCase()) {
      case 'dev':
        return AppEnvironment.dev;
      case 'staging':
        return AppEnvironment.staging;
      case 'prod':
        return AppEnvironment.prod;
      default:
        throw StateError(
          'Invalid APP_ENV "$value". Use dev, staging, or prod.',
        );
    }
  }
}
