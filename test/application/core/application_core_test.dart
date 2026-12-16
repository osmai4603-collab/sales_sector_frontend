import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sales_api/sales_api.dart';
import 'package:sales_sector_frontend/application/core/application_core.dart';
import 'package:sales_sector_frontend/ui/widgets/global_error_controller.dart';

class TestCubit extends BaseCubit<int> {
  TestCubit({super.globalErrorController}) : super(0);
}

void main() {
  test('async, paged, and command states preserve typed variants', () {
    const loading = AsyncLoading<int>();
    const refreshing = AsyncRefreshing<int>(7);
    const success = AsyncSuccess<int>(8);
    const empty = AsyncEmpty<int>();
    const failure = AsyncFailure<int>(NetworkError());
    const paged = PagedSuccess<int>(
      items: [1, 2],
      page: 0,
      pageSize: 20,
      total: 2,
    );
    const command = CommandSubmitting<int>();

    expect(loading, isA<AsyncLoading<int>>());
    expect(refreshing.data, 7);
    expect(success.data, 8);
    expect(empty, isA<AsyncEmpty<int>>());
    expect(failure.error, isA<NetworkError>());
    expect(paged.items, [1, 2]);
    expect(command, isA<CommandSubmitting<int>>());
  });

  test('runCommand prevents double submit for the same key', () async {
    final cubit = TestCubit();
    final completer = Completer<ApiResult<String>>();

    final first = cubit.runCommand<String>(() => completer.future);
    final duplicate = cubit.runCommand<String>(() async {
      return ApiResult<String>.success('duplicate');
    });

    expect(await duplicate, isNull);
    expect(cubit.isCommandRunning(), isTrue);

    completer.complete(ApiResult<String>.success('first'));
    expect((await first)?.data, 'first');
    expect(cubit.isCommandRunning(), isFalse);
    await cubit.close();
  });

  test(
    'independent command keys are allowed and runCommandState reports state',
    () async {
      final cubit = TestCubit();

      final success = await cubit.runCommandState<String>(
        () async => ApiResult<String>.success('saved'),
        key: 'create',
      );
      final failure = await cubit.runCommandState<String>(
        () async => ApiResult<String>.failure(
          const ValidationError(
            'Invalid name',
            details: {
              'fieldErrors': {
                'name': ['Name is required'],
              },
            },
          ),
        ),
        key: 'validate',
      );

      expect(success, isA<CommandSuccess<String>>());
      expect((success as CommandSuccess<String>).result, 'saved');
      expect(failure, isA<CommandFailure<String>>());
      expect(cubit.fieldErrors((failure as CommandFailure<String>).error), {
        'name': 'Name is required',
      });
      await cubit.close();
    },
  );

  test(
    'global errors route to GlobalErrorController except field errors',
    () async {
      final global = GlobalErrorController();
      final cubit = TestCubit(globalErrorController: global);

      await cubit.runCommand<String>(
        () async => ApiResult<String>.failure(
          const ServerError(message: 'Server unavailable', statusCode: 503),
        ),
      );
      expect(global.error?.status, 503);

      global.hide();
      await cubit.runCommand<String>(
        () async => ApiResult<String>.failure(
          const ConflictError('The resource changed'),
        ),
        key: 'conflict',
      );
      expect(global.error, isNull);
      await cubit.close();
    },
  );

  test('invalidateCommands invalidates an in-flight result', () async {
    final cubit = TestCubit();
    final completer = Completer<ApiResult<String>>();

    final pending = cubit.runCommand<String>(() => completer.future);
    cubit.invalidateCommands();
    completer.complete(ApiResult<String>.success('stale'));

    expect(await pending, isNull);
    expect(cubit.isCommandRunning(), isFalse);
    await cubit.close();
  });

  test('invalidateCommands suppresses stale failure publication', () async {
    final global = GlobalErrorController();
    final cubit = TestCubit(globalErrorController: global);
    final completer = Completer<ApiResult<String>>();

    final pending = cubit.runCommand<String>(() => completer.future);
    cubit.invalidateCommands();
    completer.complete(
      ApiResult<String>.failure(
        const ServerError(message: 'stale server error', statusCode: 500),
      ),
    );

    expect(await pending, isNull);
    expect(global.error, isNull);
    await cubit.close();
  });
}
