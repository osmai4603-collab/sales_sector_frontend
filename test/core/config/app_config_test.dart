import 'package:flutter_test/flutter_test.dart';
import 'package:sales_sector_frontend/core/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('allows local API base URL in dev', () {
      final config = AppConfig.fromValues(
        appEnvironment: 'dev',
        apiBaseUrl: 'http://127.0.0.1:8080',
      );

      expect(config.environment, AppEnvironment.dev);
      expect(config.apiBaseUrl, 'http://127.0.0.1:8080');
    });

    test('fails production without API base URL', () {
      expect(
        () => AppConfig.fromValues(appEnvironment: 'prod', apiBaseUrl: ''),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('API_BASE_URL'),
          ),
        ),
      );
    });

    test('fails production with loopback API base URL', () {
      expect(
        () => AppConfig.fromValues(
          appEnvironment: 'prod',
          apiBaseUrl: 'http://127.0.0.1:8080',
        ),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('loopback'),
          ),
        ),
      );

      expect(
        () => AppConfig.fromValues(
          appEnvironment: 'staging',
          apiBaseUrl: 'http://localhost:8080',
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('accepts remote API base URL in staging and prod', () {
      expect(
        AppConfig.fromValues(
          appEnvironment: 'staging',
          apiBaseUrl: 'https://staging.example.com',
        ).environment,
        AppEnvironment.staging,
      );
      expect(
        AppConfig.fromValues(
          appEnvironment: 'prod',
          apiBaseUrl: 'https://api.example.com',
        ).environment,
        AppEnvironment.prod,
      );
    });

    test('fails for an unknown environment', () {
      expect(
        () => AppConfig.fromValues(
          appEnvironment: 'preview',
          apiBaseUrl: 'https://preview.example.com',
        ),
        throwsA(isA<StateError>()),
      );
    });
  });
}
