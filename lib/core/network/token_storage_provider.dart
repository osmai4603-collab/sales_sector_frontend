import 'package:sales_api/sales_api.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'session_controller.dart';

const _accessTokenKey = 'access_token';
const _refreshTokenKey = 'refresh_token';
const _idTokenKey = 'id_token';
const _expiresAtKey = 'expires_at';
const _legacyAuthTokenKey = 'auth_token';

class TokenStorageProvider implements TokenProvider {
  final SharedPreferences _prefs;
  final FlutterSecureStorage _secureStorage;
  final SessionController _sessionController;

  TokenStorageProvider(
    this._prefs,
    this._sessionController, {
    FlutterSecureStorage? secureStorage,
  }) : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  Future<void> migrateLegacyStorage() async {
    await _prefs.remove(_legacyAuthTokenKey);
  }

  Future<void> saveAuthTokens({
    required String accessToken,
    required String refreshToken,
    required String idToken,
    required DateTime expiresAt,
  }) async {
    await _secureStorage.write(key: _accessTokenKey, value: accessToken);
    await _secureStorage.write(key: _refreshTokenKey, value: refreshToken);
    await _secureStorage.write(key: _idTokenKey, value: idToken);
    await _secureStorage.write(
      key: _expiresAtKey,
      value: expiresAt.toUtc().toIso8601String(),
    );
    final token = idToken.isNotEmpty ? idToken : accessToken;
    if (token.isNotEmpty) {
      _sessionController.updateScope(SessionScope.fromJwtToken(token: token));
    }
  }

  Future<String?> getRefreshToken() =>
      _secureStorage.read(key: _refreshTokenKey);

  Future<String?> getIdToken() => _secureStorage.read(key: _idTokenKey);

  Future<DateTime?> getExpiresAt() async {
    final value = await _secureStorage.read(key: _expiresAtKey);
    return value == null ? null : DateTime.tryParse(value)?.toUtc();
  }

  Future<void> saveSessionFromAuth(UserAuth auth) async {
    final token = auth.idToken.isNotEmpty ? auth.idToken : auth.accessToken;
    var scope = SessionScope.fromJwtToken(token: token, userId: auth.user.id);
    if (auth.user.groups.isNotEmpty) {
      scope = SessionScope(
        tenantId: scope.tenantId,
        companyId: scope.companyId,
        userId: scope.userId.isNotEmpty ? scope.userId : auth.user.id,
        roles: {...scope.roles, ...auth.user.groups},
        permissions: scope.permissions,
        authenticated: true,
      );
    }
    _sessionController.updateScope(scope);
  }

  Future<SessionScope> getStoredSessionScope() async {
    final idToken = await getIdToken();
    final accessToken = await getAuthToken();
    final token = idToken?.isNotEmpty == true ? idToken! : accessToken ?? '';
    if (token.isEmpty) return SessionScope.unauthenticated();
    final scope = SessionScope.fromJwtToken(token: token);
    _sessionController.updateScope(scope);
    return scope;
  }

  void markRestored() {
    _sessionController.restore(_sessionController.scope);
  }

  void markLoggedOut() {
    _sessionController.logOut();
  }

  @override
  Future<String?> getAuthToken() => _secureStorage.read(key: _accessTokenKey);

  @override
  Future<void> saveToken(String token) async {
    await _secureStorage.write(key: _accessTokenKey, value: token);
  }

  @override
  Future<void> clearToken() async {
    await Future.wait([
      _secureStorage.delete(key: _accessTokenKey),
      _secureStorage.delete(key: _refreshTokenKey),
      _secureStorage.delete(key: _idTokenKey),
      _secureStorage.delete(key: _expiresAtKey),
      _prefs.remove(_legacyAuthTokenKey),
    ]);
  }

  @override
  Future<void> onAuthenticationError() async {
    await clearToken();
    _sessionController.updateScope(SessionScope.unauthenticated());
    _sessionController.emit(SessionEvent.expired);
  }
}
