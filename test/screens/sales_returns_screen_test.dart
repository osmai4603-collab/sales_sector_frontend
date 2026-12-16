import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sales_api/sales_api.dart';
import 'package:sales_sector_frontend/application/features/features.dart';
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';
import 'package:sales_sector_frontend/repositories/repositories.dart';
import 'package:sales_sector_frontend/ui/screens/returns/return_lifecycle_stepper.dart';
import 'package:sales_sector_frontend/ui/screens/returns/sales_returns_screen.dart';

void main() {
  testWidgets('loads a return list from ReturnsController', (tester) async {
    final controller = ReturnsController(repository: _FakeReturnsRepository());
    await tester.pumpWidget(_ReturnsTestApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('RET-TEST-1'), findsWidgets);
    expect(find.text('Requested'), findsWidgets);
    expect(find.byKey(const ValueKey('returns-new-button')), findsOneWidget);
  });

  testWidgets('empty state is shown for an empty repository', (tester) async {
    final controller = ReturnsController(repository: _EmptyReturnsRepository());
    await tester.pumpWidget(_ReturnsTestApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('returns-empty')), findsOneWidget);
  });

  testWidgets('completed preview shows lifecycle and credit note', (
    tester,
  ) async {
    await tester.pumpWidget(
      _ReturnsTestApp(
        returnRecord: const SalesReturnRecord(
          returnNumber: 'RET-TEST-1',
          customerName: 'Test customer',
          invoiceNumber: 'INV-TEST-1',
          reason: 'Damaged packaging',
          requestedDate: '2026-12-11',
          stage: SalesReturnStage.completed,
          creditNoteNumber: 'CN-TEST-1',
        ),
      ),
    );

    expect(find.text('Completed'), findsWidgets);
    expect(find.text('Credit note automatically generated'), findsOneWidget);
    expect(find.textContaining('CN-TEST-1'), findsOneWidget);
  });

  testWidgets('reject remains disabled with GAP-008', (tester) async {
    await tester.pumpWidget(
      _ReturnsTestApp(
        returnRecord: const SalesReturnRecord(
          returnNumber: 'RET-TEST-1',
          customerName: 'Test customer',
          invoiceNumber: 'INV-TEST-1',
          reason: 'Inspection pending',
          requestedDate: '2026-12-11',
          stage: SalesReturnStage.requested,
        ),
      ),
    );

    expect(find.textContaining('GAP-008'), findsOneWidget);
  });
}

class _FakeReturnsRepository implements ReturnsRepository {
  final SalesReturn _return = const SalesReturn(
    id: 'return-1',
    originalInvoiceId: 'INV-TEST-1',
    returnNumber: 'RET-TEST-1',
    status: ReturnStatus.requested,
    reason: 'Damaged packaging',
    lines: [],
  );

  @override
  Future<ApiResult<PageResult<SalesReturn>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  }) async => ApiSuccess(
    PageResult<SalesReturn>(
      page: page,
      pageSize: pageSize,
      total: 1,
      items: [_return],
    ),
  );

  @override
  Future<ApiResult<SalesReturn>> get(
    String id, {
    RequestContext? context,
  }) async => ApiSuccess(_return);

  @override
  Future<ApiResult<SalesReturn>> request(
    SalesReturn request, {
    RequestContext? context,
  }) async => ApiSuccess(_return);

  @override
  Future<ApiResult<SalesReturn>> approve(
    String id, {
    RequestContext? context,
  }) async => ApiSuccess(_return);

  @override
  Future<ApiResult<SalesReturn>> inspect(
    String id, {
    RequestContext? context,
  }) async => ApiSuccess(_return);

  @override
  Future<ApiResult<SalesReturn>> complete(
    String id, {
    RequestContext? context,
  }) async => ApiSuccess(_return);

  @override
  Future<ApiResult<SalesReturn>> reject(
    String id, {
    RequestContext? context,
  }) async => ApiSuccess(_return);
}

class _EmptyReturnsRepository implements ReturnsRepository {
  @override
  Future<ApiResult<PageResult<SalesReturn>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  }) async => const ApiSuccess(
    PageResult<SalesReturn>(page: 1, pageSize: 20, total: 0, items: []),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ReturnsTestApp extends StatelessWidget {
  const _ReturnsTestApp({this.controller, this.returnRecord});

  final ReturnsController? controller;
  final SalesReturnRecord? returnRecord;

  @override
  Widget build(BuildContext context) => MaterialApp(
    locale: const Locale('en'),
    theme: const SalesCoreTheme().light,
    home: Scaffold(
      body: SalesReturnsScreen(
        returnsController: controller,
        returnRecord: returnRecord,
      ),
    ),
  );
}
