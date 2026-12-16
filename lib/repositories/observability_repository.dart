import 'package:sales_api/sales_api.dart';

abstract interface class ObservabilityRepository {
  Future<ApiResult<String>> health();
  Future<ApiResult<String>> readiness();
  Future<ApiResult<String>> metrics();
}

class ObservabilityRepositoryImpl implements ObservabilityRepository {
  const ObservabilityRepositoryImpl(this._api);
  final ObservabilityApi _api;

  @override
  Future<ApiResult<String>> health() => _api.health();
  @override
  Future<ApiResult<String>> readiness() => _api.readiness();
  @override
  Future<ApiResult<String>> metrics() => _api.metrics();
}
