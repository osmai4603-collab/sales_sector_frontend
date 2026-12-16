import 'package:sales_api/sales_api.dart';

abstract interface class AuthRepository {
  Future<ApiResult<UserAuth>> login(String username, String password);
  Future<ApiResult<bool>> logout();
  Future<ApiResult<UserAuth>> refreshToken();
}

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._client);

  final SalesClient _client;

  @override
  Future<ApiResult<UserAuth>> login(String username, String password) {
    return _client.login(username, password);
  }

  @override
  Future<ApiResult<bool>> logout() => _client.logout();

  @override
  Future<ApiResult<UserAuth>> refreshToken() => _client.refreshToken();
}
