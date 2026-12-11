import '../network/network_api.dart';
import '../network/network_result.dart';
import 'api_paths.dart';

/// Liveness, readiness and Prometheus metrics endpoints.
///
/// These routes are registered at the server root (not under `/api/v1`).
class ObservabilityApi {
  const ObservabilityApi(this._api);

  final NetworkAPI _api;

  /// Returns `ok` when the API process is alive.
  Future<ApiResult<String>> health() {
    return _api.getText(endpoint: SalesApiPaths.health);
  }

  /// Returns `ready` when the API can serve traffic and the database is up.
  Future<ApiResult<String>> readiness() {
    return _api.getText(endpoint: SalesApiPaths.readiness);
  }

  /// Returns the Prometheus exposition text.
  Future<ApiResult<String>> metrics() {
    return _api.getText(endpoint: SalesApiPaths.metrics);
  }
}
