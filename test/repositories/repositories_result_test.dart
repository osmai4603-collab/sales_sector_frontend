import 'package:flutter_test/flutter_test.dart';
import 'package:sales_api/sales_api.dart';
import 'package:sales_sector_frontend/repositories/repositories.dart';

class _FakeNetworkApi implements NetworkAPI {
  _FakeNetworkApi({this.fail = false});

  final bool fail;

  @override
  Future<ApiResult<String>> getText({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    if (fail) return const ApiFailure(NetworkError());
    return const ApiSuccess('ok');
  }

  @override
  Future<ApiResult<T>> post<T>({
    required String endpoint,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    void Function(int sent, int total)? onSendProgress,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    if (fail) return ApiFailure<T>(const NetworkError());
    return ApiSuccess<T>(
      fromJson({
        'access_token': 'access',
        'refresh_token': 'refresh',
        'token_type': 'Bearer',
        'expires_in': 3600,
        'user': {
          'id': 'u1',
          'full_name': 'Test User',
          'username': 'test',
          'email': 'test@example.com',
        },
      }),
    );
  }

  @override
  Future<void> onLogin(UserAuth token) async {}

  @override
  Future<void> onLogout() async {}

  @override
  Future<void> onRefreshToken(UserAuth token) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('observability repository preserves ApiSuccess', () async {
    final client = SalesClient(_FakeNetworkApi());
    await client.init();
    final repository = ObservabilityRepositoryImpl(client.observability);

    final result = await repository.health();

    expect(result.isSuccess, isTrue);
    expect(result.data, 'ok');
  });

  test('observability repository preserves ApiFailure', () async {
    final client = SalesClient(_FakeNetworkApi(fail: true));
    await client.init();
    final repository = ObservabilityRepositoryImpl(client.observability);

    final result = await repository.health();

    expect(result.isFailure, isTrue);
    expect(result.error, isA<NetworkError>());
  });

  test('auth repository preserves typed success and invokes login', () async {
    final client = SalesClient(_FakeNetworkApi());
    await client.init();
    final repository = AuthRepositoryImpl(client);

    final result = await repository.login('test', 'password');

    expect(result.isSuccess, isTrue);
    expect(result.data.accessToken, 'access');
  });

  test('auth repository preserves typed failure', () async {
    final client = SalesClient(_FakeNetworkApi(fail: true));
    await client.init();
    final repository = AuthRepositoryImpl(client);

    final result = await repository.login('test', 'password');

    expect(result.isFailure, isTrue);
    expect(result.error, isA<NetworkError>());
  });
}
