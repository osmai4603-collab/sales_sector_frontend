import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_api/sales_api.dart';
import 'package:sales_sector_frontend/application/features/quotations/quotations_controller.dart';
import 'package:sales_sector_frontend/repositories/quotations_repository.dart';
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';
import 'package:sales_sector_frontend/core/utils/currency_places.dart';
import 'package:sales_sector_frontend/core/utils/decimal_money.dart';
import 'package:sales_sector_frontend/ui/screens/pricing/pricing_draft_context.dart';
import 'package:sales_sector_frontend/ui/screens/quotations/quotations_screen.dart';
import 'package:sales_sector_frontend/ui/widgets/dirty_form_guard.dart';

void main() {
  testWidgets('shows quotation states and server actions', (tester) async {
    await tester.pumpWidget(_QuotationsTestApp());
    await tester.pumpAndSettle();

    expect(find.text('Draft'), findsWidgets);
    expect(find.text('Confirmed'), findsWidgets);
    expect(find.text('Expired'), findsWidgets);
    expect(find.text('Edit lines'), findsNothing);
    expect(find.text('Send'), findsNothing);
    expect(find.text('Reject'), findsNothing);
    expect(find.text('Cancel'), findsNothing);
    expect(find.text('Convert to order'), findsNothing);
    expect(find.text('Confirm quotation'), findsWidgets);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Expired'));
    await tester.pumpAndSettle();
    expect(find.text('Expired'), findsWidgets);
  });

  testWidgets('quotation list can navigate beyond the first page', (
    tester,
  ) async {
    await tester.pumpWidget(_QuotationsTestApp(paginated: true));
    await tester.pumpAndSettle();

    expect(find.text('Page 1 of 2 · Total 21'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('quotations-next-page')));
    await tester.pumpAndSettle();

    expect(find.text('Page 2 of 2 · Total 21'), findsOneWidget);
    expect(find.text('QT-2026-00408'), findsWidgets);
  });

  testWidgets('prefills create dialog with navigation context', (tester) async {
    final places = CurrencyPlaces.placesFor('KWD');
    await tester.pumpWidget(
      _QuotationsTestApp(
        initialCustomerId: 'customer-1042',
        initialDraft: PricingDraftContext(
          customerId: 'customer-1042',
          currency: 'KWD',
          lines: [
            PricingDraftLine(
              productId: 'product-1',
              sku: 'SKU-1',
              name: 'Server Product',
              quantity: DecimalMoney.parse('2', places: places),
              unitPrice: DecimalMoney.parse('45000', places: places),
              lineDiscountPct: DecimalMoney.zero(places: places),
              taxRate: DecimalMoney.zero(places: places),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('customer-1042'), findsWidgets);
    await tester.tap(find.text('New quotation'));
    await tester.pumpAndSettle();

    final dialog = find.byType(AlertDialog);
    expect(
      tester
          .widget<TextFormField>(
            find.descendant(
              of: dialog,
              matching: find.byKey(
                const ValueKey('quotation-create-customer-field'),
              ),
            ),
          )
          .controller!
          .text,
      'customer-1042',
    );
    expect(
      tester
          .widget<TextFormField>(
            find.descendant(
              of: dialog,
              matching: find.byKey(
                const ValueKey('quotation-create-currency-field'),
              ),
            ),
          )
          .controller!
          .text,
      'KWD',
    );
  });

  testWidgets('gates create and confirm by their separate permissions', (
    tester,
  ) async {
    await tester.pumpWidget(
      _QuotationsTestApp(
        key: const ValueKey('quotation-create-enabled'),
        canCreateQuotation: true,
        canConfirmQuotation: false,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('quotation-new-button')), findsOneWidget);
    expect(find.text('Confirm quotation'), findsNothing);

    await tester.pumpWidget(
      _QuotationsTestApp(
        key: const ValueKey('quotation-create-disabled'),
        canCreateQuotation: false,
        canConfirmQuotation: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('quotation-new-button')), findsNothing);
    expect(find.text('Confirm quotation'), findsWidgets);
  });

  testWidgets('validates Gregorian dates and guards customer navigation', (
    tester,
  ) async {
    await tester.pumpWidget(_QuotationsTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('New quotation'));
    await tester.pumpAndSettle();
    final issueDateField = find.byKey(const ValueKey('quotation-create-issue'));
    await tester.ensureVisible(issueDateField);
    await tester.enterText(issueDateField, '2026-02-31');
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(find.text('Invalid Gregorian date'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Cancel'),
      ),
    );
    await tester.pumpAndSettle();

    final customersLink = find.byKey(
      const ValueKey('quotations-customers-link'),
    );
    await tester.ensureVisible(customersLink);
    await tester.tap(customersLink);
    await tester.pumpAndSettle();
    expect(find.text('Customers route'), findsOneWidget);
  });
}

class _FakeQuotationsRepository implements QuotationsRepository {
  _FakeQuotationsRepository({this.paginated = false});

  final bool paginated;

  Quotation _quotation({
    required String id,
    required String number,
    required String status,
  }) => Quotation(
    id: id,
    tenantId: 'tenant',
    companyId: 'company',
    customerId: 'CUST-1042',
    quotationNumber: number,
    status: status,
    issueDate: DateTime.utc(2026, 1, 1),
    validUntil: status == 'Expired'
        ? DateTime.utc(2025, 12, 1)
        : DateTime.utc(2027, 1, 1),
    currency: 'YER',
    subtotal: '100',
    discountTotal: '0',
    taxTotal: '5',
    total: '105',
    lines: const [
      QuotationLine(
        id: 'line-1',
        productId: 'product-1',
        quantity: '1',
        unitPrice: '100',
        lineTotal: '100',
      ),
    ],
  );

  @override
  Future<ApiResult<PageResult<Quotation>>> list({
    int page = 1,
    int pageSize = 20,
    String? query,
    String? status,
    String? customerId,
    RequestContext? context,
  }) async {
    final allItems = [
      _quotation(
        id: 'quotation-draft',
        number: 'QT-2026-00412',
        status: 'Draft',
      ),
      _quotation(
        id: 'quotation-confirmed',
        number: 'QT-2026-00409',
        status: 'Confirmed',
      ),
      _quotation(
        id: 'quotation-expired',
        number: 'QT-2026-00395',
        status: 'Expired',
      ),
    ];
    if (paginated) {
      return ApiSuccess(
        PageResult<Quotation>(
          page: page,
          pageSize: pageSize,
          total: 21,
          items: [
            page == 1
                ? allItems.first
                : _quotation(
                    id: 'quotation-next',
                    number: 'QT-2026-00408',
                    status: 'Draft',
                  ),
          ],
        ),
      );
    }
    final normalizedStatus = status?.toLowerCase();
    final normalizedQuery = query?.toLowerCase();
    final items = allItems.where((quotation) {
      return (normalizedStatus == null ||
              quotation.status.toLowerCase() == normalizedStatus) &&
          (normalizedQuery == null ||
              quotation.quotationNumber.toLowerCase().contains(
                normalizedQuery,
              )) &&
          (customerId == null || quotation.customerId == customerId);
    }).toList();
    return ApiSuccess(
      PageResult<Quotation>(
        page: page,
        pageSize: pageSize,
        total: items.length,
        items: items,
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _QuotationsTestApp extends StatefulWidget {
  const _QuotationsTestApp({
    super.key,
    this.canCreateQuotation = true,
    this.canConfirmQuotation = true,
    this.paginated = false,
    this.initialCustomerId,
    this.initialDraft,
  });

  final bool canCreateQuotation;
  final bool canConfirmQuotation;
  final bool paginated;
  final String? initialCustomerId;
  final PricingDraftContext? initialDraft;

  @override
  State<_QuotationsTestApp> createState() => _QuotationsTestAppState();
}

class _QuotationsTestAppState extends State<_QuotationsTestApp> {
  final _guard = DirtyFormGuard();
  late final _controller = QuotationsController(
    repository: _FakeQuotationsRepository(paginated: widget.paginated),
  );
  late final _router = GoRouter(
    initialLocation: '/quotations',
    routes: [
      GoRoute(
        path: '/quotations',
        onExit: (context, state) => _guard.confirmExit(context),
        builder: (context, state) => Scaffold(
          body: QuotationsScreen(
            dirtyFormGuard: _guard,
            controller: _controller,
            canCreateQuotation: widget.canCreateQuotation,
            canConfirmQuotation: widget.canConfirmQuotation,
            initialCustomerId: widget.initialCustomerId,
            initialDraft: widget.initialDraft,
          ),
        ),
      ),
      GoRoute(
        path: '/customers',
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('Customers route'))),
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    _guard.dispose();
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    locale: const Locale('en'),
    supportedLocales: const [Locale('en'), Locale('ar')],
    theme: const SalesCoreTheme().light,
    routerConfig: _router,
  );
}
