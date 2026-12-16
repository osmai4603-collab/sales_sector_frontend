import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sales_sector_frontend/core/network/session_controller.dart';
import 'package:sales_sector_frontend/core/network/token_storage_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'stores tokens securely and removes legacy SharedPreferences token',
    () async {
      SharedPreferences.setMockInitialValues({'auth_token': 'legacy-jwt'});
      FlutterSecureStorage.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final provider = TokenStorageProvider(
        prefs,
        SessionController(),
        secureStorage: FlutterSecureStorage(),
      );

      await provider.migrateLegacyStorage();
      await provider.saveAuthTokens(
        accessToken: 'access-1',
        refreshToken: 'refresh-1',
        idToken: 'id-1',
        expiresAt: DateTime.utc(2030),
      );

      expect(await provider.getAuthToken(), 'access-1');
      expect(await provider.getRefreshToken(), 'refresh-1');
      expect(await provider.getIdToken(), 'id-1');
      expect(await provider.getExpiresAt(), DateTime.utc(2030));
      expect(prefs.getString('auth_token'), isNull);
      expect(prefs.containsKey('access_token'), isFalse);
      expect(prefs.containsKey('refresh_token'), isFalse);
    },
  );

  test('clearToken removes all token types', () async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final provider = TokenStorageProvider(
      prefs,
      SessionController(),
      secureStorage: FlutterSecureStorage(),
    );

    await provider.saveAuthTokens(
      accessToken: 'access',
      refreshToken: 'refresh',
      idToken: 'id',
      expiresAt: DateTime.utc(2030),
    );
    await provider.clearToken();

    expect(await provider.getAuthToken(), isNull);
    expect(await provider.getRefreshToken(), isNull);
    expect(await provider.getIdToken(), isNull);
  });
}
