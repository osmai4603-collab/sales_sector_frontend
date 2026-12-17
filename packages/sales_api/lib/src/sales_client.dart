import 'api/api.dart';
import 'models/user_auth.dart';
import 'network/network_api.dart';
import 'network/network_result.dart';

/// Typed facade over the sales backend REST contract.
///
/// Every module documented in `sales_backend/docs/openapi/v1/openapi.yaml` is
/// exposed as a dedicated, typed API object.
class SalesClient {
  SalesClient(this._api) {
    customers = CustomersApi(_api);
    catalog = CatalogApi(_api);
    pricing = PricingApi(_api);
    quotations = QuotationsApi(_api);
    orders = OrdersApi(_api);
    fulfillment = FulfillmentApi(_api);
    invoicing = InvoicingApi(_api);
    payments = PaymentsApi(_api);
    returns = ReturnsApi(_api);
    reports = ReportsApi(_api);
    observability = ObservabilityApi(_api);
  }

  final NetworkAPI _api;

  late final CustomersApi customers;
  late final CatalogApi catalog;
  late final PricingApi pricing;
  late final QuotationsApi quotations;
  late final OrdersApi orders;
  late final FulfillmentApi fulfillment;
  late final InvoicingApi invoicing;
  late final PaymentsApi payments;
  late final ReturnsApi returns;
  late final ReportsApi reports;
  late final ObservabilityApi observability;

  bool _hasInitBefore = false;

  /// Kept for backwards compatibility with the previous bootstrap flow.
  Future<void> init() async {
    if (_hasInitBefore) {
      throw StateError('Can not init sales client apis twice.');
    }
    _hasInitBefore = true;
  }

  /// Authenticates against a companion identity service, when one is used.
  ///
  /// The sales backend itself validates externally issued JWTs and does not
  /// expose `/auth/*` routes.
  Future<ApiResult<UserAuth>> login(String username, String password) async {
    final result = await _api.post(
      endpoint: SalesApiPaths.authLogin,
      data: {'username': username, 'password': password},
      fromJson: UserAuth.fromJson,
    );
    if (result.isSuccess) {
      await _api.onLogin(result.data);
    }
    return result;
  }

  Future<ApiResult<bool>> logout() async {
    final result = await _api.post(
      endpoint: SalesApiPaths.authLogout,
      fromJson: (data) => data['logout'] == true,
    );
    if (result.isSuccess) {
      await _api.onLogout();
    }
    return result;
  }

  Future<ApiResult<UserAuth>> refreshToken({String? refreshToken}) async {
    final result = await _api.post(
      endpoint: SalesApiPaths.authRefresh,
      data: refreshToken == null ? null : {'refresh_token': refreshToken},
      fromJson: UserAuth.fromJson,
    );
    if (result.isSuccess) {
      await _api.onRefreshToken(result.data);
    }
    return result;
  }
}
