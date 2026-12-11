import 'dart:async';
import 'package:flutter/material.dart';

// ============================================================================
// 1. DESIGN SYSTEM TOKENS (WCAG 2.2 AA — Light & Dark Modes)
//    Note: Per DESIGN.md, this system uses flat neutral surfaces and 1px
//    borders with zero decorative gradients.
// ============================================================================

class AgingPalette {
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

  const AgingPalette({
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

  static const AgingPalette light = AgingPalette(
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

  static const AgingPalette dark = AgingPalette(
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
    success: Color(0xFF122B1A),
    onSuccess: Color(0xFF56D364),
    warning: Color(0xFF2B210B),
    onWarning: Color(0xFFE3B341),
    danger: Color(0xFF331418),
    onDanger: Color(0xFFFF7B72),
  );
}

class AgingSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class AgingRadii {
  static const double control = 6;
  static const double card = 6;
  static const double pill = 9999;
}

class AgingMotion {
  static const Duration stateChange = Duration(milliseconds: 100);
  static const Duration surfaceEnter = Duration(milliseconds: 180);
  static const Duration surfaceExit = Duration(milliseconds: 150);
  static const Curve stateCurve = Curves.easeOut;
}

class AgingTypography {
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

  static TextStyle body(Color color, {FontWeight weight = FontWeight.w400}) =>
      TextStyle(
        fontFamily: sansFont,
        fontSize: 14,
        fontWeight: weight,
        height: 1.5,
        color: color,
      );

  static TextStyle label(Color color, {FontWeight weight = FontWeight.w500}) =>
      TextStyle(
        fontFamily: sansFont,
        fontSize: 13,
        fontWeight: weight,
        height: 1.4,
        color: color,
      );

  static TextStyle caption(
    Color color, {
    FontWeight weight = FontWeight.w400,
  }) => TextStyle(
    fontFamily: sansFont,
    fontSize: 12,
    fontWeight: weight,
    height: 1.4,
    color: color,
  );

  static TextStyle numeric(
    Color color, {
    double fontSize = 14,
    FontWeight weight = FontWeight.w500,
  }) => TextStyle(
    fontFamily: monoFont,
    fontSize: fontSize,
    fontWeight: weight,
    height: 1.4,
    color: color,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

// ============================================================================
// 2. DOMAIN MODELS (Separated from UI & Injected into Widgets)
// ============================================================================

enum AgingLanguage { ar, en }

enum AgingReportTab { salesSummary, fulfillmentBacklog, commercialAging }

enum AgingKpiTone { normal, warning, danger }

class AgingScopeModel {
  final String tenantId;
  final String companyId;
  final String userNameAr;
  final String userNameEn;
  final String userInitial;

  const AgingScopeModel({
    required this.tenantId,
    required this.companyId,
    required this.userNameAr,
    required this.userNameEn,
    required this.userInitial,
  });

  String userName(AgingLanguage lang) =>
      lang == AgingLanguage.ar ? userNameAr : userNameEn;
}

class AgingNavItemModel {
  final String id;
  final String section;
  final String titleAr;
  final String titleEn;
  final IconData icon;
  final bool isActive;
  final bool isDisabled;

  const AgingNavItemModel({
    required this.id,
    required this.section,
    required this.titleAr,
    required this.titleEn,
    required this.icon,
    this.isActive = false,
    this.isDisabled = false,
  });

  String title(AgingLanguage lang) =>
      lang == AgingLanguage.ar ? titleAr : titleEn;
}

class AgingBucketKpiModel {
  final String labelAr;
  final String labelEn;
  final double amount;
  final String currency;
  final AgingKpiTone tone;

  const AgingBucketKpiModel({
    required this.labelAr,
    required this.labelEn,
    required this.amount,
    required this.currency,
    required this.tone,
  });

  String label(AgingLanguage lang) =>
      lang == AgingLanguage.ar ? labelAr : labelEn;
}

class CustomerAgingRowModel {
  final String customerCode;
  final String customerNameAr;
  final String customerNameEn;
  final String currency;
  final double current0To30;
  final double days31To60;
  final double days61To90;
  final double daysOver90;
  final double totalOpenBalance;

  const CustomerAgingRowModel({
    required this.customerCode,
    required this.customerNameAr,
    required this.customerNameEn,
    required this.currency,
    required this.current0To30,
    required this.days31To60,
    required this.days61To90,
    required this.daysOver90,
    required this.totalOpenBalance,
  });

  String customerName(AgingLanguage lang) =>
      lang == AgingLanguage.ar ? customerNameAr : customerNameEn;
}

class ReportsCommercialAgingData {
  final AgingScopeModel scope;
  final List<AgingNavItemModel> navItems;
  final List<AgingBucketKpiModel> kpis;
  final List<CustomerAgingRowModel> rows;
  final int totalCount;
  final int currentPage;
  final int totalPages;

  const ReportsCommercialAgingData({
    required this.scope,
    required this.navItems,
    required this.kpis,
    required this.rows,
    required this.totalCount,
    required this.currentPage,
    required this.totalPages,
  });

  factory ReportsCommercialAgingData.sample() {
    return const ReportsCommercialAgingData(
      scope: AgingScopeModel(
        tenantId: 'tenant-01',
        companyId: 'comp-ye-01',
        userNameAr: 'مدير المبيعات',
        userNameEn: 'Sales Manager',
        userInitial: 'م',
      ),
      navItems: [
        AgingNavItemModel(
          id: 'reports',
          section: 'ready',
          titleAr: 'التقارير والعمليات',
          titleEn: 'Reports & Ops',
          icon: Icons.bar_chart_outlined,
          isActive: true,
        ),
        AgingNavItemModel(
          id: 'catalog',
          section: 'ready',
          titleAr: 'كتالوج المنتجات',
          titleEn: 'Product Catalog',
          icon: Icons.inventory_2_outlined,
        ),
        AgingNavItemModel(
          id: 'pricing',
          section: 'ready',
          titleAr: 'محاكي التسعير',
          titleEn: 'Pricing Simulator',
          icon: Icons.calculate_outlined,
        ),
        AgingNavItemModel(
          id: 'customers',
          section: 'commerce',
          titleAr: 'العملاء',
          titleEn: 'Customers',
          icon: Icons.group_outlined,
          isDisabled: true,
        ),
        AgingNavItemModel(
          id: 'quotations',
          section: 'commerce',
          titleAr: 'عروض الأسعار',
          titleEn: 'Quotations',
          icon: Icons.request_quote_outlined,
          isDisabled: true,
        ),
        AgingNavItemModel(
          id: 'orders',
          section: 'commerce',
          titleAr: 'أوامر البيع',
          titleEn: 'Sales Orders',
          icon: Icons.shopping_cart_outlined,
          isDisabled: true,
        ),
        AgingNavItemModel(
          id: 'deliveries',
          section: 'commerce',
          titleAr: 'التسليمات',
          titleEn: 'Deliveries',
          icon: Icons.local_shipping_outlined,
          isDisabled: true,
        ),
        AgingNavItemModel(
          id: 'invoices',
          section: 'commerce',
          titleAr: 'الفواتير',
          titleEn: 'Invoices',
          icon: Icons.receipt_long_outlined,
          isDisabled: true,
        ),
        AgingNavItemModel(
          id: 'payments',
          section: 'commerce',
          titleAr: 'المدفوعات',
          titleEn: 'Payments',
          icon: Icons.payments_outlined,
          isDisabled: true,
        ),
        AgingNavItemModel(
          id: 'returns',
          section: 'commerce',
          titleAr: 'المرتجعات',
          titleEn: 'Returns',
          icon: Icons.assignment_return_outlined,
          isDisabled: true,
        ),
      ],
      kpis: [
        AgingBucketKpiModel(
          labelAr: 'جاري (0–30 يوم)',
          labelEn: 'Current (0–30 Days)',
          amount: 1480000.000,
          currency: 'YER',
          tone: AgingKpiTone.normal,
        ),
        AgingBucketKpiModel(
          labelAr: 'متأخر (31–60 يوم)',
          labelEn: 'Overdue (31–60 Days)',
          amount: 420500.000,
          currency: 'YER',
          tone: AgingKpiTone.warning,
        ),
        AgingBucketKpiModel(
          labelAr: 'متأخر (61–90 يوم)',
          labelEn: 'Overdue (61–90 Days)',
          amount: 185000.000,
          currency: 'YER',
          tone: AgingKpiTone.warning,
        ),
        AgingBucketKpiModel(
          labelAr: 'متأخر (+90 يوم)',
          labelEn: 'Overdue (+90 Days)',
          amount: 94250.000,
          currency: 'YER',
          tone: AgingKpiTone.danger,
        ),
      ],
      totalCount: 24,
      currentPage: 1,
      totalPages: 2,
      rows: [
        CustomerAgingRowModel(
          customerCode: 'CUST-1042',
          customerNameAr: 'شركة النخبة للتجارة والمقاولات',
          customerNameEn: 'Al-Nukhba Trading & Contracting Co.',
          currency: 'YER',
          current0To30: 520000.000,
          days31To60: 120000.000,
          days61To90: 0.000,
          daysOver90: 0.000,
          totalOpenBalance: 640000.000,
        ),
        CustomerAgingRowModel(
          customerCode: 'CUST-1041',
          customerNameAr: 'مؤسسة الأفق للتوريدات الصناعية',
          customerNameEn: 'Al-Ufuq Industrial Supplies Est.',
          currency: 'SAR',
          current0To30: 48200.00,
          days31To60: 18500.00,
          days61To90: 0.00,
          daysOver90: 0.00,
          totalOpenBalance: 66700.00,
        ),
        CustomerAgingRowModel(
          customerCode: 'CUST-1038',
          customerNameAr: 'شركة الساحل للمقاولات العامة',
          customerNameEn: 'Al-Sahel General Contracting Co.',
          currency: 'YER',
          current0To30: 0.000,
          days31To60: 45000.000,
          days61To90: 85000.000,
          daysOver90: 94250.000,
          totalOpenBalance: 224250.000,
        ),
      ],
    );
  }
}

// ============================================================================
// 3. FORMATTING HELPERS
// ============================================================================

String formatAgingAmount(double value, String currency) {
  final int decimals = currency == 'YER' ? 3 : 2;
  final String fixed = value.toStringAsFixed(decimals);
  final List<String> parts = fixed.split('.');
  final String intPart = parts[0];
  final String decPart = parts[1];
  final StringBuffer formattedInt = StringBuffer();
  int count = 0;
  for (int i = intPart.length - 1; i >= 0; i--) {
    formattedInt.write(intPart[i]);
    count++;
    if (count % 3 == 0 && i != 0) {
      formattedInt.write(',');
    }
  }
  final String reversedInt = formattedInt.toString().split('').reversed.join();
  return '$reversedInt.$decPart';
}

// ============================================================================
// 4. MAIN SCREEN (Stateful Container)
// ============================================================================

class ReportsCommercialAgingScreen extends StatefulWidget {
  final ReportsCommercialAgingData data;
  final bool initialDarkMode;
  final AgingLanguage initialLanguage;
  final ValueChanged<AgingReportTab>? onTabSelected;
  final ValueChanged<String>? onNavigate;

  const ReportsCommercialAgingScreen({
    super.key,
    required this.data,
    this.initialDarkMode = false,
    this.initialLanguage = AgingLanguage.ar,
    this.onTabSelected,
    this.onNavigate,
  });

  @override
  State<ReportsCommercialAgingScreen> createState() =>
      _ReportsCommercialAgingScreenState();
}

class _ReportsCommercialAgingScreenState
    extends State<ReportsCommercialAgingScreen> {
  late bool _isDarkMode;
  late AgingLanguage _language;
  late bool _isSidebarOpen;
  late int _currentPage;
  int _pageSize = 20;
  String _searchQuery = '';
  bool _isRefreshing = false;
  AgingReportTab _activeTab = AgingReportTab.commercialAging;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.initialDarkMode;
    _language = widget.initialLanguage;
    _isSidebarOpen = true;
    _currentPage = widget.data.currentPage;
  }

  AgingPalette get _palette =>
      _isDarkMode ? AgingPalette.dark : AgingPalette.light;

  bool get _isAr => _language == AgingLanguage.ar;

  List<CustomerAgingRowModel> get _filteredRows {
    final String q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return widget.data.rows;
    return widget.data.rows.where((CustomerAgingRowModel row) {
      return row.customerCode.toLowerCase().contains(q) ||
          row.customerNameAr.toLowerCase().contains(q) ||
          row.customerNameEn.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _handleManualRefresh() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);
    await Future<void>.delayed(const Duration(milliseconds: 550));
    if (!mounted) return;
    setState(() => _isRefreshing = false);

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: _palette.onSurface,
        behavior: SnackBarBehavior.floating,
        content: Text(
          _isAr
              ? 'تم تحديث بيانات أعمار الديون التجارية.'
              : 'Commercial aging data refreshed.',
          style: AgingTypography.body(_palette.surface),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AgingPalette p = _palette;
    final bool isWide = MediaQuery.of(context).size.width >= 1024;
    final List<CustomerAgingRowModel> visibleRows = _filteredRows;

    return Directionality(
      textDirection: _isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: p.canvas,
        body: Column(
          children: [
            AgingTopUtilityBar(
              palette: p,
              language: _language,
              isDarkMode: _isDarkMode,
              isSidebarOpen: _isSidebarOpen,
              scope: widget.data.scope,
              onToggleSidebar: () {
                setState(() => _isSidebarOpen = !_isSidebarOpen);
              },
              onLanguageChanged: (AgingLanguage lang) {
                setState(() => _language = lang);
              },
              onToggleTheme: () {
                setState(() => _isDarkMode = !_isDarkMode);
              },
            ),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_isSidebarOpen && isWide)
                    AgingNavigationSidebar(
                      palette: p,
                      language: _language,
                      items: widget.data.navItems,
                      onItemTap: (AgingNavItemModel item) {
                        if (item.isDisabled) return;
                        widget.onNavigate?.call(item.id);
                      },
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AgingSpacing.xl),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1440),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AgingPageHeader(
                                palette: p,
                                language: _language,
                                isRefreshing: _isRefreshing,
                                onRefreshTap: _handleManualRefresh,
                              ),
                              const SizedBox(height: AgingSpacing.lg),
                              Nfr005FreshnessBanner(
                                palette: p,
                                language: _language,
                              ),
                              const SizedBox(height: AgingSpacing.lg),
                              AgingReportsTabBar(
                                palette: p,
                                language: _language,
                                activeTab: _activeTab,
                                onTabChanged: (AgingReportTab tab) {
                                  setState(() => _activeTab = tab);
                                  widget.onTabSelected?.call(tab);
                                },
                              ),
                              const SizedBox(height: AgingSpacing.lg),
                              AgingBucketKpiRow(
                                palette: p,
                                language: _language,
                                kpis: widget.data.kpis,
                              ),
                              const SizedBox(height: AgingSpacing.lg),
                              AgingFilterBar(
                                palette: p,
                                language: _language,
                                pageSize: _pageSize,
                                onSearchChanged: (String query) {
                                  setState(() => _searchQuery = query);
                                },
                                onPageSizeChanged: (int size) {
                                  setState(() => _pageSize = size);
                                },
                              ),
                              const SizedBox(height: AgingSpacing.lg),
                              CommercialAgingTable(
                                palette: p,
                                language: _language,
                                rows: visibleRows,
                                totalCount: widget.data.totalCount,
                                pageSize: _pageSize,
                                currentPage: _currentPage,
                                totalPages: widget.data.totalPages,
                                onPageChanged: (int page) {
                                  setState(() => _currentPage = page);
                                },
                              ),
                            ],
                          ),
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
    );
  }
}

// ============================================================================
// 5. REUSABLE SHELL WIDGETS
// ============================================================================

class AgingTopUtilityBar extends StatelessWidget {
  final AgingPalette palette;
  final AgingLanguage language;
  final bool isDarkMode;
  final bool isSidebarOpen;
  final AgingScopeModel scope;
  final VoidCallback onToggleSidebar;
  final ValueChanged<AgingLanguage> onLanguageChanged;
  final VoidCallback onToggleTheme;

  const AgingTopUtilityBar({
    super.key,
    required this.palette,
    required this.language,
    required this.isDarkMode,
    required this.isSidebarOpen,
    required this.scope,
    required this.onToggleSidebar,
    required this.onLanguageChanged,
    required this.onToggleTheme,
  });

  bool get _isAr => language == AgingLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final bool showUserName = MediaQuery.of(context).size.width >= 640;

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: AgingSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(
          bottom: BorderSide(color: palette.borderDefault, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AgingIconButton(
                  palette: palette,
                  icon: Icons.menu,
                  tooltip: _isAr
                      ? 'طي أو توسيع القائمة الجانبية'
                      : 'Toggle navigation sidebar',
                  onTap: onToggleSidebar,
                ),
                const SizedBox(width: AgingSpacing.md),
                Flexible(
                  child: Text(
                    _isAr
                        ? 'نظام المبيعات والتدفق النقدي'
                        : 'Sales & Cashflow System',
                    style: AgingTypography.heading(palette.onSurface),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AgingSpacing.md),
                if (MediaQuery.of(context).size.width >= 900)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AgingSpacing.md,
                      vertical: AgingSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: palette.subtle,
                      borderRadius: BorderRadius.circular(AgingRadii.pill),
                      border: Border.all(
                        color: palette.borderDefault,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.domain_outlined,
                          size: 15,
                          color: palette.onSurfaceSecondary,
                        ),
                        const SizedBox(width: AgingSpacing.xs),
                        Text(
                          _isAr ? 'المستأجر: ' : 'Tenant: ',
                          style: AgingTypography.caption(
                            palette.onSurfaceSecondary,
                          ),
                        ),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            scope.tenantId,
                            style: AgingTypography.numeric(
                              palette.onSurface,
                              fontSize: 12,
                              weight: FontWeight.w400,
                            ),
                          ),
                        ),
                        Text(
                          _isAr ? ' · الشركة: ' : ' · Company: ',
                          style: AgingTypography.caption(
                            palette.onSurfaceSecondary,
                          ),
                        ),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            scope.companyId,
                            style: AgingTypography.numeric(
                              palette.onSurface,
                              fontSize: 12,
                              weight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _LanguageTogglePill(
                palette: palette,
                language: language,
                onChanged: onLanguageChanged,
              ),
              const SizedBox(width: AgingSpacing.md),
              AgingIconButton(
                palette: palette,
                icon: isDarkMode
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                tooltip: _isAr
                    ? 'تبديل المظهر الفاتح والداكن'
                    : 'Toggle Light/Dark theme',
                onTap: onToggleTheme,
              ),
              const SizedBox(width: AgingSpacing.md),
              _UserProfileButton(
                palette: palette,
                initial: scope.userInitial,
                name: scope.userName(language),
                showName: showUserName,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LanguageTogglePill extends StatelessWidget {
  final AgingPalette palette;
  final AgingLanguage language;
  final ValueChanged<AgingLanguage> onChanged;

  const _LanguageTogglePill({
    required this.palette,
    required this.language,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AgingSpacing.xs),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(AgingRadii.pill),
        border: Border.all(color: palette.borderControl, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LanguageOption(
            palette: palette,
            label: 'العربية',
            isSelected: language == AgingLanguage.ar,
            onTap: () => onChanged(AgingLanguage.ar),
          ),
          _LanguageOption(
            palette: palette,
            label: 'English',
            isSelected: language == AgingLanguage.en,
            onTap: () => onChanged(AgingLanguage.en),
          ),
        ],
      ),
    );
  }
}

class _LanguageOption extends StatefulWidget {
  final AgingPalette palette;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.palette,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_LanguageOption> createState() => _LanguageOptionState();
}

class _LanguageOptionState extends State<_LanguageOption> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: AgingMotion.stateChange,
          curve: AgingMotion.stateCurve,
          padding: const EdgeInsets.symmetric(
            horizontal: AgingSpacing.md,
            vertical: AgingSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? widget.palette.surface
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AgingRadii.pill),
            border: widget.isSelected
                ? Border.all(color: widget.palette.borderDefault, width: 1)
                : null,
          ),
          child: Text(
            widget.label,
            style: AgingTypography.label(
              widget.isSelected || _hovered
                  ? widget.palette.onSurface
                  : widget.palette.onSurfaceSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _UserProfileButton extends StatefulWidget {
  final AgingPalette palette;
  final String initial;
  final String name;
  final bool showName;

  const _UserProfileButton({
    required this.palette,
    required this.initial,
    required this.name,
    required this.showName,
  });

  @override
  State<_UserProfileButton> createState() => _UserProfileButtonState();
}

class _UserProfileButtonState extends State<_UserProfileButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: AgingMotion.stateChange,
        curve: AgingMotion.stateCurve,
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsets.symmetric(
          horizontal: AgingSpacing.sm,
          vertical: AgingSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: _hovered ? widget.palette.subtle : widget.palette.surface,
          borderRadius: BorderRadius.circular(AgingRadii.control),
          border: Border.all(color: widget.palette.borderControl, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: widget.palette.info,
                borderRadius: BorderRadius.circular(AgingRadii.pill),
              ),
              child: Text(
                widget.initial,
                style: AgingTypography.caption(
                  widget.palette.onInfo,
                  weight: FontWeight.w500,
                ),
              ),
            ),
            if (widget.showName) ...[
              const SizedBox(width: AgingSpacing.sm),
              Text(
                widget.name,
                style: AgingTypography.label(widget.palette.onSurface),
              ),
            ],
            const SizedBox(width: AgingSpacing.sm),
            Icon(
              Icons.expand_more,
              size: 16,
              color: widget.palette.onSurfaceSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class AgingNavigationSidebar extends StatelessWidget {
  final AgingPalette palette;
  final AgingLanguage language;
  final List<AgingNavItemModel> items;
  final ValueChanged<AgingNavItemModel> onItemTap;

  const AgingNavigationSidebar({
    super.key,
    required this.palette,
    required this.language,
    required this.items,
    required this.onItemTap,
  });

  bool get _isAr => language == AgingLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final List<AgingNavItemModel> readyItems = items
        .where((i) => i.section == 'ready')
        .toList();
    final List<AgingNavItemModel> commerceItems = items
        .where((i) => i.section == 'commerce')
        .toList();

    return Container(
      width: 250,
      padding: const EdgeInsets.all(AgingSpacing.md),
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
              horizontal: AgingSpacing.md,
              vertical: AgingSpacing.xs,
            ),
            child: Text(
              _isAr ? 'النطاق التشغيلي الجاهز' : 'Operational Scope',
              style: AgingTypography.caption(palette.onSurfaceSecondary),
            ),
          ),
          const SizedBox(height: AgingSpacing.xs),
          ...readyItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: AgingSpacing.xs),
              child: _SidebarNavTile(
                palette: palette,
                language: language,
                item: item,
                onTap: () => onItemTap(item),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AgingSpacing.md),
            child: Divider(
              height: 1,
              thickness: 1,
              color: palette.borderDefault,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AgingSpacing.md,
              vertical: AgingSpacing.xs,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    _isAr
                        ? 'العمليات التجارية (قيد التجهيز)'
                        : 'Commercial Ops (Locked)',
                    style: AgingTypography.caption(palette.onSurfaceSecondary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  Icons.lock_outline,
                  size: 14,
                  color: palette.onSurfaceSecondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: AgingSpacing.xs),
          ...commerceItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: AgingSpacing.xs),
              child: _SidebarNavTile(
                palette: palette,
                language: language,
                item: item,
                onTap: () => onItemTap(item),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarNavTile extends StatefulWidget {
  final AgingPalette palette;
  final AgingLanguage language;
  final AgingNavItemModel item;
  final VoidCallback onTap;

  const _SidebarNavTile({
    required this.palette,
    required this.language,
    required this.item,
    required this.onTap,
  });

  @override
  State<_SidebarNavTile> createState() => _SidebarNavTileState();
}

class _SidebarNavTileState extends State<_SidebarNavTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final bool isActive = widget.item.isActive;
    final bool isDisabled = widget.item.isDisabled;

    final Color bgColor = isActive
        ? widget.palette.info
        : (_hovered && !isDisabled
              ? widget.palette.subtle
              : Colors.transparent);

    final Color textColor = isActive
        ? widget.palette.onInfo
        : (isDisabled
              ? widget.palette.onSurfaceSecondary
              : widget.palette.onSurface);

    final Color iconColor = isActive
        ? widget.palette.onInfo
        : widget.palette.onSurfaceSecondary;

    return MouseRegion(
      cursor: isDisabled
          ? SystemMouseCursors.forbidden
          : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: isDisabled ? null : widget.onTap,
        child: AnimatedContainer(
          duration: AgingMotion.stateChange,
          curve: AgingMotion.stateCurve,
          constraints: BoxConstraints(minHeight: isDisabled ? 32 : 36),
          padding: EdgeInsets.symmetric(
            horizontal: AgingSpacing.md,
            vertical: isDisabled ? AgingSpacing.xs : AgingSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(AgingRadii.control),
            border: isActive
                ? Border.all(
                    color: widget.palette.onInfo.withValues(alpha: 0.2),
                    width: 1,
                  )
                : null,
          ),
          child: Row(
            children: [
              Icon(
                widget.item.icon,
                size: isDisabled ? 16 : 18,
                color: iconColor,
              ),
              const SizedBox(width: AgingSpacing.md),
              Expanded(
                child: Text(
                  widget.item.title(widget.language),
                  style: AgingTypography.label(textColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 6. PAGE HEADER, NFR-005 BANNER, TAB BAR & KPI CARDS
// ============================================================================

class AgingPageHeader extends StatelessWidget {
  final AgingPalette palette;
  final AgingLanguage language;
  final bool isRefreshing;
  final VoidCallback onRefreshTap;

  const AgingPageHeader({
    super.key,
    required this.palette,
    required this.language,
    required this.isRefreshing,
    required this.onRefreshTap,
  });

  bool get _isAr => language == AgingLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AgingSpacing.md,
      runSpacing: AgingSpacing.md,
      children: [
        Text(
          _isAr
              ? 'تقارير العمليات وأعمار الديون'
              : 'Operations & Debt Aging Reports',
          style: AgingTypography.display(palette.onSurface),
        ),
        AgingActionButton(
          palette: palette,
          variant: AgingButtonVariant.secondary,
          icon: Icons.refresh,
          label: _isAr ? 'تحديث يدوي' : 'Manual Refresh',
          isLoading: isRefreshing,
          onTap: onRefreshTap,
        ),
      ],
    );
  }
}

class Nfr005FreshnessBanner extends StatelessWidget {
  final AgingPalette palette;
  final AgingLanguage language;

  const Nfr005FreshnessBanner({
    super.key,
    required this.palette,
    required this.language,
  });

  bool get _isAr => language == AgingLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AgingSpacing.md),
      decoration: BoxDecoration(
        color: palette.info,
        borderRadius: BorderRadius.circular(AgingRadii.card),
        border: Border.all(
          color: palette.onInfo.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 20, color: palette.onInfo),
          const SizedBox(width: AgingSpacing.md),
          Expanded(
            child: Text(
              _isAr
                  ? 'تعتمد أرقام التقارير على إسقاطات شبه آنية وقد تتأخر لحظيًا عن آخر عملية.'
                  : 'Report figures rely on near-real-time projections and may lag briefly behind the latest transaction.',
              style: AgingTypography.body(palette.onInfo),
            ),
          ),
        ],
      ),
    );
  }
}

class AgingReportsTabBar extends StatelessWidget {
  final AgingPalette palette;
  final AgingLanguage language;
  final AgingReportTab activeTab;
  final ValueChanged<AgingReportTab> onTabChanged;

  const AgingReportsTabBar({
    super.key,
    required this.palette,
    required this.language,
    required this.activeTab,
    required this.onTabChanged,
  });

  bool get _isAr => language == AgingLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: palette.borderDefault, width: 1),
        ),
      ),
      child: Wrap(
        spacing: AgingSpacing.lg,
        children: [
          _ReportTabItem(
            palette: palette,
            label: _isAr ? 'ملخص المبيعات' : 'Sales Summary',
            isSelected: activeTab == AgingReportTab.salesSummary,
            onTap: () => onTabChanged(AgingReportTab.salesSummary),
          ),
          _ReportTabItem(
            palette: palette,
            label: _isAr ? 'متأخرات التسليم' : 'Fulfillment Backlog',
            isSelected: activeTab == AgingReportTab.fulfillmentBacklog,
            onTap: () => onTabChanged(AgingReportTab.fulfillmentBacklog),
          ),
          _ReportTabItem(
            palette: palette,
            label: _isAr ? 'أعمار الديون التجارية' : 'Commercial Aging',
            isSelected: activeTab == AgingReportTab.commercialAging,
            onTap: () => onTabChanged(AgingReportTab.commercialAging),
          ),
        ],
      ),
    );
  }
}

class _ReportTabItem extends StatefulWidget {
  final AgingPalette palette;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ReportTabItem({
    required this.palette,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_ReportTabItem> createState() => _ReportTabItemState();
}

class _ReportTabItemState extends State<_ReportTabItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final Color fg = widget.isSelected
        ? widget.palette.primary
        : (_hovered
              ? widget.palette.onSurface
              : widget.palette.onSurfaceSecondary);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: AgingMotion.stateChange,
          curve: AgingMotion.stateCurve,
          padding: const EdgeInsets.symmetric(
            horizontal: AgingSpacing.sm,
            vertical: AgingSpacing.md,
          ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: widget.isSelected
                    ? widget.palette.primary
                    : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(widget.label, style: AgingTypography.label(fg)),
        ),
      ),
    );
  }
}

class AgingBucketKpiRow extends StatelessWidget {
  final AgingPalette palette;
  final AgingLanguage language;
  final List<AgingBucketKpiModel> kpis;

  const AgingBucketKpiRow({
    super.key,
    required this.palette,
    required this.language,
    required this.kpis,
  });

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final int cols = width >= 1024 ? 4 : (width >= 640 ? 2 : 1);

    final List<Widget> cards = kpis
        .map(
          (AgingBucketKpiModel kpi) => AgingBucketKpiCard(
            palette: palette,
            language: language,
            kpi: kpi,
          ),
        )
        .toList();

    if (cols == 4) {
      return Row(
        children: [
          Expanded(child: cards[0]),
          const SizedBox(width: AgingSpacing.lg),
          Expanded(child: cards[1]),
          const SizedBox(width: AgingSpacing.lg),
          Expanded(child: cards[2]),
          const SizedBox(width: AgingSpacing.lg),
          Expanded(child: cards[3]),
        ],
      );
    }

    if (cols == 2) {
      return Column(
        children: [
          Row(
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: AgingSpacing.lg),
              Expanded(child: cards[1]),
            ],
          ),
          const SizedBox(height: AgingSpacing.lg),
          Row(
            children: [
              Expanded(child: cards[2]),
              const SizedBox(width: AgingSpacing.lg),
              Expanded(child: cards[3]),
            ],
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        cards[0],
        const SizedBox(height: AgingSpacing.lg),
        cards[1],
        const SizedBox(height: AgingSpacing.lg),
        cards[2],
        const SizedBox(height: AgingSpacing.lg),
        cards[3],
      ],
    );
  }
}

class AgingBucketKpiCard extends StatelessWidget {
  final AgingPalette palette;
  final AgingLanguage language;
  final AgingBucketKpiModel kpi;

  const AgingBucketKpiCard({
    super.key,
    required this.palette,
    required this.language,
    required this.kpi,
  });

  @override
  Widget build(BuildContext context) {
    Color valueColor;
    switch (kpi.tone) {
      case AgingKpiTone.normal:
        valueColor = palette.onSurface;
        break;
      case AgingKpiTone.warning:
        valueColor = palette.onWarning;
        break;
      case AgingKpiTone.danger:
        valueColor = palette.onDanger;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(AgingSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AgingRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            kpi.label(language),
            style: AgingTypography.caption(palette.onSurfaceSecondary),
          ),
          const SizedBox(height: AgingSpacing.xs),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              '${formatAgingAmount(kpi.amount, kpi.currency)} ${kpi.currency}',
              style: AgingTypography.heading(valueColor, numeric: true),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 7. FILTER BAR & COMMERCIAL AGING DATA TABLE
// ============================================================================

class AgingFilterBar extends StatelessWidget {
  final AgingPalette palette;
  final AgingLanguage language;
  final int pageSize;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<int> onPageSizeChanged;

  const AgingFilterBar({
    super.key,
    required this.palette,
    required this.language,
    required this.pageSize,
    required this.onSearchChanged,
    required this.onPageSizeChanged,
  });

  bool get _isAr => language == AgingLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AgingSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AgingRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Wrap(
        spacing: AgingSpacing.lg,
        runSpacing: AgingSpacing.md,
        crossAxisAlignment: WrapCrossAlignment.end,
        children: [
          SizedBox(
            width: 340,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isAr ? 'العميل' : 'Customer',
                  style: AgingTypography.label(palette.onSurface),
                ),
                const SizedBox(height: AgingSpacing.xs),
                TextField(
                  onChanged: onSearchChanged,
                  style: AgingTypography.body(palette.onSurface),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: _isAr
                        ? 'ابحث برمز العميل أو الاسم...'
                        : 'Search by customer code or name...',
                    hintStyle: AgingTypography.body(palette.onSurfaceSecondary),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AgingSpacing.md,
                      vertical: AgingSpacing.sm,
                    ),
                    filled: true,
                    fillColor: palette.surface,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AgingRadii.control),
                      borderSide: BorderSide(
                        color: palette.borderControl,
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AgingRadii.control),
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
            width: 180,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isAr ? 'حجم الصفحة' : 'Page Size',
                  style: AgingTypography.label(palette.onSurface),
                ),
                const SizedBox(height: AgingSpacing.xs),
                DropdownButtonFormField<int>(
                  value: pageSize,
                  dropdownColor: palette.surface,
                  style: AgingTypography.numeric(palette.onSurface),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AgingSpacing.md,
                      vertical: AgingSpacing.sm,
                    ),
                    filled: true,
                    fillColor: palette.surface,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AgingRadii.control),
                      borderSide: BorderSide(
                        color: palette.borderControl,
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AgingRadii.control),
                      borderSide: BorderSide(
                        color: palette.focusRing,
                        width: 2,
                      ),
                    ),
                  ),
                  items: [
                    const DropdownMenuItem<int>(value: 20, child: Text('20')),
                    const DropdownMenuItem<int>(value: 50, child: Text('50')),
                    const DropdownMenuItem<int>(value: 100, child: Text('100')),
                    DropdownMenuItem<int>(
                      value: 200,
                      child: Text(_isAr ? '200 (الحد الأقصى)' : '200 (Max)'),
                    ),
                  ],
                  onChanged: (int? val) {
                    if (val != null) onPageSizeChanged(val);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CommercialAgingTable extends StatelessWidget {
  final AgingPalette palette;
  final AgingLanguage language;
  final List<CustomerAgingRowModel> rows;
  final int totalCount;
  final int pageSize;
  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChanged;

  const CommercialAgingTable({
    super.key,
    required this.palette,
    required this.language,
    required this.rows,
    required this.totalCount,
    required this.pageSize,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
  });

  bool get _isAr => language == AgingLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AgingRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 1120),
              child: Table(
                columnWidths: const {
                  0: FlexColumnWidth(1.1),
                  1: FlexColumnWidth(2.1),
                  2: FlexColumnWidth(0.7),
                  3: FlexColumnWidth(1.2),
                  4: FlexColumnWidth(1.1),
                  5: FlexColumnWidth(1.1),
                  6: FlexColumnWidth(1.1),
                  7: FlexColumnWidth(1.4),
                },
                border: TableBorder(
                  horizontalInside: BorderSide(
                    color: palette.borderDefault,
                    width: 1,
                  ),
                  verticalInside: BorderSide(
                    color: palette.borderDefault,
                    width: 1,
                  ),
                ),
                children: [
                  TableRow(
                    decoration: BoxDecoration(
                      color: palette.subtle,
                      border: Border(
                        bottom: BorderSide(
                          color: palette.borderDefault,
                          width: 1,
                        ),
                      ),
                    ),
                    children: [
                      _HeaderCell(
                        palette: palette,
                        label: _isAr ? 'رمز العميل' : 'Customer Code',
                      ),
                      _HeaderCell(
                        palette: palette,
                        label: _isAr ? 'العميل' : 'Customer',
                      ),
                      _HeaderCell(
                        palette: palette,
                        label: _isAr ? 'العملة' : 'Currency',
                      ),
                      _HeaderCell(
                        palette: palette,
                        label: _isAr ? 'جاري (0–30)' : 'Current (0–30)',
                        alignEnd: true,
                      ),
                      _HeaderCell(
                        palette: palette,
                        label: _isAr ? '31–60 يوم' : '31–60 Days',
                        alignEnd: true,
                      ),
                      _HeaderCell(
                        palette: palette,
                        label: _isAr ? '61–90 يوم' : '61–90 Days',
                        alignEnd: true,
                      ),
                      _HeaderCell(
                        palette: palette,
                        label: _isAr ? '+90 يوم' : '+90 Days',
                        alignEnd: true,
                      ),
                      _HeaderCell(
                        palette: palette,
                        label: _isAr
                            ? 'إجمالي الرصيد المفتوح'
                            : 'Total Open Balance',
                        alignEnd: true,
                      ),
                    ],
                  ),
                  ...List<TableRow>.generate(rows.length, (int index) {
                    final CustomerAgingRowModel row = rows[index];
                    final Color rowBg = index.isOdd
                        ? palette.subtle.withValues(alpha: 0.4)
                        : palette.surface;

                    return TableRow(
                      decoration: BoxDecoration(color: rowBg),
                      children: [
                        _DataCell(
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              row.customerCode,
                              style: AgingTypography.numeric(palette.onSurface),
                            ),
                          ),
                        ),
                        _DataCell(
                          child: Text(
                            row.customerName(language),
                            style: AgingTypography.body(palette.onSurface),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        _DataCell(
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              row.currency,
                              style: AgingTypography.numeric(palette.onSurface),
                            ),
                          ),
                        ),
                        _DataCell(
                          alignEnd: true,
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              formatAgingAmount(row.current0To30, row.currency),
                              style: AgingTypography.numeric(palette.onSurface),
                            ),
                          ),
                        ),
                        _DataCell(
                          alignEnd: true,
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              formatAgingAmount(row.days31To60, row.currency),
                              style: AgingTypography.numeric(palette.onSurface),
                            ),
                          ),
                        ),
                        _DataCell(
                          alignEnd: true,
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              formatAgingAmount(row.days61To90, row.currency),
                              style: AgingTypography.numeric(palette.onSurface),
                            ),
                          ),
                        ),
                        _DataCell(
                          alignEnd: true,
                          child: row.daysOver90 > 0
                              ? Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AgingSpacing.sm,
                                    vertical: AgingSpacing.xs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: palette.danger,
                                    borderRadius: BorderRadius.circular(
                                      AgingRadii.pill,
                                    ),
                                  ),
                                  child: Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                      formatAgingAmount(
                                        row.daysOver90,
                                        row.currency,
                                      ),
                                      style: AgingTypography.numeric(
                                        palette.onDanger,
                                      ),
                                    ),
                                  ),
                                )
                              : Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    formatAgingAmount(
                                      row.daysOver90,
                                      row.currency,
                                    ),
                                    style: AgingTypography.numeric(
                                      palette.onSurface,
                                    ),
                                  ),
                                ),
                        ),
                        _DataCell(
                          alignEnd: true,
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              formatAgingAmount(
                                row.totalOpenBalance,
                                row.currency,
                              ),
                              style: AgingTypography.numeric(palette.onSurface),
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AgingSpacing.lg,
              vertical: AgingSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: palette.subtle,
              border: Border(
                top: BorderSide(color: palette.borderDefault, width: 1),
              ),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AgingSpacing.md,
              runSpacing: AgingSpacing.sm,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _isAr ? 'عرض ' : 'Showing ',
                      style: AgingTypography.caption(
                        palette.onSurfaceSecondary,
                      ),
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        '1–${rows.length}',
                        style: AgingTypography.numeric(
                          palette.onSurfaceSecondary,
                          fontSize: 12,
                          weight: FontWeight.w400,
                        ),
                      ),
                    ),
                    Text(
                      _isAr ? ' من أصل ' : ' of ',
                      style: AgingTypography.caption(
                        palette.onSurfaceSecondary,
                      ),
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        '$totalCount',
                        style: AgingTypography.numeric(
                          palette.onSurfaceSecondary,
                          fontSize: 12,
                          weight: FontWeight.w400,
                        ),
                      ),
                    ),
                    Text(
                      _isAr
                          ? ' عميلًا · حجم الصفحة '
                          : ' customers · Page size ',
                      style: AgingTypography.caption(
                        palette.onSurfaceSecondary,
                      ),
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        '$pageSize',
                        style: AgingTypography.numeric(
                          palette.onSurfaceSecondary,
                          fontSize: 12,
                          weight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AgingActionButton(
                      palette: palette,
                      variant: AgingButtonVariant.secondary,
                      label: _isAr ? 'السابق' : 'Previous',
                      compact: true,
                      isDisabled: currentPage <= 1,
                      onTap: () => onPageChanged(currentPage - 1),
                    ),
                    const SizedBox(width: AgingSpacing.sm),
                    Text(
                      _isAr ? 'صفحة ' : 'Page ',
                      style: AgingTypography.caption(palette.onSurface),
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        '$currentPage / $totalPages',
                        style: AgingTypography.numeric(
                          palette.onSurface,
                          fontSize: 12,
                          weight: FontWeight.w400,
                        ),
                      ),
                    ),
                    const SizedBox(width: AgingSpacing.sm),
                    AgingActionButton(
                      palette: palette,
                      variant: AgingButtonVariant.secondary,
                      label: _isAr ? 'التالي' : 'Next',
                      compact: true,
                      isDisabled: currentPage >= totalPages,
                      onTap: () => onPageChanged(currentPage + 1),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final AgingPalette palette;
  final String label;
  final bool alignEnd;

  const _HeaderCell({
    required this.palette,
    required this.label,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AgingSpacing.md,
        vertical: AgingSpacing.sm,
      ),
      child: Align(
        alignment: alignEnd
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: Text(label, style: AgingTypography.label(palette.onSurface)),
      ),
    );
  }
}

class _DataCell extends StatelessWidget {
  final Widget child;
  final bool alignEnd;

  const _DataCell({required this.child, this.alignEnd = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 38),
      padding: const EdgeInsets.symmetric(
        horizontal: AgingSpacing.md,
        vertical: AgingSpacing.xs,
      ),
      alignment: alignEnd
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: child,
    );
  }
}

// ============================================================================
// 8. REUSABLE STATEFUL BUTTONS
// ============================================================================

enum AgingButtonVariant { primary, secondary }

class AgingActionButton extends StatefulWidget {
  final AgingPalette palette;
  final AgingButtonVariant variant;
  final IconData? icon;
  final String label;
  final VoidCallback onTap;
  final bool compact;
  final bool isDisabled;
  final bool isLoading;

  const AgingActionButton({
    super.key,
    required this.palette,
    required this.variant,
    this.icon,
    required this.label,
    required this.onTap,
    this.compact = false,
    this.isDisabled = false,
    this.isLoading = false,
  });

  @override
  State<AgingActionButton> createState() => _AgingActionButtonState();
}

class _AgingActionButtonState extends State<AgingActionButton> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final bool effectiveDisabled = widget.isDisabled || widget.isLoading;
    final AgingPalette p = widget.palette;

    final Color bg = widget.variant == AgingButtonVariant.primary
        ? (effectiveDisabled
              ? p.primary.withValues(alpha: 0.5)
              : (_pressed
                    ? p.primary.withValues(alpha: 0.82)
                    : (_hovered
                          ? p.primary.withValues(alpha: 0.9)
                          : p.primary)))
        : (_hovered || _pressed ? p.subtle : p.surface);

    final Color fg = widget.variant == AgingButtonVariant.primary
        ? p.onPrimary
        : (effectiveDisabled ? p.onSurfaceSecondary : p.onSurface);

    final Color borderColor = widget.variant == AgingButtonVariant.primary
        ? (effectiveDisabled ? p.primary.withValues(alpha: 0.5) : p.primary)
        : (effectiveDisabled ? p.borderDefault : p.borderControl);

    return FocusableActionDetector(
      enabled: !effectiveDisabled,
      onShowFocusHighlight: (bool v) => setState(() => _focused = v),
      child: MouseRegion(
        cursor: effectiveDisabled
            ? SystemMouseCursors.forbidden
            : SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() {
          _hovered = false;
          _pressed = false;
        }),
        child: GestureDetector(
          onTapDown: effectiveDisabled
              ? null
              : (_) => setState(() => _pressed = true),
          onTapUp: effectiveDisabled
              ? null
              : (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: effectiveDisabled ? null : widget.onTap,
          child: AnimatedContainer(
            duration: AgingMotion.stateChange,
            curve: AgingMotion.stateCurve,
            constraints: BoxConstraints(minHeight: widget.compact ? 32 : 36),
            padding: EdgeInsets.symmetric(
              horizontal: widget.compact ? AgingSpacing.md : AgingSpacing.lg,
              vertical: widget.compact ? AgingSpacing.xs : AgingSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(AgingRadii.control),
              border: Border.all(
                color: _focused ? p.focusRing : borderColor,
                width: _focused ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.isLoading) ...[
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(fg),
                    ),
                  ),
                  const SizedBox(width: AgingSpacing.sm),
                ] else if (widget.icon != null) ...[
                  Icon(widget.icon, size: 18, color: fg),
                  const SizedBox(width: AgingSpacing.sm),
                ],
                Text(
                  widget.label,
                  style: widget.compact
                      ? AgingTypography.caption(fg, weight: FontWeight.w500)
                      : AgingTypography.label(fg),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AgingIconButton extends StatefulWidget {
  final AgingPalette palette;
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const AgingIconButton({
    super.key,
    required this.palette,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  State<AgingIconButton> createState() => _AgingIconButtonState();
}

class _AgingIconButtonState extends State<AgingIconButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: FocusableActionDetector(
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: AgingMotion.stateChange,
              curve: AgingMotion.stateCurve,
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _hovered
                    ? widget.palette.subtle
                    : widget.palette.surface,
                borderRadius: BorderRadius.circular(AgingRadii.control),
                border: Border.all(
                  color: _focused
                      ? widget.palette.focusRing
                      : widget.palette.borderControl,
                  width: _focused ? 2 : 1,
                ),
              ),
              child: Icon(
                widget.icon,
                size: 18,
                color: widget.palette.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
