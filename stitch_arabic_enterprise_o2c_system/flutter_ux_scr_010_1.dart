import 'dart:async';
import 'package:flutter/material.dart';

// ============================================================================
// 1. DESIGN SYSTEM TOKENS (WCAG 2.2 AA — Light & Dark Modes)
//    Note: Per DESIGN.md, this system uses flat neutral surfaces and 1px
//    borders with zero decorative gradients.
// ============================================================================

class BacklogPalette {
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
  final Color warning;
  final Color onWarning;

  const BacklogPalette({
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
    required this.warning,
    required this.onWarning,
  });

  static const BacklogPalette light = BacklogPalette(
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
    warning: Color(0xFFFFF8C5),
    onWarning: Color(0xFF7D4E00),
  );

  static const BacklogPalette dark = BacklogPalette(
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
    warning: Color(0xFF2D2206),
    onWarning: Color(0xFFD29922),
  );
}

class BacklogSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class BacklogRadii {
  static const double control = 6;
  static const double card = 6;
  static const double pill = 9999;
}

class BacklogTypography {
  static const String sansFont = 'IBM Plex Sans Arabic';
  static const String monoFont = 'IBM Plex Mono';

  static TextStyle display(Color color) => TextStyle(
    fontFamily: sansFont,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.35,
    color: color,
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

  static TextStyle numeric(
    Color color, {
    FontWeight weight = FontWeight.w500,
  }) => TextStyle(
    fontFamily: monoFont,
    fontSize: 14,
    fontWeight: weight,
    height: 1.4,
    color: color,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

// ============================================================================
// 2. DATA MODELS (Injected into UI)
// ============================================================================

enum BacklogLanguage { ar, en }

enum BacklogReportTab { salesSummary, fulfillmentBacklog, commercialAging }

enum DeliveryStatusType { partial, pending }

class BacklogScopeModel {
  final String tenantId;
  final String companyId;
  final String userNameAr;
  final String userNameEn;
  final String userInitial;

  const BacklogScopeModel({
    required this.tenantId,
    required this.companyId,
    required this.userNameAr,
    required this.userNameEn,
    required this.userInitial,
  });
}

class BacklogNavItemModel {
  final String id;
  final String labelAr;
  final String labelEn;
  final IconData icon;
  final bool isLocked;

  const BacklogNavItemModel({
    required this.id,
    required this.labelAr,
    required this.labelEn,
    required this.icon,
    this.isLocked = false,
  });
}

class FulfillmentBacklogRowModel {
  final String orderNumber;
  final String customerNameAr;
  final String customerNameEn;
  final String orderDate;
  final int requestedQty;
  final int deliveredQty;
  final int remainingQty;
  final DeliveryStatusType status;

  const FulfillmentBacklogRowModel({
    required this.orderNumber,
    required this.customerNameAr,
    required this.customerNameEn,
    required this.orderDate,
    required this.requestedQty,
    required this.deliveredQty,
    required this.remainingQty,
    required this.status,
  });
}

class FulfillmentBacklogData {
  final BacklogScopeModel scope;
  final List<BacklogNavItemModel> readyNavItems;
  final List<BacklogNavItemModel> lockedNavItems;
  final String freshnessNoticeAr;
  final String freshnessNoticeEn;
  final List<FulfillmentBacklogRowModel> rows;

  const FulfillmentBacklogData({
    required this.scope,
    required this.readyNavItems,
    required this.lockedNavItems,
    required this.freshnessNoticeAr,
    required this.freshnessNoticeEn,
    required this.rows,
  });

  factory FulfillmentBacklogData.sample() {
    return const FulfillmentBacklogData(
      scope: BacklogScopeModel(
        tenantId: 'tenant-01',
        companyId: 'comp-ye-01',
        userNameAr: 'مدير المبيعات',
        userNameEn: 'Sales Manager',
        userInitial: 'م',
      ),
      readyNavItems: [
        BacklogNavItemModel(
          id: 'reports',
          labelAr: 'التقارير والعمليات',
          labelEn: 'Reports & Operations',
          icon: Icons.bar_chart_outlined,
        ),
        BacklogNavItemModel(
          id: 'catalog',
          labelAr: 'كتالوج المنتجات',
          labelEn: 'Product Catalog',
          icon: Icons.inventory_2_outlined,
        ),
        BacklogNavItemModel(
          id: 'pricing',
          labelAr: 'محاكي التسعير',
          labelEn: 'Pricing Simulator',
          icon: Icons.calculate_outlined,
        ),
      ],
      lockedNavItems: [
        BacklogNavItemModel(
          id: 'customers',
          labelAr: 'العملاء',
          labelEn: 'Customers',
          icon: Icons.group_outlined,
          isLocked: true,
        ),
        BacklogNavItemModel(
          id: 'quotations',
          labelAr: 'عروض الأسعار',
          labelEn: 'Quotations',
          icon: Icons.request_quote_outlined,
          isLocked: true,
        ),
        BacklogNavItemModel(
          id: 'orders',
          labelAr: 'أوامر البيع',
          labelEn: 'Sales Orders',
          icon: Icons.shopping_cart_outlined,
          isLocked: true,
        ),
        BacklogNavItemModel(
          id: 'deliveries',
          labelAr: 'التسليمات',
          labelEn: 'Deliveries',
          icon: Icons.local_shipping_outlined,
          isLocked: true,
        ),
        BacklogNavItemModel(
          id: 'invoices',
          labelAr: 'الفواتير',
          labelEn: 'Invoices',
          icon: Icons.receipt_long_outlined,
          isLocked: true,
        ),
        BacklogNavItemModel(
          id: 'payments',
          labelAr: 'المدفوعات',
          labelEn: 'Payments',
          icon: Icons.payments_outlined,
          isLocked: true,
        ),
        BacklogNavItemModel(
          id: 'returns',
          labelAr: 'المرتجعات',
          labelEn: 'Sales Returns',
          icon: Icons.assignment_return_outlined,
          isLocked: true,
        ),
      ],
      freshnessNoticeAr:
          'تعتمد أرقام التقارير على إسقاطات شبه آنية وقد تتأخر لحظيًا عن آخر عملية.',
      freshnessNoticeEn:
          'Report figures rely on near-real-time projections and may lag momentarily behind the latest transaction.',
      rows: [
        FulfillmentBacklogRowModel(
          orderNumber: 'SO-2026-00184',
          customerNameAr: 'شركة النخبة للتجارة والمقاولات',
          customerNameEn: 'Al-Nukhba Trading & Contracting Co.',
          orderDate: '2026-12-03',
          requestedQty: 120,
          deliveredQty: 75,
          remainingQty: 45,
          status: DeliveryStatusType.partial,
        ),
        FulfillmentBacklogRowModel(
          orderNumber: 'SO-2026-00181',
          customerNameAr: 'مؤسسة الأفق للتوريدات الصناعية',
          customerNameEn: 'Al-Ufuq Industrial Supplies Est.',
          orderDate: '2026-12-01',
          requestedQty: 40,
          deliveredQty: 0,
          remainingQty: 40,
          status: DeliveryStatusType.pending,
        ),
        FulfillmentBacklogRowModel(
          orderNumber: 'SO-2026-00179',
          customerNameAr: 'شركة رواد الطاقة والخدمات',
          customerNameEn: 'Ruwad Energy & Services Co.',
          orderDate: '2026-11-28',
          requestedQty: 250,
          deliveredQty: 180,
          remainingQty: 70,
          status: DeliveryStatusType.partial,
        ),
        FulfillmentBacklogRowModel(
          orderNumber: 'SO-2026-00174',
          customerNameAr: 'مجموعة الميناء اللوجستية',
          customerNameEn: 'Al-Mina Logistics Group',
          orderDate: '2026-11-25',
          requestedQty: 65,
          deliveredQty: 0,
          remainingQty: 65,
          status: DeliveryStatusType.pending,
        ),
        FulfillmentBacklogRowModel(
          orderNumber: 'SO-2026-00168',
          customerNameAr: 'مصنع اليمن الحديث للمعدات',
          customerNameEn: 'Modern Yemen Equipment Factory',
          orderDate: '2026-11-22',
          requestedQty: 90,
          deliveredQty: 60,
          remainingQty: 30,
          status: DeliveryStatusType.partial,
        ),
      ],
    );
  }
}

// ============================================================================
// 3. MAIN STATEFUL SCREEN
// ============================================================================

class ReportsFulfillmentBacklogScreen extends StatefulWidget {
  final FulfillmentBacklogData data;
  final Future<void> Function()? onRefresh;
  final ValueChanged<BacklogReportTab>? onTabChanged;
  final ValueChanged<String>? onNavigate;
  final ValueChanged<FulfillmentBacklogRowModel>? onSelectOrder;

  const ReportsFulfillmentBacklogScreen({
    super.key,
    required this.data,
    this.onRefresh,
    this.onTabChanged,
    this.onNavigate,
    this.onSelectOrder,
  });

  @override
  State<ReportsFulfillmentBacklogScreen> createState() =>
      _ReportsFulfillmentBacklogScreenState();
}

class _ReportsFulfillmentBacklogScreenState
    extends State<ReportsFulfillmentBacklogScreen> {
  bool _isDarkMode = false;
  BacklogLanguage _language = BacklogLanguage.ar;
  bool _isSidebarOpen = true;
  String _activeNavId = 'reports';
  BacklogReportTab _activeTab = BacklogReportTab.fulfillmentBacklog;
  bool _isRefreshing = false;

  BacklogPalette get _palette =>
      _isDarkMode ? BacklogPalette.dark : BacklogPalette.light;

  bool get _isAr => _language == BacklogLanguage.ar;

  Future<void> _handleRefresh() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);
    try {
      if (widget.onRefresh != null) {
        await widget.onRefresh!();
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = _palette;

    return Directionality(
      textDirection: _isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: palette.canvas,
        body: Column(
          children: [
            BacklogTopUtilityBar(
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
                        BacklogNavigationSidebar(
                          palette: palette,
                          isAr: _isAr,
                          readyItems: widget.data.readyNavItems,
                          lockedItems: widget.data.lockedNavItems,
                          activeNavId: _activeNavId,
                          onSelectNav: (id) {
                            setState(() => _activeNavId = id);
                            widget.onNavigate?.call(id);
                          },
                        ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(BacklogSpacing.xl),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1440),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: BacklogSpacing.md,
                                    runSpacing: BacklogSpacing.md,
                                    children: [
                                      Text(
                                        isArText(
                                          'تقارير العمليات وأعمار الديون',
                                          'Operations & Commercial Aging Reports',
                                        ),
                                        style: BacklogTypography.display(
                                          palette.onSurface,
                                        ),
                                      ),
                                      BacklogRefreshButton(
                                        palette: palette,
                                        isAr: _isAr,
                                        isRefreshing: _isRefreshing,
                                        onPressed: _handleRefresh,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: BacklogSpacing.lg),
                                  BacklogFreshnessInfoBanner(
                                    palette: palette,
                                    text: isArText(
                                      widget.data.freshnessNoticeAr,
                                      widget.data.freshnessNoticeEn,
                                    ),
                                  ),
                                  const SizedBox(height: BacklogSpacing.lg),
                                  BacklogReportTabsBar(
                                    palette: palette,
                                    isAr: _isAr,
                                    activeTab: _activeTab,
                                    onSelectTab: (tab) {
                                      setState(() => _activeTab = tab);
                                      widget.onTabChanged?.call(tab);
                                    },
                                  ),
                                  const SizedBox(height: BacklogSpacing.lg),
                                  FulfillmentBacklogTable(
                                    palette: palette,
                                    isAr: _isAr,
                                    rows: widget.data.rows,
                                    onSelectOrder: widget.onSelectOrder,
                                  ),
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

  String isArText(String ar, String en) => _isAr ? ar : en;
}

// ============================================================================
// 4. REUSABLE WIDGETS (With Stateful Hover, Focus, Pressed & Variant Styles)
// ============================================================================

class BacklogTopUtilityBar extends StatelessWidget {
  final BacklogPalette palette;
  final bool isAr;
  final bool isDarkMode;
  final BacklogScopeModel scope;
  final VoidCallback onToggleSidebar;
  final ValueChanged<BacklogLanguage> onSelectLanguage;
  final VoidCallback onToggleTheme;

  const BacklogTopUtilityBar({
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
      padding: const EdgeInsets.symmetric(horizontal: BacklogSpacing.lg),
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
          const SizedBox(width: BacklogSpacing.md),
          Flexible(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    isAr
                        ? 'نظام المبيعات والتدفق النقدي'
                        : 'Sales & Cashflow System',
                    style: BacklogTypography.heading(palette.onSurface),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: BacklogSpacing.md),
                _ScopePillBadge(palette: palette, isAr: isAr, scope: scope),
              ],
            ),
          ),
          const SizedBox(width: BacklogSpacing.md),
          _LanguageSwitcherPill(
            palette: palette,
            isAr: isAr,
            onSelectLanguage: onSelectLanguage,
          ),
          const SizedBox(width: BacklogSpacing.md),
          _UtilityIconButton(
            palette: palette,
            icon: isDarkMode
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
            tooltip: isAr ? 'تبديل المظهر الفاتح والداكن' : 'Toggle Theme',
            onPressed: onToggleTheme,
          ),
          const SizedBox(width: BacklogSpacing.md),
          _UserAvatarChip(palette: palette, isAr: isAr, scope: scope),
        ],
      ),
    );
  }
}

class _UtilityIconButton extends StatefulWidget {
  final BacklogPalette palette;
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
              borderRadius: BorderRadius.circular(BacklogRadii.control),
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
  final BacklogPalette palette;
  final bool isAr;
  final BacklogScopeModel scope;

  const _ScopePillBadge({
    required this.palette,
    required this.isAr,
    required this.scope,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: BacklogSpacing.md,
        vertical: BacklogSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(BacklogRadii.pill),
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
          const SizedBox(width: BacklogSpacing.xs),
          Text(
            isAr ? 'المستأجر: ' : 'Tenant: ',
            style: BacklogTypography.caption(palette.onSurfaceSecondary),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              scope.tenantId,
              style: BacklogTypography.caption(
                palette.onSurface,
                numeric: true,
              ),
            ),
          ),
          Text(
            isAr ? ' · الشركة: ' : ' · Company: ',
            style: BacklogTypography.caption(palette.onSurfaceSecondary),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              scope.companyId,
              style: BacklogTypography.caption(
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
  final BacklogPalette palette;
  final bool isAr;
  final ValueChanged<BacklogLanguage> onSelectLanguage;

  const _LanguageSwitcherPill({
    required this.palette,
    required this.isAr,
    required this.onSelectLanguage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(BacklogSpacing.xs),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(BacklogRadii.pill),
        border: Border.all(color: palette.borderControl, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LanguagePillOption(
            palette: palette,
            label: 'العربية',
            isSelected: isAr,
            onTap: () => onSelectLanguage(BacklogLanguage.ar),
          ),
          _LanguagePillOption(
            palette: palette,
            label: 'English',
            isSelected: !isAr,
            onTap: () => onSelectLanguage(BacklogLanguage.en),
          ),
        ],
      ),
    );
  }
}

class _LanguagePillOption extends StatefulWidget {
  final BacklogPalette palette;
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
            horizontal: BacklogSpacing.md,
            vertical: BacklogSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: widget.isSelected ? p.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(BacklogRadii.pill),
            border: widget.isSelected
                ? Border.all(color: p.borderDefault, width: 1)
                : Border.all(color: Colors.transparent, width: 1),
          ),
          child: Text(
            widget.label,
            style: BacklogTypography.label(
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
  final BacklogPalette palette;
  final bool isAr;
  final BacklogScopeModel scope;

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
        padding: const EdgeInsets.symmetric(horizontal: BacklogSpacing.sm),
        decoration: BoxDecoration(
          color: _hovered ? p.subtle : p.surface,
          borderRadius: BorderRadius.circular(BacklogRadii.control),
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
                borderRadius: BorderRadius.circular(BacklogRadii.pill),
              ),
              child: Text(
                widget.scope.userInitial,
                style: BacklogTypography.caption(p.onInfo),
              ),
            ),
            const SizedBox(width: BacklogSpacing.sm),
            Text(
              widget.isAr ? widget.scope.userNameAr : widget.scope.userNameEn,
              style: BacklogTypography.label(p.onSurface),
            ),
            const SizedBox(width: BacklogSpacing.xs),
            Icon(Icons.expand_more, size: 16, color: p.onSurfaceSecondary),
          ],
        ),
      ),
    );
  }
}

class BacklogNavigationSidebar extends StatelessWidget {
  final BacklogPalette palette;
  final bool isAr;
  final List<BacklogNavItemModel> readyItems;
  final List<BacklogNavItemModel> lockedItems;
  final String activeNavId;
  final ValueChanged<String> onSelectNav;

  const BacklogNavigationSidebar({
    super.key,
    required this.palette,
    required this.isAr,
    required this.readyItems,
    required this.lockedItems,
    required this.activeNavId,
    required this.onSelectNav,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(BacklogSpacing.md),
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
              horizontal: BacklogSpacing.md,
              vertical: BacklogSpacing.xs,
            ),
            child: Text(
              isAr ? 'النطاق التشغيلي الجاهز' : 'Ready Operational Scope',
              style: BacklogTypography.caption(palette.onSurfaceSecondary),
            ),
          ),
          const SizedBox(height: BacklogSpacing.xs),
          for (final item in readyItems) ...[
            _SidebarNavTile(
              palette: palette,
              isAr: isAr,
              item: item,
              isActive: item.id == activeNavId,
              onTap: () => onSelectNav(item.id),
            ),
            const SizedBox(height: BacklogSpacing.xs),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(vertical: BacklogSpacing.md),
            child: Divider(
              height: 1,
              thickness: 1,
              color: palette.borderDefault,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: BacklogSpacing.md,
              vertical: BacklogSpacing.xs,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    isAr
                        ? 'العمليات التجارية (قيد التجهيز)'
                        : 'Commercial Ops (In Progress)',
                    style: BacklogTypography.caption(
                      palette.onSurfaceSecondary,
                    ),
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
          const SizedBox(height: BacklogSpacing.xs),
          for (final item in lockedItems) ...[
            _SidebarNavTile(
              palette: palette,
              isAr: isAr,
              item: item,
              isActive: false,
              onTap: null,
            ),
            const SizedBox(height: BacklogSpacing.xs),
          ],
        ],
      ),
    );
  }
}

class _SidebarNavTile extends StatefulWidget {
  final BacklogPalette palette;
  final bool isAr;
  final BacklogNavItemModel item;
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
            horizontal: BacklogSpacing.md,
            vertical: locked ? BacklogSpacing.xs : BacklogSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(BacklogRadii.control),
            border: border,
          ),
          child: Row(
            children: [
              Icon(widget.item.icon, size: locked ? 16 : 18, color: iconColor),
              const SizedBox(width: BacklogSpacing.md),
              Expanded(
                child: Text(
                  widget.isAr ? widget.item.labelAr : widget.item.labelEn,
                  style: BacklogTypography.label(textColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BacklogRefreshButton extends StatefulWidget {
  final BacklogPalette palette;
  final bool isAr;
  final bool isRefreshing;
  final VoidCallback onPressed;

  const BacklogRefreshButton({
    super.key,
    required this.palette,
    required this.isAr,
    required this.isRefreshing,
    required this.onPressed,
  });

  @override
  State<BacklogRefreshButton> createState() => _BacklogRefreshButtonState();
}

class _BacklogRefreshButtonState extends State<BacklogRefreshButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return FocusableActionDetector(
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      mouseCursor: widget.isRefreshing
          ? SystemMouseCursors.progress
          : SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.isRefreshing ? null : widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(
            horizontal: BacklogSpacing.lg,
            vertical: BacklogSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: _hovered ? p.subtle : p.surface,
            borderRadius: BorderRadius.circular(BacklogRadii.control),
            border: Border.all(
              color: _focused ? p.focusRing : p.borderControl,
              width: _focused ? 2 : 1,
            ),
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
                    valueColor: AlwaysStoppedAnimation<Color>(p.onSurface),
                  ),
                )
              else
                Icon(Icons.refresh, size: 18, color: p.onSurface),
              const SizedBox(width: BacklogSpacing.sm),
              Text(
                widget.isAr ? 'تحديث يدوي' : 'Manual Refresh',
                style: BacklogTypography.label(p.onSurface),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BacklogFreshnessInfoBanner extends StatelessWidget {
  final BacklogPalette palette;
  final String text;

  const BacklogFreshnessInfoBanner({
    super.key,
    required this.palette,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(BacklogSpacing.md),
      decoration: BoxDecoration(
        color: palette.info,
        borderRadius: BorderRadius.circular(BacklogRadii.card),
        border: Border.all(
          color: palette.onInfo.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 20, color: palette.onInfo),
          const SizedBox(width: BacklogSpacing.md),
          Expanded(
            child: Text(text, style: BacklogTypography.body(palette.onInfo)),
          ),
        ],
      ),
    );
  }
}

class BacklogReportTabsBar extends StatelessWidget {
  final BacklogPalette palette;
  final bool isAr;
  final BacklogReportTab activeTab;
  final ValueChanged<BacklogReportTab> onSelectTab;

  const BacklogReportTabsBar({
    super.key,
    required this.palette,
    required this.isAr,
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
        spacing: BacklogSpacing.lg,
        children: [
          _ReportTabButton(
            palette: palette,
            label: isAr ? 'ملخص المبيعات' : 'Sales Summary',
            isSelected: activeTab == BacklogReportTab.salesSummary,
            onTap: () => onSelectTab(BacklogReportTab.salesSummary),
          ),
          _ReportTabButton(
            palette: palette,
            label: isAr ? 'متأخرات التسليم' : 'Fulfillment Backlog',
            isSelected: activeTab == BacklogReportTab.fulfillmentBacklog,
            onTap: () => onSelectTab(BacklogReportTab.fulfillmentBacklog),
          ),
          _ReportTabButton(
            palette: palette,
            label: isAr ? 'أعمار الديون التجارية' : 'Commercial Aging',
            isSelected: activeTab == BacklogReportTab.commercialAging,
            onTap: () => onSelectTab(BacklogReportTab.commercialAging),
          ),
        ],
      ),
    );
  }
}

class _ReportTabButton extends StatefulWidget {
  final BacklogPalette palette;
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
  State<_ReportTabButton> createState() => _ReportTabButtonState();
}

class _ReportTabButtonState extends State<_ReportTabButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final color = widget.isSelected
        ? p.primary
        : (_hovered ? p.onSurface : p.onSurfaceSecondary);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(
            horizontal: BacklogSpacing.sm,
            vertical: BacklogSpacing.md,
          ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: widget.isSelected ? p.primary : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(widget.label, style: BacklogTypography.label(color)),
        ),
      ),
    );
  }
}

class FulfillmentBacklogTable extends StatelessWidget {
  final BacklogPalette palette;
  final bool isAr;
  final List<FulfillmentBacklogRowModel> rows;
  final ValueChanged<FulfillmentBacklogRowModel>? onSelectOrder;

  const FulfillmentBacklogTable({
    super.key,
    required this.palette,
    required this.isAr,
    required this.rows,
    this.onSelectOrder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(BacklogRadii.card),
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
                    for (int i = 0; i < rows.length; i++)
                      _BacklogTableRow(
                        palette: palette,
                        isAr: isAr,
                        row: rows[i],
                        isStriped: i.isOdd,
                        isLast: i == rows.length - 1,
                        onTap: onSelectOrder == null
                            ? null
                            : () => onSelectOrder!(rows[i]),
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
            label: isAr ? 'رقم أمر البيع' : 'Sales Order',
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
            label: isAr ? 'تاريخ الأمر' : 'Order Date',
            alignEnd: false,
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 120,
            label: isAr ? 'الكمية المطلوبة' : 'Requested Qty',
            alignEnd: true,
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 120,
            label: isAr ? 'الكمية المُسلّمة' : 'Delivered Qty',
            alignEnd: true,
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 120,
            label: isAr ? 'الكمية المتبقية' : 'Remaining Qty',
            alignEnd: true,
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 150,
            label: isAr ? 'حالة التسليم' : 'Delivery Status',
            alignEnd: false,
            hasEndBorder: false,
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final BacklogPalette palette;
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
        horizontal: BacklogSpacing.md,
        vertical: BacklogSpacing.sm,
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
      child: Text(label, style: BacklogTypography.label(palette.onSurface)),
    );
  }
}

class _BacklogTableRow extends StatefulWidget {
  final BacklogPalette palette;
  final bool isAr;
  final FulfillmentBacklogRowModel row;
  final bool isStriped;
  final bool isLast;
  final VoidCallback? onTap;

  const _BacklogTableRow({
    required this.palette,
    required this.isAr,
    required this.row,
    required this.isStriped,
    required this.isLast,
    this.onTap,
  });

  @override
  State<_BacklogTableRow> createState() => _BacklogTableRowState();
}

class _BacklogTableRowState extends State<_BacklogTableRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    Color bgColor = p.surface;
    if (_hovered) {
      bgColor = p.subtle;
    } else if (widget.isStriped) {
      bgColor = p.subtle.withValues(alpha: 0.5);
    }

    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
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
                    widget.row.orderNumber,
                    style: BacklogTypography.numeric(p.onSurface),
                  ),
                ),
              ),
              _DataCell(
                palette: p,
                width: 240,
                hasEndBorder: true,
                child: Text(
                  widget.isAr
                      ? widget.row.customerNameAr
                      : widget.row.customerNameEn,
                  style: BacklogTypography.body(p.onSurface),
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
                    widget.row.orderDate,
                    style: BacklogTypography.numeric(p.onSurfaceSecondary),
                  ),
                ),
              ),
              _DataCell(
                palette: p,
                width: 120,
                hasEndBorder: true,
                alignment: AlignmentDirectional.centerEnd,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    widget.row.requestedQty.toString(),
                    style: BacklogTypography.numeric(p.onSurface),
                  ),
                ),
              ),
              _DataCell(
                palette: p,
                width: 120,
                hasEndBorder: true,
                alignment: AlignmentDirectional.centerEnd,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    widget.row.deliveredQty.toString(),
                    style: BacklogTypography.numeric(p.onSurface),
                  ),
                ),
              ),
              _DataCell(
                palette: p,
                width: 120,
                hasEndBorder: true,
                alignment: AlignmentDirectional.centerEnd,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    widget.row.remainingQty.toString(),
                    style: BacklogTypography.numeric(
                      p.onSurface,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              _DataCell(
                palette: p,
                width: 150,
                hasEndBorder: false,
                child: DeliveryStatusBadge(
                  palette: p,
                  isAr: widget.isAr,
                  status: widget.row.status,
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
  final BacklogPalette palette;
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
        horizontal: BacklogSpacing.md,
        vertical: BacklogSpacing.xs,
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

class DeliveryStatusBadge extends StatelessWidget {
  final BacklogPalette palette;
  final bool isAr;
  final DeliveryStatusType status;

  const DeliveryStatusBadge({
    super.key,
    required this.palette,
    required this.isAr,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final isPartial = status == DeliveryStatusType.partial;
    final bg = isPartial ? palette.warning : palette.info;
    final fg = isPartial ? palette.onWarning : palette.onInfo;
    final icon = isPartial ? Icons.schedule : Icons.pending_actions_outlined;
    final label = isPartial
        ? (isAr ? 'تسليم جزئي' : 'Partial Delivery')
        : (isAr ? 'بانتظار التسليم' : 'Pending Delivery');

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: BacklogSpacing.md,
        vertical: BacklogSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(BacklogRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: BacklogSpacing.xs),
          Text(label, style: BacklogTypography.label(fg)),
        ],
      ),
    );
  }
}
