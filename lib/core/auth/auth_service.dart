import 'dart:async';

import 'package:sales_api/sales_api.dart';

import '../../repositories/auth_repository.dart';
import '../network/token_storage_provider.dart';

class AuthService {
  AuthService(this._repository, this._tokenStorage);

  final AuthRepository _repository;
  final TokenStorageProvider _tokenStorage;
  Completer<bool>? _refreshCompleter;

  Future<ApiResult<UserAuth>> login(String username, String password) async {
    final result = await _repository.login(username, password);
    if (result.isSuccess) {
      await _tokenStorage.saveSessionFromAuth(result.data);
      _tokenStorage.markRestored();
    }
    return result;
  }

  Future<ApiResult<bool>> logout() async {
    final result = await _repository.logout();
    await _tokenStorage.clearToken();
    _tokenStorage.markLoggedOut();
    return result;
  }

  Future<bool> refreshToken() {
    final existing = _refreshCompleter;
    if (existing != null) return existing.future;

    final completer = Completer<bool>();
    _refreshCompleter = completer;
    unawaited(_performRefresh(completer));
    return completer.future;
  }

  Future<void> _performRefresh(Completer<bool> completer) async {
    try {
      final refreshToken = await _tokenStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        completer.complete(false);
        return;
      }

      final result = await _repository.refreshToken(refreshToken);
      if (result.isSuccess) {
        await _tokenStorage.saveSessionFromAuth(result.data);
        _tokenStorage.markRestored();
      } else {
        await _tokenStorage.clearToken();
      }
      completer.complete(result.isSuccess);
    } catch (_) {
      completer.complete(false);
    } finally {
      _refreshCompleter = null;
    }
  }
}
