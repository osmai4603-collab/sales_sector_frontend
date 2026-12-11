import 'package:flutter/material.dart';

// ============================================================================
// 1. DESIGN SYSTEM TOKENS (WCAG 2.2 AA — Light & Dark Modes)
// ============================================================================

class AppPalette {
  final Color canvas;
  final Color surface;
  final Color onSurface;
  final Color onSurfaceSecondary;
  final Color subtle;
  final Color borderDefault;
  final Color borderControl;
  final Color primary;
  final Color onPrimary;
  final Color focusRing;
  final Color info;
  final Color onInfo;
  final Color danger;
  final Color onDanger;

  const AppPalette({
    required this.canvas,
    required this.surface,
    required this.onSurface,
    required this.onSurfaceSecondary,
    required this.subtle,
    required this.borderDefault,
    required this.borderControl,
    required this.primary,
    required this.onPrimary,
    required this.focusRing,
    required this.info,
    required this.onInfo,
    required this.danger,
    required this.onDanger,
  });

  static const AppPalette light = AppPalette(
    canvas: Color(0xFFF6F8FA),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF1F2328),
    onSurfaceSecondary: Color(0xFF57606A),
    subtle: Color(0xFFEEF2F6),
    borderDefault: Color(0xFFD0D7DE),
    borderControl: Color(0xFF858E98),
    primary: Color(0xFF0969DA),
    onPrimary: Color(0xFFFFFFFF),
    focusRing: Color(0xFF0550AE),
    info: Color(0xFFDDF4FF),
    onInfo: Color(0xFF0550AE),
    danger: Color(0xFFFFEBE9),
    onDanger: Color(0xFFA40E26),
  );

  static const AppPalette dark = AppPalette(
    canvas: Color(0xFF0D1117),
    surface: Color(0xFF161B22),
    onSurface: Color(0xFFF0F6FC),
    onSurfaceSecondary: Color(0xFF9198A1),
    subtle: Color(0xFF1F2630),
    borderDefault: Color(0xFF30363D),
    borderControl: Color(0xFF6E7681),
    primary: Color(0xFF4493F8),
    onPrimary: Color(0xFF0D1117),
    focusRing: Color(0xFF79C0FF),
    info: Color(0xFF12263A),
    onInfo: Color(0xFF79C0FF),
    danger: Color(0xFF331418),
    onDanger: Color(0xFFFF7B72),
  );
}

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class AppRadii {
  static const double control = 6;
  static const double card = 6;
  static const double pill = 9999;
}

class AppTypography {
  static const String sansFont = 'IBM Plex Sans Arabic';
  static const String monoFont = 'IBM Plex Mono';

  static TextStyle display(Color color, {bool numeric = false}) => TextStyle(
    fontFamily: numeric ? monoFont : sansFont,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.35,
    color: color,
    fontFeatures: numeric ? const [FontFeature.tabularFigures()] : null,
  );

  static TextStyle heading(Color color) => TextStyle(
    fontFamily: sansFont,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: color,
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

enum AppLanguage { ar, en }

enum ReportTabType { salesSummary, fulfillmentBacklog, commercialAging }

class AppScopeModel {
  final String tenantId;
  final String companyId;
  final String userNameAr;
  final String userNameEn;
  final String userInitial;

  const AppScopeModel({
    required this.tenantId,
    required this.companyId,
    required this.userNameAr,
    required this.userNameEn,
    required this.userInitial,
  });
}

class NavItemModel {
  final String id;
  final String labelAr;
  final String labelEn;
  final IconData icon;
  final bool isLocked;

  const NavItemModel({
    required this.id,
    required this.labelAr,
    required this.labelEn,
    required this.icon,
    this.isLocked = false,
  });
}

class KpiMetricModel {
  final String id;
  final String labelAr;
  final String labelEn;
  final String formattedValue;
  final String? currencyCode;
  final IconData icon;

  const KpiMetricModel({
    required this.id,
    required this.labelAr,
    required this.labelEn,
    required this.formattedValue,
    this.currencyCode,
    required this.icon,
  });
}

class DailySalesRowModel {
  final String date;
  final int confirmedOrders;
  final String currency;
  final String totalSales;
  final String totalInvoices;
  final String totalCollections;

  const DailySalesRowModel({
    required this.date,
    required this.confirmedOrders,
    required this.currency,
    required this.totalSales,
    required this.totalInvoices,
    required this.totalCollections,
  });
}

class SalesSummaryReportData {
  final AppScopeModel scope;
  final List<NavItemModel> readyNavItems;
  final List<NavItemModel> lockedNavItems;
  final List<KpiMetricModel> kpis;
  final List<DailySalesRowModel> dailyRows;
  final String initialFromDate;
  final String initialToDate;

  const SalesSummaryReportData({
    required this.scope,
    required this.readyNavItems,
    required this.lockedNavItems,
    required this.kpis,
    required this.dailyRows,
    required this.initialFromDate,
    required this.initialToDate,
  });

  factory SalesSummaryReportData.sample() {
    return const SalesSummaryReportData(
      scope: AppScopeModel(
        tenantId: 'tenant-01',
        companyId: 'comp-ye-01',
        userNameAr: 'مدير المبيعات',
        userNameEn: 'Sales Manager',
        userInitial: 'م',
      ),
      readyNavItems: [
        NavItemModel(
          id: 'reports',
          labelAr: 'التقارير والعمليات',
          labelEn: 'Reports & Operations',
          icon: Icons.bar_chart_outlined,
        ),
        NavItemModel(
          id: 'catalog',
          labelAr: 'كتالوج المنتجات',
          labelEn: 'Product Catalog',
          icon: Icons.inventory_2_outlined,
        ),
        NavItemModel(
          id: 'pricing',
          labelAr: 'محاكي التسعير',
          labelEn: 'Pricing Simulator',
          icon: Icons.calculate_outlined,
        ),
      ],
      lockedNavItems: [
        NavItemModel(
          id: 'customers',
          labelAr: 'العملاء',
          labelEn: 'Customers',
          icon: Icons.group_outlined,
          isLocked: true,
        ),
        NavItemModel(
          id: 'quotations',
          labelAr: 'عروض الأسعار',
          labelEn: 'Quotations',
          icon: Icons.request_quote_outlined,
          isLocked: true,
        ),
        NavItemModel(
          id: 'orders',
          labelAr: 'أوامر البيع',
          labelEn: 'Sales Orders',
          icon: Icons.shopping_cart_outlined,
          isLocked: true,
        ),
        NavItemModel(
          id: 'deliveries',
          labelAr: 'التسليمات',
          labelEn: 'Deliveries',
          icon: Icons.local_shipping_outlined,
          isLocked: true,
        ),
        NavItemModel(
          id: 'invoices',
          labelAr: 'الفواتير',
          labelEn: 'Invoices',
          icon: Icons.receipt_long_outlined,
          isLocked: true,
        ),
        NavItemModel(
          id: 'payments',
          labelAr: 'المدفوعات',
          labelEn: 'Payments',
          icon: Icons.payments_outlined,
          isLocked: true,
        ),
        NavItemModel(
          id: 'returns',
          labelAr: 'المرتجعات',
          labelEn: 'Returns',
          icon: Icons.assignment_return_outlined,
          isLocked: true,
        ),
      ],
      kpis: [
        KpiMetricModel(
          id: 'total_sales',
          labelAr: 'إجمالي المبيعات',
          labelEn: 'Total Sales',
          formattedValue: '14,825,400.000',
          currencyCode: 'YER',
          icon: Icons.trending_up,
        ),
        KpiMetricModel(
          id: 'confirmed_orders',
          labelAr: 'عدد الأوامر المؤكدة',
          labelEn: 'Confirmed Orders',
          formattedValue: '184',
          icon: Icons.check_circle_outline,
        ),
        KpiMetricModel(
          id: 'total_invoices',
          labelAr: 'إجمالي الفواتير',
          labelEn: 'Total Invoices',
          formattedValue: '13,410,250.000',
          currencyCode: 'YER',
          icon: Icons.receipt_long_outlined,
        ),
        KpiMetricModel(
          id: 'total_collections',
          labelAr: 'إجمالي التحصيلات',
          labelEn: 'Total Collections',
          formattedValue: '11,945,000.000',
          currencyCode: 'YER',
          icon: Icons.payments_outlined,
        ),
      ],
      dailyRows: [
        DailySalesRowModel(
          date: '2026-12-11',
          confirmedOrders: 24,
          currency: 'YER',
          totalSales: '2,140,500.000',
          totalInvoices: '1,980,000.000',
          totalCollections: '1,750,000.000',
        ),
        DailySalesRowModel(
          date: '2026-12-10',
          confirmedOrders: 19,
          currency: 'YER',
          totalSales: '1,685,200.000',
          totalInvoices: '1,540,250.000',
          totalCollections: '1,420,000.000',
        ),
        DailySalesRowModel(
          date: '2026-12-09',
          confirmedOrders: 22,
          currency: 'SAR',
          totalSales: '94,500.00',
          totalInvoices: '88,200.00',
          totalCollections: '76,400.00',
        ),
        DailySalesRowModel(
          date: '2026-12-08',
          confirmedOrders: 17,
          currency: 'YER',
          totalSales: '1,490,000.000',
          totalInvoices: '1,310,000.000',
          totalCollections: '1,180,000.000',
        ),
        DailySalesRowModel(
          date: '2026-12-07',
          confirmedOrders: 21,
          currency: 'YER',
          totalSales: '1,820,700.000',
          totalInvoices: '1,690,000.000',
          totalCollections: '1,510,000.000',
        ),
      ],
      initialFromDate: '2026-12-01',
      initialToDate: '2026-12-11',
    );
  }
}

// ============================================================================
// 3. MAIN SCREEN (Stateful Shell + Model Injection)
// ============================================================================

class ReportsSalesSummaryScreen extends StatefulWidget {
  final SalesSummaryReportData data;

  const ReportsSalesSummaryScreen({super.key, required this.data});

  @override
  State<ReportsSalesSummaryScreen> createState() =>
      _ReportsSalesSummaryScreenState();
}

class _ReportsSalesSummaryScreenState extends State<ReportsSalesSummaryScreen> {
  bool _isDarkMode = false;
  bool _isSidebarExpanded = true;
  bool _isRefreshing = false;
  AppLanguage _language = AppLanguage.ar;
  String _activeNavId = 'reports';
  ReportTabType _activeTab = ReportTabType.salesSummary;

  late final TextEditingController _fromController;
  late final TextEditingController _toController;
  String? _dateValidationError;
  late List<DailySalesRowModel> _filteredRows;

  @override
  void initState() {
    super.initState();
    _fromController = TextEditingController(text: widget.data.initialFromDate);
    _toController = TextEditingController(text: widget.data.initialToDate);
    _filteredRows = List<DailySalesRowModel>.from(widget.data.dailyRows);
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  bool get _isArabic => _language == AppLanguage.ar;

  AppPalette get _palette => _isDarkMode ? AppPalette.dark : AppPalette.light;

  Future<void> _handleManualRefresh() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    setState(() => _isRefreshing = false);
  }

  void _applyDateFilter() {
    final from = _fromController.text.trim();
    final to = _toController.text.trim();

    if (from.isEmpty || to.isEmpty || from.compareTo(to) > 0) {
      setState(() {
        _dateValidationError = _isArabic
            ? 'تاريخ البداية يجب أن يكون أقدم من أو مساويًا لتاريخ النهاية (YYYY-MM-DD).'
            : 'Start date must be earlier than or equal to end date (YYYY-MM-DD).';
      });
      return;
    }

    setState(() {
      _dateValidationError = null;
      _filteredRows = widget.data.dailyRows
          .where(
            (row) =>
                row.date.compareTo(from) >= 0 && row.date.compareTo(to) <= 0,
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = _palette;
    final textDirection = _isArabic ? TextDirection.rtl : TextDirection.ltr;

    return Directionality(
      textDirection: textDirection,
      child: Scaffold(
        backgroundColor: palette.canvas,
        body: Column(
          children: [
            AppTopUtilityBar(
              palette: palette,
              scope: widget.data.scope,
              language: _language,
              isDarkMode: _isDarkMode,
              isSidebarExpanded: _isSidebarExpanded,
              onToggleSidebar: () =>
                  setState(() => _isSidebarExpanded = !_isSidebarExpanded),
              onLanguageChanged: (lang) => setState(() => _language = lang),
              onToggleTheme: () => setState(() => _isDarkMode = !_isDarkMode),
            ),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    width: _isSidebarExpanded ? 250 : 0,
                    clipBehavior: Clip.hardEdge,
                    decoration: const BoxDecoration(),
                    child: _isSidebarExpanded
                        ? AppNavigationSidebar(
                            palette: palette,
                            isArabic: _isArabic,
                            activeNavId: _activeNavId,
                            readyItems: widget.data.readyNavItems,
                            lockedItems: widget.data.lockedNavItems,
                            onSelectNav: (id) =>
                                setState(() => _activeNavId = id),
                          )
                        : const SizedBox.shrink(),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1440),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _PageHeader(
                                palette: palette,
                                isArabic: _isArabic,
                                isRefreshing: _isRefreshing,
                                onManualRefresh: _handleManualRefresh,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              NfrFreshnessInfoBanner(
                                palette: palette,
                                isArabic: _isArabic,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              ReportTabsBar(
                                palette: palette,
                                isArabic: _isArabic,
                                activeTab: _activeTab,
                                onSelectTab: (tab) =>
                                    setState(() => _activeTab = tab),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              DateRangeFilterBar(
                                palette: palette,
                                isArabic: _isArabic,
                                fromController: _fromController,
                                toController: _toController,
                                validationError: _dateValidationError,
                                onApply: _applyDateFilter,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              _KpiGridSection(
                                palette: palette,
                                isArabic: _isArabic,
                                kpis: widget.data.kpis,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              DailySalesBreakdownSection(
                                palette: palette,
                                isArabic: _isArabic,
                                rows: _filteredRows,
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
// 4. REUSABLE INDEPENDENT WIDGETS
// ============================================================================

class AppTopUtilityBar extends StatelessWidget {
  final AppPalette palette;
  final AppScopeModel scope;
  final AppLanguage language;
  final bool isDarkMode;
  final bool isSidebarExpanded;
  final VoidCallback onToggleSidebar;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final VoidCallback onToggleTheme;

  const AppTopUtilityBar({
    super.key,
    required this.palette,
    required this.scope,
    required this.language,
    required this.isDarkMode,
    required this.isSidebarExpanded,
    required this.onToggleSidebar,
    required this.onLanguageChanged,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = language == AppLanguage.ar;

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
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
                _OutlinedControlIconButton(
                  palette: palette,
                  icon: Icons.menu,
                  tooltip: isArabic
                      ? 'طي أو توسيع القائمة الجانبية'
                      : 'Toggle Sidebar',
                  onPressed: onToggleSidebar,
                ),
                const SizedBox(width: AppSpacing.md),
                Flexible(
                  child: Text(
                    isArabic
                        ? 'نظام المبيعات والتدفق النقدي'
                        : 'Sales & Cashflow System',
                    style: AppTypography.heading(palette.onSurface),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                _ScopePillBadge(
                  palette: palette,
                  scope: scope,
                  isArabic: isArabic,
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _LanguageSwitcherPill(
                palette: palette,
                language: language,
                onChanged: onLanguageChanged,
              ),
              const SizedBox(width: AppSpacing.md),
              _OutlinedControlIconButton(
                palette: palette,
                icon: isDarkMode
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                tooltip: isArabic
                    ? 'تبديل المظهر الفاتح والداكن'
                    : 'Toggle Light/Dark Theme',
                onPressed: onToggleTheme,
              ),
              const SizedBox(width: AppSpacing.md),
              _UserAvatarButton(
                palette: palette,
                scope: scope,
                isArabic: isArabic,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OutlinedControlIconButton extends StatefulWidget {
  final AppPalette palette;
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const _OutlinedControlIconButton({
    required this.palette,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  State<_OutlinedControlIconButton> createState() =>
      _OutlinedControlIconButtonState();
}

class _OutlinedControlIconButtonState
    extends State<_OutlinedControlIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _hovered ? widget.palette.subtle : widget.palette.surface,
              borderRadius: BorderRadius.circular(AppRadii.control),
              border: Border.all(color: widget.palette.borderControl, width: 1),
            ),
            child: Icon(widget.icon, size: 18, color: widget.palette.onSurface),
          ),
        ),
      ),
    );
  }
}

class _ScopePillBadge extends StatelessWidget {
  final AppPalette palette;
  final AppScopeModel scope;
  final bool isArabic;

  const _ScopePillBadge({
    required this.palette,
    required this.scope,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(AppRadii.pill),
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
          const SizedBox(width: AppSpacing.xs),
          Text(
            isArabic ? 'المستأجر: ' : 'Tenant: ',
            style: AppTypography.caption(palette.onSurfaceSecondary),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              scope.tenantId,
              style: AppTypography.caption(palette.onSurface, numeric: true),
            ),
          ),
          Text(
            isArabic ? ' · الشركة: ' : ' · Company: ',
            style: AppTypography.caption(palette.onSurfaceSecondary),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              scope.companyId,
              style: AppTypography.caption(palette.onSurface, numeric: true),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageSwitcherPill extends StatelessWidget {
  final AppPalette palette;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onChanged;

  const _LanguageSwitcherPill({
    required this.palette,
    required this.language,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: palette.borderControl, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LanguageChip(
            palette: palette,
            label: 'العربية',
            isSelected: language == AppLanguage.ar,
            onTap: () => onChanged(AppLanguage.ar),
          ),
          _LanguageChip(
            palette: palette,
            label: 'English',
            isSelected: language == AppLanguage.en,
            onTap: () => onChanged(AppLanguage.en),
          ),
        ],
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  final AppPalette palette;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageChip({
    required this.palette,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: isSelected ? palette.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: isSelected
                ? Border.all(color: palette.borderDefault, width: 1)
                : null,
          ),
          child: Text(
            label,
            style: AppTypography.label(
              isSelected ? palette.onSurface : palette.onSurfaceSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _UserAvatarButton extends StatelessWidget {
  final AppPalette palette;
  final AppScopeModel scope;
  final bool isArabic;

  const _UserAvatarButton({
    required this.palette,
    required this.scope,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 36),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadii.control),
        border: Border.all(color: palette.borderControl, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: palette.info,
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
            child: Text(
              scope.userInitial,
              style: AppTypography.caption(palette.onInfo),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            isArabic ? scope.userNameAr : scope.userNameEn,
            style: AppTypography.label(palette.onSurface),
          ),
          const SizedBox(width: AppSpacing.xs),
          Icon(Icons.expand_more, size: 16, color: palette.onSurfaceSecondary),
        ],
      ),
    );
  }
}

class AppNavigationSidebar extends StatelessWidget {
  final AppPalette palette;
  final bool isArabic;
  final String activeNavId;
  final List<NavItemModel> readyItems;
  final List<NavItemModel> lockedItems;
  final ValueChanged<String> onSelectNav;

  const AppNavigationSidebar({
    super.key,
    required this.palette,
    required this.isArabic,
    required this.activeNavId,
    required this.readyItems,
    required this.lockedItems,
    required this.onSelectNav,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: palette.surface,
        border: BorderDirectional(
          end: BorderSide(color: palette.borderDefault, width: 1),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Text(
                isArabic ? 'النطاق التشغيلي الجاهز' : 'Ready Operational Scope',
                style: AppTypography.caption(palette.onSurfaceSecondary),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            ...readyItems.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: _SidebarNavItem(
                  palette: palette,
                  item: item,
                  isArabic: isArabic,
                  isActive: item.id == activeNavId,
                  onTap: () => onSelectNav(item.id),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Divider(height: 1, color: palette.borderDefault),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isArabic
                        ? 'العمليات التجارية (قيد التجهيز)'
                        : 'Commercial Ops (Pending)',
                    style: AppTypography.caption(palette.onSurfaceSecondary),
                  ),
                  Icon(
                    Icons.lock_outline,
                    size: 14,
                    color: palette.onSurfaceSecondary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            ...lockedItems.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: _SidebarNavItem(
                  palette: palette,
                  item: item,
                  isArabic: isArabic,
                  isActive: false,
                  onTap: null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarNavItem extends StatefulWidget {
  final AppPalette palette;
  final NavItemModel item;
  final bool isArabic;
  final bool isActive;
  final VoidCallback? onTap;

  const _SidebarNavItem({
    required this.palette,
    required this.item,
    required this.isArabic,
    required this.isActive,
    this.onTap,
  });

  @override
  State<_SidebarNavItem> createState() => _SidebarNavItemState();
}

class _SidebarNavItemState extends State<_SidebarNavItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isLocked = widget.item.isLocked;
    final bgColor = widget.isActive
        ? widget.palette.info
        : (!isLocked && _hovered ? widget.palette.subtle : Colors.transparent);
    final textColor = widget.isActive
        ? widget.palette.onInfo
        : (isLocked
              ? widget.palette.onSurfaceSecondary
              : widget.palette.onSurface);
    final iconColor = widget.isActive
        ? widget.palette.onInfo
        : widget.palette.onSurfaceSecondary;

    return MouseRegion(
      cursor: isLocked
          ? SystemMouseCursors.forbidden
          : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: isLocked ? null : widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          constraints: BoxConstraints(minHeight: isLocked ? 32 : 36),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(AppRadii.control),
            border: widget.isActive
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
                size: isLocked ? 16 : 18,
                color: iconColor,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  widget.isArabic ? widget.item.labelAr : widget.item.labelEn,
                  style: AppTypography.label(textColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageHeader extends StatelessWidget {
  final AppPalette palette;
  final bool isArabic;
  final bool isRefreshing;
  final VoidCallback onManualRefresh;

  const _PageHeader({
    required this.palette,
    required this.isArabic,
    required this.isRefreshing,
    required this.onManualRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        Text(
          isArabic
              ? 'تقارير العمليات وأعمار الديون'
              : 'Operations & Commercial Aging Reports',
          style: AppTypography.display(palette.onSurface),
        ),
        ManualRefreshButton(
          palette: palette,
          isArabic: isArabic,
          isRefreshing: isRefreshing,
          onPressed: onManualRefresh,
        ),
      ],
    );
  }
}

class ManualRefreshButton extends StatefulWidget {
  final AppPalette palette;
  final bool isArabic;
  final bool isRefreshing;
  final VoidCallback onPressed;

  const ManualRefreshButton({
    super.key,
    required this.palette,
    required this.isArabic,
    required this.isRefreshing,
    required this.onPressed,
  });

  @override
  State<ManualRefreshButton> createState() => _ManualRefreshButtonState();
}

class _ManualRefreshButtonState extends State<ManualRefreshButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.isRefreshing
          ? SystemMouseCursors.wait
          : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.isRefreshing ? null : widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: _hovered && !widget.isRefreshing
                ? widget.palette.subtle
                : widget.palette.surface,
            borderRadius: BorderRadius.circular(AppRadii.control),
            border: Border.all(color: widget.palette.borderControl, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.isRefreshing)
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: widget.palette.primary,
                  ),
                )
              else
                Icon(Icons.refresh, size: 18, color: widget.palette.onSurface),
              const SizedBox(width: AppSpacing.sm),
              Text(
                widget.isArabic
                    ? (widget.isRefreshing ? 'جاري التحديث...' : 'تحديث يدوي')
                    : (widget.isRefreshing
                          ? 'Refreshing...'
                          : 'Manual Refresh'),
                style: AppTypography.label(widget.palette.onSurface),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NfrFreshnessInfoBanner extends StatelessWidget {
  final AppPalette palette;
  final bool isArabic;

  const NfrFreshnessInfoBanner({
    super.key,
    required this.palette,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: palette.info,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(
          color: palette.onInfo.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 20, color: palette.onInfo),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              isArabic
                  ? 'تعتمد أرقام التقارير على إسقاطات شبه آنية وقد تتأخر لحظيًا عن آخر عملية.'
                  : 'Report figures rely on near-real-time projections and may lag slightly behind the latest transaction.',
              style: AppTypography.body(palette.onInfo),
            ),
          ),
        ],
      ),
    );
  }
}

class ReportTabsBar extends StatelessWidget {
  final AppPalette palette;
  final bool isArabic;
  final ReportTabType activeTab;
  final ValueChanged<ReportTabType> onSelectTab;

  const ReportTabsBar({
    super.key,
    required this.palette,
    required this.isArabic,
    required this.activeTab,
    required this.onSelectTab,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: palette.borderDefault, width: 1),
        ),
      ),
      child: Wrap(
        spacing: AppSpacing.lg,
        children: [
          _ReportTabButton(
            palette: palette,
            label: isArabic ? 'ملخص المبيعات' : 'Sales Summary',
            isSelected: activeTab == ReportTabType.salesSummary,
            onTap: () => onSelectTab(ReportTabType.salesSummary),
          ),
          _ReportTabButton(
            palette: palette,
            label: isArabic ? 'متأخرات التسليم' : 'Fulfillment Backlog',
            isSelected: activeTab == ReportTabType.fulfillmentBacklog,
            onTap: () => onSelectTab(ReportTabType.fulfillmentBacklog),
          ),
          _ReportTabButton(
            palette: palette,
            label: isArabic ? 'أعمار الديون التجارية' : 'Commercial Aging',
            isSelected: activeTab == ReportTabType.commercialAging,
            onTap: () => onSelectTab(ReportTabType.commercialAging),
          ),
        ],
      ),
    );
  }
}

class _ReportTabButton extends StatelessWidget {
  final AppPalette palette;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ReportTabButton({
    required this.palette,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected ? palette.primary : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            label,
            style: AppTypography.label(
              isSelected ? palette.primary : palette.onSurfaceSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class DateRangeFilterBar extends StatelessWidget {
  final AppPalette palette;
  final bool isArabic;
  final TextEditingController fromController;
  final TextEditingController toController;
  final String? validationError;
  final VoidCallback onApply;

  const DateRangeFilterBar({
    super.key,
    required this.palette,
    required this.isArabic,
    required this.fromController,
    required this.toController,
    required this.validationError,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              _LtrDateField(
                palette: palette,
                label: isArabic ? 'من تاريخ' : 'From Date',
                controller: fromController,
              ),
              _LtrDateField(
                palette: palette,
                label: isArabic ? 'إلى تاريخ' : 'To Date',
                controller: toController,
              ),
              _PrimaryCtaButton(
                palette: palette,
                label: isArabic ? 'تطبيق التصفية' : 'Apply Filters',
                onPressed: onApply,
              ),
            ],
          ),
          if (validationError != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: palette.danger,
                borderRadius: BorderRadius.circular(AppRadii.control),
              ),
              child: Text(
                validationError!,
                style: AppTypography.caption(palette.onDanger),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LtrDateField extends StatelessWidget {
  final AppPalette palette;
  final String label;
  final TextEditingController controller;

  const _LtrDateField({
    required this.palette,
    required this.label,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.label(palette.onSurface)),
          const SizedBox(height: AppSpacing.xs),
          Directionality(
            textDirection: TextDirection.ltr,
            child: TextField(
              controller: controller,
              style: AppTypography.numeric(palette.onSurface),
              decoration: InputDecoration(
                isDense: true,
                hintText: 'YYYY-MM-DD',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                filled: true,
                fillColor: palette.surface,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.control),
                  borderSide: BorderSide(
                    color: palette.borderControl,
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.control),
                  borderSide: BorderSide(color: palette.focusRing, width: 2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryCtaButton extends StatefulWidget {
  final AppPalette palette;
  final String label;
  final VoidCallback onPressed;

  const _PrimaryCtaButton({
    required this.palette,
    required this.label,
    required this.onPressed,
  });

  @override
  State<_PrimaryCtaButton> createState() => _PrimaryCtaButtonState();
}

class _PrimaryCtaButtonState extends State<_PrimaryCtaButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 100),
          opacity: _hovered ? 0.9 : 1.0,
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: widget.palette.primary,
              borderRadius: BorderRadius.circular(AppRadii.control),
              border: Border.all(color: widget.palette.primary, width: 1),
            ),
            alignment: Alignment.center,
            child: Text(
              widget.label,
              style: AppTypography.label(widget.palette.onPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

class _KpiGridSection extends StatelessWidget {
  final AppPalette palette;
  final bool isArabic;
  final List<KpiMetricModel> kpis;

  const _KpiGridSection({
    required this.palette,
    required this.isArabic,
    required this.kpis,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 960
            ? 4
            : (constraints.maxWidth >= 600 ? 2 : 1);
        final itemWidth =
            (constraints.maxWidth - (AppSpacing.lg * (columns - 1))) / columns;

        return Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.lg,
          children: kpis
              .map(
                (kpi) => SizedBox(
                  width: itemWidth,
                  child: KpiSummaryCard(
                    palette: palette,
                    isArabic: isArabic,
                    metric: kpi,
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class KpiSummaryCard extends StatefulWidget {
  final AppPalette palette;
  final bool isArabic;
  final KpiMetricModel metric;

  const KpiSummaryCard({
    super.key,
    required this.palette,
    required this.isArabic,
    required this.metric,
  });

  @override
  State<KpiSummaryCard> createState() => _KpiSummaryCardState();
}

class _KpiSummaryCardState extends State<KpiSummaryCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: widget.palette.surface,
          borderRadius: BorderRadius.circular(AppRadii.card),
          border: Border.all(
            color: _hovered
                ? widget.palette.borderControl
                : widget.palette.borderDefault,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.isArabic
                      ? widget.metric.labelAr
                      : widget.metric.labelEn,
                  style: AppTypography.label(widget.palette.onSurfaceSecondary),
                ),
                Icon(
                  widget.metric.icon,
                  size: 18,
                  color: widget.palette.onSurfaceSecondary,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    widget.metric.formattedValue,
                    style: AppTypography.display(
                      widget.palette.onSurface,
                      numeric: true,
                    ),
                  ),
                  if (widget.metric.currencyCode != null) ...[
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      widget.metric.currencyCode!,
                      style: AppTypography.caption(
                        widget.palette.onSurfaceSecondary,
                        numeric: true,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DailySalesBreakdownSection extends StatelessWidget {
  final AppPalette palette;
  final bool isArabic;
  final List<DailySalesRowModel> rows;

  const DailySalesBreakdownSection({
    super.key,
    required this.palette,
    required this.isArabic,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isArabic ? 'التفصيل اليومي للفترة' : 'Daily Period Breakdown',
              style: AppTypography.heading(palette.onSurface),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isArabic ? 'التوقيت: ' : 'Timezone: ',
                  style: AppTypography.caption(palette.onSurfaceSecondary),
                ),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    'Asia/Aden (UTC+03:00)',
                    style: AppTypography.caption(
                      palette.onSurfaceSecondary,
                      numeric: true,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(color: palette.borderDefault, width: 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 920),
              child: Table(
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
                columnWidths: const {
                  0: FlexColumnWidth(1.2),
                  1: FlexColumnWidth(1.0),
                  2: FlexColumnWidth(0.8),
                  3: FlexColumnWidth(1.4),
                  4: FlexColumnWidth(1.4),
                  5: FlexColumnWidth(1.4),
                },
                children: [
                  TableRow(
                    decoration: BoxDecoration(color: palette.subtle),
                    children: [
                      _HeaderCell(
                        palette: palette,
                        text: isArabic ? 'التاريخ' : 'Date',
                      ),
                      _HeaderCell(
                        palette: palette,
                        text: isArabic ? 'الأوامر المؤكدة' : 'Confirmed Orders',
                      ),
                      _HeaderCell(
                        palette: palette,
                        text: isArabic ? 'العملة' : 'Currency',
                      ),
                      _HeaderCell(
                        palette: palette,
                        text: isArabic ? 'إجمالي المبيعات' : 'Total Sales',
                        alignEnd: true,
                      ),
                      _HeaderCell(
                        palette: palette,
                        text: isArabic ? 'إجمالي الفواتير' : 'Total Invoices',
                        alignEnd: true,
                      ),
                      _HeaderCell(
                        palette: palette,
                        text: isArabic
                            ? 'إجمالي التحصيلات'
                            : 'Total Collections',
                        alignEnd: true,
                      ),
                    ],
                  ),
                  ...rows.asMap().entries.map((entry) {
                    final index = entry.key;
                    final row = entry.value;
                    final rowBg = index.isOdd
                        ? palette.subtle.withValues(alpha: 0.5)
                        : palette.surface;
                    return TableRow(
                      decoration: BoxDecoration(color: rowBg),
                      children: [
                        _NumericCell(palette: palette, text: row.date),
                        _NumericCell(
                          palette: palette,
                          text: row.confirmedOrders.toString(),
                        ),
                        _NumericCell(
                          palette: palette,
                          text: row.currency,
                          secondary: true,
                        ),
                        _NumericCell(
                          palette: palette,
                          text: row.totalSales,
                          alignEnd: true,
                        ),
                        _NumericCell(
                          palette: palette,
                          text: row.totalInvoices,
                          alignEnd: true,
                        ),
                        _NumericCell(
                          palette: palette,
                          text: row.totalCollections,
                          alignEnd: true,
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final AppPalette palette;
  final String text;
  final bool alignEnd;

  const _HeaderCell({
    required this.palette,
    required this.text,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      alignment: alignEnd
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Text(text, style: AppTypography.label(palette.onSurface)),
    );
  }
}

class _NumericCell extends StatelessWidget {
  final AppPalette palette;
  final String text;
  final bool alignEnd;
  final bool secondary;

  const _NumericCell({
    required this.palette,
    required this.text,
    this.alignEnd = false,
    this.secondary = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      alignment: alignEnd
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Text(
          text,
          style: AppTypography.numeric(
            secondary ? palette.onSurfaceSecondary : palette.onSurface,
          ),
        ),
      ),
    );
  }
}
