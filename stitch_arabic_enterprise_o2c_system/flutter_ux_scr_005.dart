import 'dart:async';
import 'package:flutter/material.dart';

// ============================================================================
// 1. DESIGN SYSTEM TOKENS (WCAG 2.2 AA — Light & Dark Modes)
//    Note: Per DESIGN.md, this system uses flat neutral surfaces and 1px
//    borders with zero decorative gradients.
// ============================================================================

class QuotationsPalette {
  final Color canvas;
  final Color surface;
  final Color onSurface;
  final Color onSurfaceSecondary;
  final Color subtle;
  final Color onSubtle;
  final Color borderDefault;
  final Color borderControl;
  final Color primary;
  final Color onPrimary;
  final Color focusRing;
  final Color info;
  final Color onInfo;
  final Color success;
  final Color onSuccess;
  final Color warning;
  final Color onWarning;
  final Color danger;
  final Color onDanger;

  const QuotationsPalette({
    required this.canvas,
    required this.surface,
    required this.onSurface,
    required this.onSurfaceSecondary,
    required this.subtle,
    required this.onSubtle,
    required this.borderDefault,
    required this.borderControl,
    required this.primary,
    required this.onPrimary,
    required this.focusRing,
    required this.info,
    required this.onInfo,
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
    required this.danger,
    required this.onDanger,
  });

  static const QuotationsPalette light = QuotationsPalette(
    canvas: Color(0xFFF6F8FA),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF1F2328),
    onSurfaceSecondary: Color(0xFF57606A),
    subtle: Color(0xFFEEF2F6),
    onSubtle: Color(0xFF1F2328),
    borderDefault: Color(0xFFD0D7DE),
    borderControl: Color(0xFF858E98),
    primary: Color(0xFF0969DA),
    onPrimary: Color(0xFFFFFFFF),
    focusRing: Color(0xFF0550AE),
    info: Color(0xFFDDF4FF),
    onInfo: Color(0xFF0550AE),
    success: Color(0xFFDAFBE1),
    onSuccess: Color(0xFF116329),
    warning: Color(0xFFFFF8C5),
    onWarning: Color(0xFF7D4E00),
    danger: Color(0xFFFFEBE9),
    onDanger: Color(0xFFA40E26),
  );

  static const QuotationsPalette dark = QuotationsPalette(
    canvas: Color(0xFF0D1117),
    surface: Color(0xFF161B22),
    onSurface: Color(0xFFF0F6FC),
    onSurfaceSecondary: Color(0xFF9198A1),
    subtle: Color(0xFF1F2630),
    onSubtle: Color(0xFFF0F6FC),
    borderDefault: Color(0xFF30363D),
    borderControl: Color(0xFF6E7681),
    primary: Color(0xFF4493F8),
    onPrimary: Color(0xFF0D1117),
    focusRing: Color(0xFF79C0FF),
    info: Color(0xFF12263A),
    onInfo: Color(0xFF79C0FF),
    success: Color(0xFF12261E),
    onSuccess: Color(0xFF3FB950),
    warning: Color(0xFF2D2206),
    onWarning: Color(0xFFD29922),
    danger: Color(0xFF331418),
    onDanger: Color(0xFFFF7B72),
  );
}

class QuotationsSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class QuotationsRadii {
  static const double control = 6;
  static const double card = 6;
  static const double pill = 9999;
}

class QuotationsTypography {
  static const String sansFont = 'IBM Plex Sans Arabic';
  static const String monoFont = 'IBM Plex Mono';

  static TextStyle display(Color color) => TextStyle(
    fontFamily: sansFont,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.35,
    color: color,
  );

  static TextStyle heading(Color color, {bool numeric = false}) => TextStyle(
    fontFamily: numeric ? monoFont : sansFont,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: color,
    fontFeatures: numeric ? const [FontFeature.tabularFigures()] : null,
  );

  static TextStyle body(Color color) => TextStyle(
    fontFamily: sansFont,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: color,
  );

  static TextStyle label(Color color) => TextStyle(
    fontFamily: sansFont,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: color,
  );

  static TextStyle caption(Color color, {bool numeric = false}) => TextStyle(
    fontFamily: numeric ? monoFont : sansFont,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: color,
    fontFeatures: numeric ? const [FontFeature.tabularFigures()] : null,
  );

  static TextStyle numeric(Color color) => TextStyle(
    fontFamily: monoFont,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: color,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

// ============================================================================
// 2. DATA MODELS (Injected into UI)
// ============================================================================

enum QuotationsLanguage { ar, en }

enum QuotationStatus { draft, confirmed, expired }

enum QuotationStatusFilter { all, draft, confirmed, expired }

class QuotationsScopeModel {
  final String tenantId;
  final String companyId;
  final String userNameAr;
  final String userNameEn;
  final String userInitial;

  const QuotationsScopeModel({
    required this.tenantId,
    required this.companyId,
    required this.userNameAr,
    required this.userNameEn,
    required this.userInitial,
  });
}

class QuotationsNavItemModel {
  final String id;
  final String labelAr;
  final String labelEn;
  final IconData icon;
  final bool isLocked;

  const QuotationsNavItemModel({
    required this.id,
    required this.labelAr,
    required this.labelEn,
    required this.icon,
    this.isLocked = false,
  });
}

class QuotationLineModel {
  final String id;
  final String sku;
  final String nameAr;
  final String nameEn;
  final int quantity;
  final String unitPriceFormatted;
  final String lineTotalFormatted;

  const QuotationLineModel({
    required this.id,
    required this.sku,
    required this.nameAr,
    required this.nameEn,
    required this.quantity,
    required this.unitPriceFormatted,
    required this.lineTotalFormatted,
  });
}

class QuotationModel {
  final String number;
  final String customerCode;
  final String customerNameAr;
  final String customerNameEn;
  final String issueDate;
  final String validUntil;
  final String currencyCode;
  final String formattedTotal;
  final String subtotalFormatted;
  final String taxFormatted;
  final String grandTotalFormatted;
  final QuotationStatus status;
  final List<QuotationLineModel> lines;

  const QuotationModel({
    required this.number,
    required this.customerCode,
    required this.customerNameAr,
    required this.customerNameEn,
    required this.issueDate,
    required this.validUntil,
    required this.currencyCode,
    required this.formattedTotal,
    required this.subtotalFormatted,
    required this.taxFormatted,
    required this.grandTotalFormatted,
    required this.status,
    required this.lines,
  });

  QuotationModel copyWith({
    String? issueDate,
    String? validUntil,
    QuotationStatus? status,
  }) {
    return QuotationModel(
      number: number,
      customerCode: customerCode,
      customerNameAr: customerNameAr,
      customerNameEn: customerNameEn,
      issueDate: issueDate ?? this.issueDate,
      validUntil: validUntil ?? this.validUntil,
      currencyCode: currencyCode,
      formattedTotal: formattedTotal,
      subtotalFormatted: subtotalFormatted,
      taxFormatted: taxFormatted,
      grandTotalFormatted: grandTotalFormatted,
      status: status ?? this.status,
      lines: lines,
    );
  }
}

class QuotationsWorkspaceData {
  final QuotationsScopeModel scope;
  final List<QuotationsNavItemModel> readyNavItems;
  final List<QuotationsNavItemModel> commercialNavItems;
  final String gap014NoticeAr;
  final String gap014NoticeEn;
  final String expiredRuleNoteAr;
  final String expiredRuleNoteEn;
  final List<QuotationModel> quotations;

  const QuotationsWorkspaceData({
    required this.scope,
    required this.readyNavItems,
    required this.commercialNavItems,
    required this.gap014NoticeAr,
    required this.gap014NoticeEn,
    required this.expiredRuleNoteAr,
    required this.expiredRuleNoteEn,
    required this.quotations,
  });

  factory QuotationsWorkspaceData.sample() {
    return const QuotationsWorkspaceData(
      scope: QuotationsScopeModel(
        tenantId: 'tenant-01',
        companyId: 'comp-ye-01',
        userNameAr: 'مدير المبيعات',
        userNameEn: 'Sales Manager',
        userInitial: 'م',
      ),
      readyNavItems: [
        QuotationsNavItemModel(
          id: 'reports',
          labelAr: 'التقارير والعمليات',
          labelEn: 'Reports & Operations',
          icon: Icons.bar_chart_outlined,
        ),
        QuotationsNavItemModel(
          id: 'catalog',
          labelAr: 'كتالوج المنتجات',
          labelEn: 'Product Catalog',
          icon: Icons.inventory_2_outlined,
        ),
        QuotationsNavItemModel(
          id: 'pricing',
          labelAr: 'محاكي التسعير',
          labelEn: 'Pricing Simulator',
          icon: Icons.calculate_outlined,
        ),
      ],
      commercialNavItems: [
        QuotationsNavItemModel(
          id: 'customers',
          labelAr: 'العملاء',
          labelEn: 'Customers',
          icon: Icons.group_outlined,
        ),
        QuotationsNavItemModel(
          id: 'quotations',
          labelAr: 'عروض الأسعار',
          labelEn: 'Quotations',
          icon: Icons.request_quote_outlined,
        ),
        QuotationsNavItemModel(
          id: 'orders',
          labelAr: 'أوامر البيع',
          labelEn: 'Sales Orders',
          icon: Icons.shopping_cart_outlined,
          isLocked: true,
        ),
        QuotationsNavItemModel(
          id: 'deliveries',
          labelAr: 'التسليمات',
          labelEn: 'Deliveries',
          icon: Icons.local_shipping_outlined,
          isLocked: true,
        ),
        QuotationsNavItemModel(
          id: 'invoices',
          labelAr: 'الفواتير',
          labelEn: 'Invoices',
          icon: Icons.receipt_long_outlined,
          isLocked: true,
        ),
        QuotationsNavItemModel(
          id: 'payments',
          labelAr: 'المدفوعات',
          labelEn: 'Payments',
          icon: Icons.payments_outlined,
          isLocked: true,
        ),
        QuotationsNavItemModel(
          id: 'returns',
          labelAr: 'المرتجعات',
          labelEn: 'Sales Returns',
          icon: Icons.assignment_return_outlined,
          isLocked: true,
        ),
      ],
      gap014NoticeAr:
          'إجراءات الإرسال والإلغاء والتحويل إلى أمر بيع غير متاحة في هذا الإصدار (GAP-014).',
      gap014NoticeEn:
          'Send, cancel, and convert-to-sales-order actions are unavailable in this release (GAP-014).',
      expiredRuleNoteAr:
          'يُعطَّل زر التأكيد تلقائيًا عند انتهاء الصلاحية (409 ErrQuotationExpired).',
      expiredRuleNoteEn:
          'Confirmation is automatically disabled upon expiration (409 ErrQuotationExpired).',
      quotations: [
        QuotationModel(
          number: 'QT-2026-00412',
          customerCode: 'CUST-1042',
          customerNameAr: 'شركة النخبة للتجارة والمقاولات',
          customerNameEn: 'Al-Nukhba Trading & Contracting Co.',
          issueDate: '2026-12-08',
          validUntil: '2026-12-22',
          currencyCode: 'YER',
          formattedTotal: '123,375.000 YER',
          subtotalFormatted: '115,000.000 YER',
          taxFormatted: '5,550.000 YER',
          grandTotalFormatted: '120,550.000',
          status: QuotationStatus.draft,
          lines: [
            QuotationLineModel(
              id: 'ql-1',
              sku: 'SKU-1042',
              nameAr: 'وحدة تحكم صناعية قياسية',
              nameEn: 'Standard Industrial Control Unit',
              quantity: 2,
              unitPriceFormatted: '45,000.000',
              lineTotalFormatted: '91,350.000',
            ),
            QuotationLineModel(
              id: 'ql-2',
              sku: 'SRV-2010',
              nameAr: 'خدمة التركيب والمعايرة',
              nameEn: 'Installation & Calibration Service',
              quantity: 2,
              unitPriceFormatted: '12,500.000',
              lineTotalFormatted: '25,200.000',
            ),
          ],
        ),
        QuotationModel(
          number: 'QT-2026-00409',
          customerCode: 'CUST-1041',
          customerNameAr: 'مؤسسة الأفق للتوريدات الصناعية',
          customerNameEn: 'Al-Ufuq Industrial Supplies Est.',
          issueDate: '2026-12-04',
          validUntil: '2026-12-18',
          currencyCode: 'SAR',
          formattedTotal: '48,200.00 SAR',
          subtotalFormatted: '45,904.76 SAR',
          taxFormatted: '2,295.24 SAR',
          grandTotalFormatted: '48,200.00',
          status: QuotationStatus.confirmed,
          lines: [
            QuotationLineModel(
              id: 'ql-3',
              sku: 'SKU-1088',
              nameAr: 'حساس ضغط رقمي عالي الدقة',
              nameEn: 'High-Precision Digital Pressure Sensor',
              quantity: 4,
              unitPriceFormatted: '11,476.19',
              lineTotalFormatted: '48,200.00',
            ),
          ],
        ),
        QuotationModel(
          number: 'QT-2026-00395',
          customerCode: 'CUST-1038',
          customerNameAr: 'شركة رواد الطاقة والخدمات',
          customerNameEn: 'Ruwad Energy & Services Co.',
          issueDate: '2026-11-15',
          validUntil: '2026-11-30',
          currencyCode: 'YER',
          formattedTotal: '920,000.000 YER',
          subtotalFormatted: '876,190.476 YER',
          taxFormatted: '43,809.524 YER',
          grandTotalFormatted: '920,000.000',
          status: QuotationStatus.expired,
          lines: [
            QuotationLineModel(
              id: 'ql-4',
              sku: 'SKU-1120',
              nameAr: 'صمام تحكم هيدروليكي ثنائي',
              nameEn: 'Dual Hydraulic Control Valve',
              quantity: 10,
              unitPriceFormatted: '87,619.048',
              lineTotalFormatted: '920,000.000',
            ),
          ],
        ),
      ],
    );
  }
}

// ============================================================================
// 3. MAIN STATEFUL SCREEN
// ============================================================================

class QuotationsWorkspaceScreen extends StatefulWidget {
  final QuotationsWorkspaceData data;
  final ValueChanged<String>? onNavigate;
  final ValueChanged<QuotationModel>? onConfirmQuotation;
  final VoidCallback? onCreateQuotation;

  const QuotationsWorkspaceScreen({
    super.key,
    required this.data,
    this.onNavigate,
    this.onConfirmQuotation,
    this.onCreateQuotation,
  });

  @override
  State<QuotationsWorkspaceScreen> createState() =>
      _QuotationsWorkspaceScreenState();
}

class _QuotationsWorkspaceScreenState extends State<QuotationsWorkspaceScreen> {
  bool _isDarkMode = false;
  QuotationsLanguage _language = QuotationsLanguage.ar;
  bool _isSidebarOpen = true;
  String _activeNavId = 'quotations';
  String _searchQuery = '';
  String _customerFilter = 'ALL';
  QuotationStatusFilter _statusFilter = QuotationStatusFilter.all;
  late List<QuotationModel> _quotations;
  late String _selectedQuotationNumber;
  bool _isConfirming = false;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _quotations = List<QuotationModel>.from(widget.data.quotations);
    _selectedQuotationNumber = _quotations.isNotEmpty
        ? _quotations.first.number
        : '';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  QuotationsPalette get _palette =>
      _isDarkMode ? QuotationsPalette.dark : QuotationsPalette.light;

  bool get _isAr => _language == QuotationsLanguage.ar;

  List<QuotationModel> get _filteredQuotations {
    final q = _searchQuery.trim().toLowerCase();
    return _quotations.where((item) {
      if (_customerFilter != 'ALL' && item.customerCode != _customerFilter) {
        return false;
      }
      final matchesStatus = switch (_statusFilter) {
        QuotationStatusFilter.all => true,
        QuotationStatusFilter.draft => item.status == QuotationStatus.draft,
        QuotationStatusFilter.confirmed =>
          item.status == QuotationStatus.confirmed,
        QuotationStatusFilter.expired => item.status == QuotationStatus.expired,
      };
      if (!matchesStatus) return false;
      if (q.isEmpty) return true;
      return item.number.toLowerCase().contains(q) ||
          item.customerNameAr.toLowerCase().contains(q) ||
          item.customerNameEn.toLowerCase().contains(q);
    }).toList();
  }

  QuotationModel? get _selectedQuotation {
    final list = _filteredQuotations;
    if (list.isEmpty) return null;
    for (final q in list) {
      if (q.number == _selectedQuotationNumber) return q;
    }
    return list.first;
  }

  bool _isValidDateOrder(QuotationModel q) {
    final issue = DateTime.tryParse(q.issueDate);
    final valid = DateTime.tryParse(q.validUntil);
    if (issue == null || valid == null) return false;
    return !valid.isBefore(issue);
  }

  void _updateSelectedDates({String? issueDate, String? validUntil}) {
    final selected = _selectedQuotation;
    if (selected == null) return;
    setState(() {
      final index = _quotations.indexWhere((q) => q.number == selected.number);
      if (index != -1) {
        _quotations[index] = selected.copyWith(
          issueDate: issueDate,
          validUntil: validUntil,
        );
      }
    });
  }

  Future<void> _confirmSelectedQuotation() async {
    final selected = _selectedQuotation;
    if (selected == null ||
        selected.status != QuotationStatus.draft ||
        !_isValidDateOrder(selected) ||
        _isConfirming) {
      return;
    }
    setState(() => _isConfirming = true);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    setState(() {
      final index = _quotations.indexWhere((q) => q.number == selected.number);
      if (index != -1) {
        _quotations[index] = selected.copyWith(
          status: QuotationStatus.confirmed,
        );
      }
      _isConfirming = false;
    });
    widget.onConfirmQuotation?.call(selected);
  }

  @override
  Widget build(BuildContext context) {
    final palette = _palette;
    final filtered = _filteredQuotations;
    final selected = _selectedQuotation;

    return Directionality(
      textDirection: _isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: palette.canvas,
        body: Column(
          children: [
            QuotationsTopUtilityBar(
              palette: palette,
              isAr: _isAr,
              isDarkMode: _isDarkMode,
              scope: widget.data.scope,
              onToggleSidebar: () {
                setState(() => _isSidebarOpen = !_isSidebarOpen);
              },
              onSelectLanguage: (lang) {
                setState(() => _language = lang);
              },
              onToggleTheme: () {
                setState(() => _isDarkMode = !_isDarkMode);
              },
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isDesktop = constraints.maxWidth >= 1024;
                  final showSidebar = isDesktop && _isSidebarOpen;

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (showSidebar)
                        QuotationsNavigationSidebar(
                          palette: palette,
                          isAr: _isAr,
                          readyItems: widget.data.readyNavItems,
                          commercialItems: widget.data.commercialNavItems,
                          activeNavId: _activeNavId,
                          onSelectNav: (id) {
                            setState(() => _activeNavId = id);
                            widget.onNavigate?.call(id);
                          },
                        ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(QuotationsSpacing.xl),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1440),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  QuotationsPageHeader(
                                    palette: palette,
                                    isAr: _isAr,
                                    onNewQuotation: widget.onCreateQuotation,
                                  ),
                                  const SizedBox(height: QuotationsSpacing.lg),
                                  QuotationsFilterBar(
                                    palette: palette,
                                    isAr: _isAr,
                                    searchController: _searchController,
                                    customerFilter: _customerFilter,
                                    statusFilter: _statusFilter,
                                    onSearchChanged: (val) {
                                      setState(() => _searchQuery = val);
                                    },
                                    onCustomerChanged: (val) {
                                      setState(() => _customerFilter = val);
                                    },
                                    onStatusChanged: (val) {
                                      setState(() => _statusFilter = val);
                                    },
                                  ),
                                  const SizedBox(height: QuotationsSpacing.lg),
                                  QuotationsListTable(
                                    palette: palette,
                                    isAr: _isAr,
                                    quotations: filtered,
                                    selectedNumber: selected?.number,
                                    onSelectQuotation: (q) {
                                      setState(
                                        () =>
                                            _selectedQuotationNumber = q.number,
                                      );
                                    },
                                  ),
                                  const SizedBox(height: QuotationsSpacing.lg),
                                  Gap014InfoBanner(
                                    palette: palette,
                                    text: _isAr
                                        ? widget.data.gap014NoticeAr
                                        : widget.data.gap014NoticeEn,
                                  ),
                                  if (selected != null) ...[
                                    const SizedBox(
                                      height: QuotationsSpacing.lg,
                                    ),
                                    _buildDetailWorkspace(
                                      palette: palette,
                                      isDesktop: isDesktop,
                                      selected: selected,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailWorkspace({
    required QuotationsPalette palette,
    required bool isDesktop,
    required QuotationModel selected,
  }) {
    final datesValid = _isValidDateOrder(selected);
    final leftRegion = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QuotationHeaderFieldsCard(
          palette: palette,
          isAr: _isAr,
          quotation: selected,
          datesValid: datesValid,
          onIssueDateChanged: (v) => _updateSelectedDates(issueDate: v),
          onValidUntilChanged: (v) => _updateSelectedDates(validUntil: v),
        ),
        const SizedBox(height: QuotationsSpacing.lg),
        QuotationLinesTable(
          palette: palette,
          isAr: _isAr,
          lines: selected.lines,
        ),
      ],
    );

    final canConfirm = selected.status == QuotationStatus.draft && datesValid;
    final summaryCard = QuotationStickySummaryCard(
      palette: palette,
      isAr: _isAr,
      quotation: selected,
      canConfirm: canConfirm,
      isConfirming: _isConfirming,
      expiredRuleNote: _isAr
          ? widget.data.expiredRuleNoteAr
          : widget.data.expiredRuleNoteEn,
      onConfirm: _confirmSelectedQuotation,
    );

    if (!isDesktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          leftRegion,
          const SizedBox(height: QuotationsSpacing.lg),
          summaryCard,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 8, child: leftRegion),
        const SizedBox(width: QuotationsSpacing.lg),
        Expanded(flex: 4, child: summaryCard),
      ],
    );
  }
}

// ============================================================================
// 4. REUSABLE WIDGETS (With Stateful Hover, Focus, Pressed & Variant Styles)
// ============================================================================

class QuotationsTopUtilityBar extends StatelessWidget {
  final QuotationsPalette palette;
  final bool isAr;
  final bool isDarkMode;
  final QuotationsScopeModel scope;
  final VoidCallback onToggleSidebar;
  final ValueChanged<QuotationsLanguage> onSelectLanguage;
  final VoidCallback onToggleTheme;

  const QuotationsTopUtilityBar({
    super.key,
    required this.palette,
    required this.isAr,
    required this.isDarkMode,
    required this.scope,
    required this.onToggleSidebar,
    required this.onSelectLanguage,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: QuotationsSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(
          bottom: BorderSide(color: palette.borderDefault, width: 1),
        ),
      ),
      child: Row(
        children: [
          _UtilityIconButton(
            palette: palette,
            icon: Icons.menu,
            tooltip: isAr ? 'طي أو توسيع القائمة الجانبية' : 'Toggle Sidebar',
            onPressed: onToggleSidebar,
          ),
          const SizedBox(width: QuotationsSpacing.md),
          Flexible(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    isAr
                        ? 'نظام المبيعات والتدفق النقدي'
                        : 'Sales & Cashflow System',
                    style: QuotationsTypography.heading(palette.onSurface),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: QuotationsSpacing.md),
                _ScopePillBadge(palette: palette, isAr: isAr, scope: scope),
              ],
            ),
          ),
          const SizedBox(width: QuotationsSpacing.md),
          _LanguageSwitcherPill(
            palette: palette,
            isAr: isAr,
            onSelectLanguage: onSelectLanguage,
          ),
          const SizedBox(width: QuotationsSpacing.md),
          _UtilityIconButton(
            palette: palette,
            icon: isDarkMode
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
            tooltip: isAr ? 'تبديل المظهر الفاتح والداكن' : 'Toggle Theme',
            onPressed: onToggleTheme,
          ),
          const SizedBox(width: QuotationsSpacing.md),
          _UserAvatarChip(palette: palette, isAr: isAr, scope: scope),
        ],
      ),
    );
  }
}

class _UtilityIconButton extends StatefulWidget {
  final QuotationsPalette palette;
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const _UtilityIconButton({
    required this.palette,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  State<_UtilityIconButton> createState() => _UtilityIconButtonState();
}

class _UtilityIconButtonState extends State<_UtilityIconButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return Tooltip(
      message: widget.tooltip,
      child: FocusableActionDetector(
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        mouseCursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _hovered ? p.subtle : p.surface,
              borderRadius: BorderRadius.circular(QuotationsRadii.control),
              border: Border.all(
                color: _focused ? p.focusRing : p.borderControl,
                width: _focused ? 2 : 1,
              ),
            ),
            child: Icon(widget.icon, size: 18, color: p.onSurface),
          ),
        ),
      ),
    );
  }
}

class _ScopePillBadge extends StatelessWidget {
  final QuotationsPalette palette;
  final bool isAr;
  final QuotationsScopeModel scope;

  const _ScopePillBadge({
    required this.palette,
    required this.isAr,
    required this.scope,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: QuotationsSpacing.md,
        vertical: QuotationsSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(QuotationsRadii.pill),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.domain_outlined,
            size: 15,
            color: palette.onSurfaceSecondary,
          ),
          const SizedBox(width: QuotationsSpacing.xs),
          Text(
            isAr ? 'المستأجر: ' : 'Tenant: ',
            style: QuotationsTypography.caption(palette.onSurfaceSecondary),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              scope.tenantId,
              style: QuotationsTypography.caption(
                palette.onSurface,
                numeric: true,
              ),
            ),
          ),
          Text(
            isAr ? ' · الشركة: ' : ' · Company: ',
            style: QuotationsTypography.caption(palette.onSurfaceSecondary),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              scope.companyId,
              style: QuotationsTypography.caption(
                palette.onSurface,
                numeric: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageSwitcherPill extends StatelessWidget {
  final QuotationsPalette palette;
  final bool isAr;
  final ValueChanged<QuotationsLanguage> onSelectLanguage;

  const _LanguageSwitcherPill({
    required this.palette,
    required this.isAr,
    required this.onSelectLanguage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(QuotationsSpacing.xs),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(QuotationsRadii.pill),
        border: Border.all(color: palette.borderControl, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LanguagePillOption(
            palette: palette,
            label: 'العربية',
            isSelected: isAr,
            onTap: () => onSelectLanguage(QuotationsLanguage.ar),
          ),
          _LanguagePillOption(
            palette: palette,
            label: 'English',
            isSelected: !isAr,
            onTap: () => onSelectLanguage(QuotationsLanguage.en),
          ),
        ],
      ),
    );
  }
}

class _LanguagePillOption extends StatefulWidget {
  final QuotationsPalette palette;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguagePillOption({
    required this.palette,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_LanguagePillOption> createState() => _LanguagePillOptionState();
}

class _LanguagePillOptionState extends State<_LanguagePillOption> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(
            horizontal: QuotationsSpacing.md,
            vertical: QuotationsSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: widget.isSelected ? p.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(QuotationsRadii.pill),
            border: widget.isSelected
                ? Border.all(color: p.borderDefault, width: 1)
                : Border.all(color: Colors.transparent, width: 1),
          ),
          child: Text(
            widget.label,
            style: QuotationsTypography.label(
              widget.isSelected || _hovered
                  ? p.onSurface
                  : p.onSurfaceSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _UserAvatarChip extends StatefulWidget {
  final QuotationsPalette palette;
  final bool isAr;
  final QuotationsScopeModel scope;

  const _UserAvatarChip({
    required this.palette,
    required this.isAr,
    required this.scope,
  });

  @override
  State<_UserAvatarChip> createState() => _UserAvatarChipState();
}

class _UserAvatarChipState extends State<_UserAvatarChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: QuotationsSpacing.sm),
        decoration: BoxDecoration(
          color: _hovered ? p.subtle : p.surface,
          borderRadius: BorderRadius.circular(QuotationsRadii.control),
          border: Border.all(color: p.borderControl, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: p.info,
                borderRadius: BorderRadius.circular(QuotationsRadii.pill),
              ),
              child: Text(
                widget.scope.userInitial,
                style: QuotationsTypography.caption(p.onInfo),
              ),
            ),
            const SizedBox(width: QuotationsSpacing.sm),
            Text(
              widget.isAr ? widget.scope.userNameAr : widget.scope.userNameEn,
              style: QuotationsTypography.label(p.onSurface),
            ),
            const SizedBox(width: QuotationsSpacing.xs),
            Icon(Icons.expand_more, size: 16, color: p.onSurfaceSecondary),
          ],
        ),
      ),
    );
  }
}

class QuotationsNavigationSidebar extends StatelessWidget {
  final QuotationsPalette palette;
  final bool isAr;
  final List<QuotationsNavItemModel> readyItems;
  final List<QuotationsNavItemModel> commercialItems;
  final String activeNavId;
  final ValueChanged<String> onSelectNav;

  const QuotationsNavigationSidebar({
    super.key,
    required this.palette,
    required this.isAr,
    required this.readyItems,
    required this.commercialItems,
    required this.activeNavId,
    required this.onSelectNav,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(QuotationsSpacing.md),
      decoration: BoxDecoration(
        color: palette.surface,
        border: BorderDirectional(
          end: BorderSide(color: palette.borderDefault, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: QuotationsSpacing.md,
              vertical: QuotationsSpacing.xs,
            ),
            child: Text(
              isAr ? 'النطاق التشغيلي الجاهز' : 'Ready Operational Scope',
              style: QuotationsTypography.caption(palette.onSurfaceSecondary),
            ),
          ),
          const SizedBox(height: QuotationsSpacing.xs),
          for (final item in readyItems) ...[
            _SidebarNavTile(
              palette: palette,
              isAr: isAr,
              item: item,
              isActive: item.id == activeNavId,
              onTap: () => onSelectNav(item.id),
            ),
            const SizedBox(height: QuotationsSpacing.xs),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(vertical: QuotationsSpacing.md),
            child: Divider(
              height: 1,
              thickness: 1,
              color: palette.borderDefault,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: QuotationsSpacing.md,
              vertical: QuotationsSpacing.xs,
            ),
            child: Text(
              isAr ? 'العمليات التجارية' : 'Commercial Operations',
              style: QuotationsTypography.caption(palette.onSurfaceSecondary),
            ),
          ),
          const SizedBox(height: QuotationsSpacing.xs),
          for (final item in commercialItems) ...[
            _SidebarNavTile(
              palette: palette,
              isAr: isAr,
              item: item,
              isActive: item.id == activeNavId,
              onTap: item.isLocked ? null : () => onSelectNav(item.id),
            ),
            const SizedBox(height: QuotationsSpacing.xs),
          ],
        ],
      ),
    );
  }
}

class _SidebarNavTile extends StatefulWidget {
  final QuotationsPalette palette;
  final bool isAr;
  final QuotationsNavItemModel item;
  final bool isActive;
  final VoidCallback? onTap;

  const _SidebarNavTile({
    required this.palette,
    required this.isAr,
    required this.item,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_SidebarNavTile> createState() => _SidebarNavTileState();
}

class _SidebarNavTileState extends State<_SidebarNavTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final locked = widget.item.isLocked;

    Color bgColor = Colors.transparent;
    Color textColor = locked ? p.onSurfaceSecondary : p.onSurface;
    Color iconColor = p.onSurfaceSecondary;
    Border? border;

    if (widget.isActive) {
      bgColor = p.info;
      textColor = p.onInfo;
      iconColor = p.onInfo;
      border = Border.all(color: p.onInfo.withValues(alpha: 0.2), width: 1);
    } else if (_hovered && !locked) {
      bgColor = p.subtle;
    }

    return MouseRegion(
      cursor: locked ? SystemMouseCursors.forbidden : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: locked ? null : widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          constraints: BoxConstraints(minHeight: locked ? 32 : 36),
          padding: EdgeInsets.symmetric(
            horizontal: QuotationsSpacing.md,
            vertical: locked ? QuotationsSpacing.xs : QuotationsSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(QuotationsRadii.control),
            border: border,
          ),
          child: Row(
            children: [
              Icon(widget.item.icon, size: locked ? 16 : 18, color: iconColor),
              const SizedBox(width: QuotationsSpacing.md),
              Expanded(
                child: Text(
                  widget.isAr ? widget.item.labelAr : widget.item.labelEn,
                  style: QuotationsTypography.label(textColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class QuotationsPageHeader extends StatelessWidget {
  final QuotationsPalette palette;
  final bool isAr;
  final VoidCallback? onNewQuotation;

  const QuotationsPageHeader({
    super.key,
    required this.palette,
    required this.isAr,
    this.onNewQuotation,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: QuotationsSpacing.md,
      runSpacing: QuotationsSpacing.md,
      children: [
        Text(
          isAr ? 'عروض الأسعار' : 'Quotations',
          style: QuotationsTypography.display(palette.onSurface),
        ),
        _PrimaryButton(
          palette: palette,
          icon: Icons.add,
          label: isAr ? 'عرض سعر جديد' : 'New Quotation',
          onPressed: onNewQuotation ?? () {},
        ),
      ],
    );
  }
}

class QuotationsFilterBar extends StatelessWidget {
  final QuotationsPalette palette;
  final bool isAr;
  final TextEditingController searchController;
  final String customerFilter;
  final QuotationStatusFilter statusFilter;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onCustomerChanged;
  final ValueChanged<QuotationStatusFilter> onStatusChanged;

  const QuotationsFilterBar({
    super.key,
    required this.palette,
    required this.isAr,
    required this.searchController,
    required this.customerFilter,
    required this.statusFilter,
    required this.onSearchChanged,
    required this.onCustomerChanged,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(QuotationsSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(QuotationsRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Wrap(
        spacing: QuotationsSpacing.lg,
        runSpacing: QuotationsSpacing.md,
        crossAxisAlignment: WrapCrossAlignment.end,
        children: [
          SizedBox(
            width: 280,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAr ? 'رقم عرض السعر' : 'Quotation Number',
                  style: QuotationsTypography.label(palette.onSurface),
                ),
                const SizedBox(height: QuotationsSpacing.xs),
                TextField(
                  controller: searchController,
                  onChanged: onSearchChanged,
                  style: QuotationsTypography.body(palette.onSurface),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: palette.surface,
                    hintText: isAr
                        ? 'ابحث برقم عرض السعر (QT-...)'
                        : 'Search quotation (QT-...)',
                    hintStyle: QuotationsTypography.body(
                      palette.onSurfaceSecondary,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      size: 18,
                      color: palette.onSurfaceSecondary,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: QuotationsSpacing.md,
                      vertical: QuotationsSpacing.sm,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        QuotationsRadii.control,
                      ),
                      borderSide: BorderSide(
                        color: palette.borderControl,
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        QuotationsRadii.control,
                      ),
                      borderSide: BorderSide(
                        color: palette.focusRing,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 220,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAr ? 'العميل' : 'Customer',
                  style: QuotationsTypography.label(palette.onSurface),
                ),
                const SizedBox(height: QuotationsSpacing.xs),
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(
                    horizontal: QuotationsSpacing.md,
                  ),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(
                      QuotationsRadii.control,
                    ),
                    border: Border.all(color: palette.borderControl, width: 1),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: customerFilter,
                      isExpanded: true,
                      dropdownColor: palette.surface,
                      style: QuotationsTypography.body(palette.onSurface),
                      items: [
                        DropdownMenuItem(
                          value: 'ALL',
                          child: Text(isAr ? 'جميع العملاء' : 'All Customers'),
                        ),
                        DropdownMenuItem(
                          value: 'CUST-1042',
                          child: Text(
                            isAr
                                ? 'شركة النخبة للتجارة والمقاولات'
                                : 'Al-Nukhba Trading',
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'CUST-1041',
                          child: Text(
                            isAr
                                ? 'مؤسسة الأفق للتوريدات الصناعية'
                                : 'Al-Ufuq Industrial',
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) onCustomerChanged(val);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 170,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAr ? 'الحالة' : 'Status',
                  style: QuotationsTypography.label(palette.onSurface),
                ),
                const SizedBox(height: QuotationsSpacing.xs),
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(
                    horizontal: QuotationsSpacing.md,
                  ),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(
                      QuotationsRadii.control,
                    ),
                    border: Border.all(color: palette.borderControl, width: 1),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<QuotationStatusFilter>(
                      value: statusFilter,
                      isExpanded: true,
                      dropdownColor: palette.surface,
                      style: QuotationsTypography.body(palette.onSurface),
                      items: [
                        DropdownMenuItem(
                          value: QuotationStatusFilter.all,
                          child: Text(isAr ? 'الكل' : 'All'),
                        ),
                        DropdownMenuItem(
                          value: QuotationStatusFilter.draft,
                          child: Text(isAr ? 'مسودة' : 'Draft'),
                        ),
                        DropdownMenuItem(
                          value: QuotationStatusFilter.confirmed,
                          child: Text(isAr ? 'مؤكد' : 'Confirmed'),
                        ),
                        DropdownMenuItem(
                          value: QuotationStatusFilter.expired,
                          child: Text(isAr ? 'منتهي الصلاحية' : 'Expired'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) onStatusChanged(val);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class QuotationsListTable extends StatelessWidget {
  final QuotationsPalette palette;
  final bool isAr;
  final List<QuotationModel> quotations;
  final String? selectedNumber;
  final ValueChanged<QuotationModel> onSelectQuotation;

  const QuotationsListTable({
    super.key,
    required this.palette,
    required this.isAr,
    required this.quotations,
    required this.selectedNumber,
    required this.onSelectQuotation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(QuotationsRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: IntrinsicWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeaderRow(),
                    for (int i = 0; i < quotations.length; i++)
                      _QuotationTableRow(
                        palette: palette,
                        isAr: isAr,
                        quotation: quotations[i],
                        isSelected: quotations[i].number == selectedNumber,
                        isStriped: i.isEven && i != 0,
                        isLast: i == quotations.length - 1,
                        onTap: () => onSelectQuotation(quotations[i]),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderRow() {
    return Container(
      decoration: BoxDecoration(
        color: palette.subtle,
        border: Border(
          bottom: BorderSide(color: palette.borderDefault, width: 1),
        ),
      ),
      child: Row(
        children: [
          _HeaderCell(
            palette: palette,
            width: 140,
            label: isAr ? 'رقم العرض' : 'Quotation #',
            alignEnd: false,
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 240,
            label: isAr ? 'العميل' : 'Customer',
            alignEnd: false,
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 120,
            label: isAr ? 'تاريخ الإصدار' : 'Issue Date',
            alignEnd: false,
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 120,
            label: isAr ? 'صالح حتى' : 'Valid Until',
            alignEnd: false,
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 150,
            label: isAr ? 'الإجمالي' : 'Total',
            alignEnd: true,
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 145,
            label: isAr ? 'الحالة' : 'Status',
            alignEnd: false,
            hasEndBorder: false,
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final QuotationsPalette palette;
  final double width;
  final String label;
  final bool alignEnd;
  final bool hasEndBorder;

  const _HeaderCell({
    required this.palette,
    required this.width,
    required this.label,
    required this.alignEnd,
    required this.hasEndBorder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(
        horizontal: QuotationsSpacing.md,
        vertical: QuotationsSpacing.sm,
      ),
      alignment: alignEnd
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      decoration: BoxDecoration(
        border: hasEndBorder
            ? BorderDirectional(
                end: BorderSide(color: palette.borderDefault, width: 1),
              )
            : null,
      ),
      child: Text(label, style: QuotationsTypography.label(palette.onSurface)),
    );
  }
}

class _QuotationTableRow extends StatefulWidget {
  final QuotationsPalette palette;
  final bool isAr;
  final QuotationModel quotation;
  final bool isSelected;
  final bool isStriped;
  final bool isLast;
  final VoidCallback onTap;

  const _QuotationTableRow({
    required this.palette,
    required this.isAr,
    required this.quotation,
    required this.isSelected,
    required this.isStriped,
    required this.isLast,
    required this.onTap,
  });

  @override
  State<_QuotationTableRow> createState() => _QuotationTableRowState();
}

class _QuotationTableRowState extends State<_QuotationTableRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    Color bgColor = p.surface;
    if (widget.isSelected) {
      bgColor = p.info.withValues(alpha: 0.6);
    } else if (_hovered) {
      bgColor = p.subtle;
    } else if (widget.isStriped) {
      bgColor = p.subtle.withValues(alpha: 0.5);
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          constraints: const BoxConstraints(minHeight: 36),
          decoration: BoxDecoration(
            color: bgColor,
            border: widget.isLast
                ? null
                : Border(bottom: BorderSide(color: p.borderDefault, width: 1)),
          ),
          child: Row(
            children: [
              _DataCell(
                palette: p,
                width: 140,
                hasEndBorder: true,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    widget.quotation.number,
                    style: QuotationsTypography.numeric(p.onSurface),
                  ),
                ),
              ),
              _DataCell(
                palette: p,
                width: 240,
                hasEndBorder: true,
                child: Text(
                  widget.isAr
                      ? widget.quotation.customerNameAr
                      : widget.quotation.customerNameEn,
                  style: QuotationsTypography.body(p.onSurface),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              _DataCell(
                palette: p,
                width: 120,
                hasEndBorder: true,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    widget.quotation.issueDate,
                    style: QuotationsTypography.numeric(p.onSurfaceSecondary),
                  ),
                ),
              ),
              _DataCell(
                palette: p,
                width: 120,
                hasEndBorder: true,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    widget.quotation.validUntil,
                    style: QuotationsTypography.numeric(p.onSurfaceSecondary),
                  ),
                ),
              ),
              _DataCell(
                palette: p,
                width: 150,
                hasEndBorder: true,
                alignment: AlignmentDirectional.centerEnd,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    widget.quotation.formattedTotal,
                    style: QuotationsTypography.numeric(p.onSurface),
                  ),
                ),
              ),
              _DataCell(
                palette: p,
                width: 145,
                hasEndBorder: false,
                child: QuotationStatusBadge(
                  palette: p,
                  isAr: widget.isAr,
                  status: widget.quotation.status,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DataCell extends StatelessWidget {
  final QuotationsPalette palette;
  final double width;
  final bool hasEndBorder;
  final AlignmentGeometry alignment;
  final Widget child;

  const _DataCell({
    required this.palette,
    required this.width,
    required this.hasEndBorder,
    this.alignment = AlignmentDirectional.centerStart,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(
        horizontal: QuotationsSpacing.md,
        vertical: QuotationsSpacing.xs,
      ),
      alignment: alignment,
      decoration: BoxDecoration(
        border: hasEndBorder
            ? BorderDirectional(
                end: BorderSide(color: palette.borderDefault, width: 1),
              )
            : null,
      ),
      child: child,
    );
  }
}

class QuotationStatusBadge extends StatelessWidget {
  final QuotationsPalette palette;
  final bool isAr;
  final QuotationStatus status;

  const QuotationStatusBadge({
    super.key,
    required this.palette,
    required this.isAr,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon, label, hasBorder) = switch (status) {
      QuotationStatus.draft => (
        palette.subtle,
        palette.onSubtle,
        Icons.edit_document,
        isAr ? 'مسودة' : 'Draft',
        true,
      ),
      QuotationStatus.confirmed => (
        palette.success,
        palette.onSuccess,
        Icons.check_circle_outline,
        isAr ? 'مؤكد' : 'Confirmed',
        false,
      ),
      QuotationStatus.expired => (
        palette.danger,
        palette.onDanger,
        Icons.event_busy_outlined,
        isAr ? 'منتهي الصلاحية' : 'Expired',
        false,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: QuotationsSpacing.md,
        vertical: QuotationsSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(QuotationsRadii.pill),
        border: hasBorder
            ? Border.all(color: palette.borderDefault, width: 1)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: QuotationsSpacing.xs),
          Text(label, style: QuotationsTypography.label(fg)),
        ],
      ),
    );
  }
}

class Gap014InfoBanner extends StatelessWidget {
  final QuotationsPalette palette;
  final String text;

  const Gap014InfoBanner({
    super.key,
    required this.palette,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(QuotationsSpacing.md),
      decoration: BoxDecoration(
        color: palette.info,
        borderRadius: BorderRadius.circular(QuotationsRadii.card),
        border: Border.all(
          color: palette.onInfo.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 20, color: palette.onInfo),
          const SizedBox(width: QuotationsSpacing.md),
          Expanded(
            child: Text(text, style: QuotationsTypography.body(palette.onInfo)),
          ),
        ],
      ),
    );
  }
}

class QuotationHeaderFieldsCard extends StatefulWidget {
  final QuotationsPalette palette;
  final bool isAr;
  final QuotationModel quotation;
  final bool datesValid;
  final ValueChanged<String> onIssueDateChanged;
  final ValueChanged<String> onValidUntilChanged;

  const QuotationHeaderFieldsCard({
    super.key,
    required this.palette,
    required this.isAr,
    required this.quotation,
    required this.datesValid,
    required this.onIssueDateChanged,
    required this.onValidUntilChanged,
  });

  @override
  State<QuotationHeaderFieldsCard> createState() =>
      _QuotationHeaderFieldsCardState();
}

class _QuotationHeaderFieldsCardState extends State<QuotationHeaderFieldsCard> {
  late TextEditingController _issueController;
  late TextEditingController _validUntilController;

  @override
  void initState() {
    super.initState();
    _issueController = TextEditingController(text: widget.quotation.issueDate);
    _validUntilController = TextEditingController(
      text: widget.quotation.validUntil,
    );
  }

  @override
  void didUpdateWidget(covariant QuotationHeaderFieldsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.quotation.number != widget.quotation.number) {
      _issueController.text = widget.quotation.issueDate;
      _validUntilController.text = widget.quotation.validUntil;
    }
  }

  @override
  void dispose() {
    _issueController.dispose();
    _validUntilController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return Container(
      padding: const EdgeInsets.all(QuotationsSpacing.lg),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(QuotationsRadii.card),
        border: Border.all(color: p.borderDefault, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 680 ? 4 : 2;
              const gap = QuotationsSpacing.md;
              final fieldWidth =
                  (constraints.maxWidth - (cols - 1) * gap) / cols;

              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  SizedBox(
                    width: fieldWidth,
                    child: _ReadonlyField(
                      palette: p,
                      label: widget.isAr ? 'رقم العرض' : 'Quotation #',
                      value: widget.quotation.number,
                      isNumericLtr: true,
                    ),
                  ),
                  SizedBox(
                    width: fieldWidth,
                    child: _ReadonlyField(
                      palette: p,
                      label: widget.isAr ? 'العميل' : 'Customer',
                      value: widget.isAr
                          ? widget.quotation.customerNameAr
                          : widget.quotation.customerNameEn,
                      isNumericLtr: false,
                    ),
                  ),
                  SizedBox(
                    width: fieldWidth,
                    child: _EditableDateField(
                      palette: p,
                      label: widget.isAr ? 'تاريخ الإصدار' : 'Issue Date',
                      controller: _issueController,
                      hasError: !widget.datesValid,
                      onChanged: widget.onIssueDateChanged,
                    ),
                  ),
                  SizedBox(
                    width: fieldWidth,
                    child: _EditableDateField(
                      palette: p,
                      label: widget.isAr ? 'تاريخ الانتهاء' : 'Valid Until',
                      controller: _validUntilController,
                      hasError: !widget.datesValid,
                      onChanged: widget.onValidUntilChanged,
                    ),
                  ),
                ],
              );
            },
          ),
          if (!widget.datesValid) ...[
            const SizedBox(height: QuotationsSpacing.sm),
            Text(
              widget.isAr
                  ? 'يجب أن يكون تاريخ الانتهاء مساويًا أو لاحقًا لتاريخ الإصدار.'
                  : 'Valid Until date must be on or after Issue Date.',
              style: QuotationsTypography.caption(p.onDanger),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReadonlyField extends StatelessWidget {
  final QuotationsPalette palette;
  final String label;
  final String value;
  final bool isNumericLtr;

  const _ReadonlyField({
    required this.palette,
    required this.label,
    required this.value,
    required this.isNumericLtr,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: QuotationsTypography.label(palette.onSurfaceSecondary),
        ),
        const SizedBox(height: QuotationsSpacing.xs),
        Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: QuotationsSpacing.md),
          alignment: AlignmentDirectional.centerStart,
          decoration: BoxDecoration(
            color: palette.subtle,
            borderRadius: BorderRadius.circular(QuotationsRadii.control),
            border: Border.all(color: palette.borderDefault, width: 1),
          ),
          child: isNumericLtr
              ? Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    value,
                    style: QuotationsTypography.numeric(palette.onSurface),
                    overflow: TextOverflow.ellipsis,
                  ),
                )
              : Text(
                  value,
                  style: QuotationsTypography.body(palette.onSurface),
                  overflow: TextOverflow.ellipsis,
                ),
        ),
      ],
    );
  }
}

class _EditableDateField extends StatelessWidget {
  final QuotationsPalette palette;
  final String label;
  final TextEditingController controller;
  final bool hasError;
  final ValueChanged<String> onChanged;

  const _EditableDateField({
    required this.palette,
    required this.label,
    required this.controller,
    required this.hasError,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: QuotationsTypography.label(palette.onSurface)),
        const SizedBox(height: QuotationsSpacing.xs),
        Directionality(
          textDirection: TextDirection.ltr,
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            style: QuotationsTypography.numeric(palette.onSurface),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: palette.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: QuotationsSpacing.md,
                vertical: QuotationsSpacing.sm,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(QuotationsRadii.control),
                borderSide: BorderSide(
                  color: hasError ? palette.onDanger : palette.borderControl,
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(QuotationsRadii.control),
                borderSide: BorderSide(
                  color: hasError ? palette.onDanger : palette.focusRing,
                  width: 2,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class QuotationLinesTable extends StatelessWidget {
  final QuotationsPalette palette;
  final bool isAr;
  final List<QuotationLineModel> lines;

  const QuotationLinesTable({
    super.key,
    required this.palette,
    required this.isAr,
    required this.lines,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(QuotationsRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: IntrinsicWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: palette.subtle,
                        border: Border(
                          bottom: BorderSide(
                            color: palette.borderDefault,
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          _HeaderCell(
                            palette: palette,
                            width: 260,
                            label: isAr ? 'الصنف' : 'Item',
                            alignEnd: false,
                            hasEndBorder: true,
                          ),
                          _HeaderCell(
                            palette: palette,
                            width: 90,
                            label: isAr ? 'الكمية' : 'Qty',
                            alignEnd: true,
                            hasEndBorder: true,
                          ),
                          _HeaderCell(
                            palette: palette,
                            width: 130,
                            label: isAr ? 'سعر الوحدة' : 'Unit Price',
                            alignEnd: true,
                            hasEndBorder: true,
                          ),
                          _HeaderCell(
                            palette: palette,
                            width: 140,
                            label: isAr ? 'إجمالي السطر' : 'Line Total',
                            alignEnd: true,
                            hasEndBorder: false,
                          ),
                        ],
                      ),
                    ),
                    for (int i = 0; i < lines.length; i++)
                      Container(
                        constraints: const BoxConstraints(minHeight: 36),
                        decoration: BoxDecoration(
                          color: i.isOdd
                              ? palette.subtle.withValues(alpha: 0.4)
                              : palette.surface,
                          border: i == lines.length - 1
                              ? null
                              : Border(
                                  bottom: BorderSide(
                                    color: palette.borderDefault,
                                    width: 1,
                                  ),
                                ),
                        ),
                        child: Row(
                          children: [
                            _DataCell(
                              palette: palette,
                              width: 260,
                              hasEndBorder: true,
                              child: Text(
                                '${isAr ? lines[i].nameAr : lines[i].nameEn} (${lines[i].sku})',
                                style: QuotationsTypography.body(
                                  palette.onSurface,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            _DataCell(
                              palette: palette,
                              width: 90,
                              hasEndBorder: true,
                              alignment: AlignmentDirectional.centerEnd,
                              child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  lines[i].quantity.toString(),
                                  style: QuotationsTypography.numeric(
                                    palette.onSurface,
                                  ),
                                ),
                              ),
                            ),
                            _DataCell(
                              palette: palette,
                              width: 130,
                              hasEndBorder: true,
                              alignment: AlignmentDirectional.centerEnd,
                              child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  lines[i].unitPriceFormatted,
                                  style: QuotationsTypography.numeric(
                                    palette.onSurface,
                                  ),
                                ),
                              ),
                            ),
                            _DataCell(
                              palette: palette,
                              width: 140,
                              hasEndBorder: false,
                              alignment: AlignmentDirectional.centerEnd,
                              child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  lines[i].lineTotalFormatted,
                                  style: QuotationsTypography.numeric(
                                    palette.onSurface,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class QuotationStickySummaryCard extends StatelessWidget {
  final QuotationsPalette palette;
  final bool isAr;
  final QuotationModel quotation;
  final bool canConfirm;
  final bool isConfirming;
  final String expiredRuleNote;
  final VoidCallback onConfirm;

  const QuotationStickySummaryCard({
    super.key,
    required this.palette,
    required this.isAr,
    required this.quotation,
    required this.canConfirm,
    required this.isConfirming,
    required this.expiredRuleNote,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(QuotationsSpacing.xl),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(QuotationsRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isAr ? 'ملخص عرض السعر' : 'Quotation Summary',
            style: QuotationsTypography.heading(palette.onSurface),
          ),
          const SizedBox(height: QuotationsSpacing.lg),
          _SummaryRow(
            palette: palette,
            label: isAr ? 'المجموع الفرعي' : 'Subtotal',
            value: quotation.subtotalFormatted,
          ),
          const SizedBox(height: QuotationsSpacing.md),
          _SummaryRow(
            palette: palette,
            label: isAr ? 'إجمالي الضريبة' : 'Total Tax',
            value: quotation.taxFormatted,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: QuotationsSpacing.md),
            child: Divider(
              height: 1,
              thickness: 1,
              color: palette.borderDefault,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                isAr ? 'الإجمالي النهائي' : 'Grand Total',
                style: QuotationsTypography.heading(palette.onSurface),
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '${quotation.grandTotalFormatted} ',
                        style: QuotationsTypography.heading(
                          palette.onSurface,
                          numeric: true,
                        ),
                      ),
                      TextSpan(
                        text: quotation.currencyCode,
                        style: QuotationsTypography.caption(
                          palette.onSurfaceSecondary,
                          numeric: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: QuotationsSpacing.lg),
          _PrimaryButton(
            palette: palette,
            icon: Icons.check_circle_outline,
            label: isAr ? 'تأكيد عرض السعر' : 'Confirm Quotation',
            enabled: canConfirm,
            isLoading: isConfirming,
            fullWidth: true,
            onPressed: onConfirm,
          ),
          const SizedBox(height: QuotationsSpacing.md),
          Container(
            padding: const EdgeInsets.all(QuotationsSpacing.sm),
            decoration: BoxDecoration(
              color: palette.warning,
              borderRadius: BorderRadius.circular(QuotationsRadii.control),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 16,
                  color: palette.onWarning,
                ),
                const SizedBox(width: QuotationsSpacing.sm),
                Expanded(
                  child: Text(
                    expiredRuleNote,
                    style: QuotationsTypography.caption(palette.onWarning),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final QuotationsPalette palette;
  final String label;
  final String value;

  const _SummaryRow({
    required this.palette,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: QuotationsTypography.body(palette.onSurfaceSecondary),
        ),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            value,
            style: QuotationsTypography.numeric(palette.onSurface),
          ),
        ),
      ],
    );
  }
}

class _PrimaryButton extends StatefulWidget {
  final QuotationsPalette palette;
  final IconData icon;
  final String label;
  final bool enabled;
  final bool isLoading;
  final bool fullWidth;
  final VoidCallback onPressed;

  const _PrimaryButton({
    required this.palette,
    required this.icon,
    required this.label,
    this.enabled = true,
    this.isLoading = false,
    this.fullWidth = false,
    required this.onPressed,
  });

  @override
  State<_PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<_PrimaryButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final active = widget.enabled && !widget.isLoading;

    return FocusableActionDetector(
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      mouseCursor: active
          ? SystemMouseCursors.click
          : SystemMouseCursors.forbidden,
      child: GestureDetector(
        onTap: active ? widget.onPressed : null,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 120),
          opacity: !widget.enabled ? 0.5 : (_hovered ? 0.9 : 1.0),
          child: Container(
            width: widget.fullWidth ? double.infinity : null,
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(
              horizontal: QuotationsSpacing.lg,
              vertical: QuotationsSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: widget.enabled ? p.primary : p.subtle,
              borderRadius: BorderRadius.circular(QuotationsRadii.control),
              border: Border.all(
                color: _focused
                    ? p.focusRing
                    : (widget.enabled ? p.primary : p.borderDefault),
                width: _focused ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: widget.fullWidth
                  ? MainAxisSize.max
                  : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.isLoading)
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(p.onPrimary),
                    ),
                  )
                else
                  Icon(
                    widget.icon,
                    size: 18,
                    color: widget.enabled ? p.onPrimary : p.onSurfaceSecondary,
                  ),
                const SizedBox(width: QuotationsSpacing.sm),
                Text(
                  widget.label,
                  style: QuotationsTypography.label(
                    widget.enabled ? p.onPrimary : p.onSurfaceSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
