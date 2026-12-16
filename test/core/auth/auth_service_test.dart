import 'package:flutter_test/flutter_test.dart';
import 'package:sales_api/sales_api.dart';

import 'package:sales_sector_frontend/core/auth/auth_service.dart';
import 'package:sales_sector_frontend/core/network/token_storage_provider.dart';
import 'package:sales_sector_frontend/core/network/session_controller.dart';
import 'package:sales_sector_frontend/repositories/auth_repository.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeAuthRepository implements AuthRepository {
  int refreshCalls = 0;

  @override
  Future<ApiResult<UserAuth>> login(String username, String password) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<bool>> logout() => throw UnimplementedError();

  @override
  Future<ApiResult<UserAuth>> refreshToken([String? refreshToken]) async {
    refreshCalls++;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return ApiResult<UserAuth>.failure(const UnknownError('refresh failed'));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('refresh is single-flight for concurrent callers', () async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = FlutterSecureStorage();
    final provider = TokenStorageProvider(
      prefs,
      SessionController(),
      secureStorage: storage,
    );
    await provider.saveAuthTokens(
      accessToken: 'old-access',
      refreshToken: 'refresh-1',
      idToken: 'id-1',
      expiresAt: DateTime.now().add(const Duration(minutes: 5)),
    );

    final repository = FakeAuthRepository();
    final service = AuthService(repository, provider);

    final first = service.refreshToken();
    final second = service.refreshToken();

    expect(first, equals(second));
    expect(await first, isFalse);
    expect(repository.refreshCalls, 1);
  });

  test('refresh fails without a stored refresh token', () async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final provider = TokenStorageProvider(
      prefs,
      SessionController(),
      secureStorage: FlutterSecureStorage(),
    );
    final repository = FakeAuthRepository();
    final service = AuthService(repository, provider);

    expect(await service.refreshToken(), isFalse);
    expect(repository.refreshCalls, 0);
  });
}
