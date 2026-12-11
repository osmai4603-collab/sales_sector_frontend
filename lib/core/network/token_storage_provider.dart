import 'package:sales_api/sales_api.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'session_controller.dart';

const _tokenKey = "auth_token";

class TokenStorageProvider implements TokenProvider {
  final SharedPreferences _prefs;
  final SessionController _sessionController;

  const TokenStorageProvider(this._prefs, this._sessionController);

  @override
  Future<String?> getAuthToken() async {
    final token = _prefs.getString(_tokenKey);
    return (token == null || token.isEmpty) ? null : token;
  }

  @override
  Future<void> saveToken(String token) async {
    await _prefs.setString(_tokenKey, token);
  }

  @override
  Future<void> clearToken() async {
    await _prefs.remove(_tokenKey);
  }

  @override
  Future<void> onAuthenticationError() async {
    await clearToken();
    _sessionController.emit(SessionEvent.expired);
  }
}
