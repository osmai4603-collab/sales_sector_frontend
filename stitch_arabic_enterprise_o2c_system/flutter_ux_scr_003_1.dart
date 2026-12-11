import 'package:flutter/material.dart';

// ============================================================================
// 1. DESIGN SYSTEM TOKENS (WCAG 2.2 AA — Light & Dark Modes)
//    Note: Per DESIGN.md, this system uses flat neutral surfaces and 1px
//    borders with zero decorative gradients.
// ============================================================================

class CatalogPalette {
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

  const CatalogPalette({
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
  });

  static const CatalogPalette light = CatalogPalette(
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
  );

  static const CatalogPalette dark = CatalogPalette(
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
  );
}

class CatalogSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class CatalogRadii {
  static const double control = 6;
  static const double card = 6;
  static const double pill = 9999;
}

class CatalogTypography {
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

enum CatalogLanguage { ar, en }

enum ProductItemType { all, goods, service }

enum TableDensity { compact, standard }

class CatalogScopeModel {
  final String tenantId;
  final String companyId;
  final String userNameAr;
  final String userNameEn;
  final String userInitial;

  const CatalogScopeModel({
    required this.tenantId,
    required this.companyId,
    required this.userNameAr,
    required this.userNameEn,
    required this.userInitial,
  });
}

class CatalogNavItemModel {
  final String id;
  final String labelAr;
  final String labelEn;
  final IconData icon;
  final bool isLocked;

  const CatalogNavItemModel({
    required this.id,
    required this.labelAr,
    required this.labelEn,
    required this.icon,
    this.isLocked = false,
  });
}

class ProductCatalogItemModel {
  final String itemRef;
  final String sku;
  final String nameAr;
  final String nameEn;
  final ProductItemType itemType;
  final String baseUomId;
  final String taxCode;
  final String taxStatusAr;
  final String taxStatusEn;
  final bool isSellable;

  const ProductCatalogItemModel({
    required this.itemRef,
    required this.sku,
    required this.nameAr,
    required this.nameEn,
    required this.itemType,
    required this.baseUomId,
    required this.taxCode,
    required this.taxStatusAr,
    required this.taxStatusEn,
    required this.isSellable,
  });
}

class ProductCatalogData {
  final CatalogScopeModel scope;
  final List<CatalogNavItemModel> readyNavItems;
  final List<CatalogNavItemModel> lockedNavItems;
  final String gapCode;
  final String gapNoticeAr;
  final String gapNoticeEn;
  final List<ProductCatalogItemModel> items;

  const ProductCatalogData({
    required this.scope,
    required this.readyNavItems,
    required this.lockedNavItems,
    required this.gapCode,
    required this.gapNoticeAr,
    required this.gapNoticeEn,
    required this.items,
  });

  factory ProductCatalogData.sample() {
    return const ProductCatalogData(
      scope: CatalogScopeModel(
        tenantId: 'tenant-01',
        companyId: 'comp-ye-01',
        userNameAr: 'مدير المبيعات',
        userNameEn: 'Sales Manager',
        userInitial: 'م',
      ),
      readyNavItems: [
        CatalogNavItemModel(
          id: 'reports',
          labelAr: 'التقارير والعمليات',
          labelEn: 'Reports & Operations',
          icon: Icons.bar_chart_outlined,
        ),
        CatalogNavItemModel(
          id: 'catalog',
          labelAr: 'كتالوج المنتجات',
          labelEn: 'Product Catalog',
          icon: Icons.inventory_2_outlined,
        ),
        CatalogNavItemModel(
          id: 'pricing',
          labelAr: 'محاكي التسعير',
          labelEn: 'Pricing Simulator',
          icon: Icons.calculate_outlined,
        ),
      ],
      lockedNavItems: [
        CatalogNavItemModel(
          id: 'customers',
          labelAr: 'العملاء',
          labelEn: 'Customers',
          icon: Icons.group_outlined,
          isLocked: true,
        ),
        CatalogNavItemModel(
          id: 'quotations',
          labelAr: 'عروض الأسعار',
          labelEn: 'Quotations',
          icon: Icons.request_quote_outlined,
          isLocked: true,
        ),
        CatalogNavItemModel(
          id: 'orders',
          labelAr: 'أوامر البيع',
          labelEn: 'Sales Orders',
          icon: Icons.shopping_cart_outlined,
          isLocked: true,
        ),
        CatalogNavItemModel(
          id: 'deliveries',
          labelAr: 'التسليمات',
          labelEn: 'Deliveries',
          icon: Icons.local_shipping_outlined,
          isLocked: true,
        ),
        CatalogNavItemModel(
          id: 'invoices',
          labelAr: 'الفواتير',
          labelEn: 'Invoices',
          icon: Icons.receipt_long_outlined,
          isLocked: true,
        ),
        CatalogNavItemModel(
          id: 'payments',
          labelAr: 'المدفوعات',
          labelEn: 'Payments',
          icon: Icons.payments_outlined,
          isLocked: true,
        ),
        CatalogNavItemModel(
          id: 'returns',
          labelAr: 'المرتجعات',
          labelEn: 'Sales Returns',
          icon: Icons.assignment_return_outlined,
          isLocked: true,
        ),
      ],
      gapCode: 'GAP-002',
      gapNoticeAr: 'إنشاء الأصناف بانتظار مرجع وحدات القياس',
      gapNoticeEn: 'Item creation awaiting UOM reference',
      items: [
        ProductCatalogItemModel(
          itemRef: '7f9c2a10-4b8d-4e3a-9c12-8a7b6c5d4e3f',
          sku: 'SKU-1042',
          nameAr: 'وحدة تحكم صناعية قياسية',
          nameEn: 'Standard Industrial Control Unit',
          itemType: ProductItemType.goods,
          baseUomId: 'uom-pcs-001',
          taxCode: 'VAT-5',
          taxStatusAr: 'خاضع للضريبة (5%)',
          taxStatusEn: 'Taxable (5%)',
          isSellable: true,
        ),
        ProductCatalogItemModel(
          itemRef: '3a14c890-7d12-49e2-b841-19c0a2e3f451',
          sku: 'SRV-2010',
          nameAr: 'خدمة التركيب والمعايرة الميدانية',
          nameEn: 'Field Installation & Calibration Service',
          itemType: ProductItemType.service,
          baseUomId: 'uom-srv-001',
          taxCode: 'VAT-5',
          taxStatusAr: 'خاضع للضريبة (5%)',
          taxStatusEn: 'Taxable (5%)',
          isSellable: true,
        ),
        ProductCatalogItemModel(
          itemRef: '9c21f540-2a48-4b7d-8e11-62d9f8c7a310',
          sku: 'SKU-1088',
          nameAr: 'حساس ضغط رقمي عالي الدقة',
          nameEn: 'High-Precision Digital Pressure Sensor',
          itemType: ProductItemType.goods,
          baseUomId: 'uom-pcs-001',
          taxCode: 'VAT-0',
          taxStatusAr: 'خاضع لنسبة صفرية (0%)',
          taxStatusEn: 'Zero-rated (0%)',
          isSellable: true,
        ),
        ProductCatalogItemModel(
          itemRef: '4e88b120-9f31-4c22-a704-51a8d6e2c904',
          sku: 'SKU-0915',
          nameAr: 'كابل توصيل محوري (إصدار متوقف)',
          nameEn: 'Coaxial Connection Cable (Discontinued)',
          itemType: ProductItemType.goods,
          baseUomId: 'uom-mtr-002',
          taxCode: 'EXEMPT',
          taxStatusAr: 'معفى من الضريبة',
          taxStatusEn: 'Tax Exempt',
          isSellable: false,
        ),
        ProductCatalogItemModel(
          itemRef: '6b50d310-1e74-4a89-9d33-74c1e9f0b218',
          sku: 'SRV-2045',
          nameAr: 'عقد صيانة وقائية سنوي',
          nameEn: 'Annual Preventive Maintenance Contract',
          itemType: ProductItemType.service,
          baseUomId: 'uom-yr-001',
          taxCode: 'VAT-5',
          taxStatusAr: 'خاضع للضريبة (5%)',
          taxStatusEn: 'Taxable (5%)',
          isSellable: true,
        ),
        ProductCatalogItemModel(
          itemRef: '2d74e980-5c19-4f10-8b27-30e5a1d9c642',
          sku: 'SKU-1120',
          nameAr: 'صمام تحكم هيدروليكي ثنائي',
          nameEn: 'Dual Hydraulic Control Valve',
          itemType: ProductItemType.goods,
          baseUomId: 'uom-pcs-001',
          taxCode: 'VAT-5',
          taxStatusAr: 'خاضع للضريبة (5%)',
          taxStatusEn: 'Taxable (5%)',
          isSellable: true,
        ),
      ],
    );
  }
}

// ============================================================================
// 3. MAIN STATEFUL SCREEN
// ============================================================================

class ProductCatalogScreen extends StatefulWidget {
  final ProductCatalogData data;
  final ValueChanged<String>? onNavigate;
  final ValueChanged<ProductCatalogItemModel>? onOpenInPricingSimulator;

  const ProductCatalogScreen({
    super.key,
    required this.data,
    this.onNavigate,
    this.onOpenInPricingSimulator,
  });

  @override
  State<ProductCatalogScreen> createState() => _ProductCatalogScreenState();
}

class _ProductCatalogScreenState extends State<ProductCatalogScreen> {
  bool _isDarkMode = false;
  CatalogLanguage _language = CatalogLanguage.ar;
  bool _isSidebarOpen = true;
  String _activeNavId = 'catalog';
  String _searchQuery = '';
  ProductItemType _selectedType = ProductItemType.all;
  TableDensity _density = TableDensity.compact;
  late String? _selectedItemRef;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedItemRef = widget.data.items.isNotEmpty
        ? widget.data.items.first.itemRef
        : null;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  CatalogPalette get _palette =>
      _isDarkMode ? CatalogPalette.dark : CatalogPalette.light;

  bool get _isAr => _language == CatalogLanguage.ar;

  List<ProductCatalogItemModel> get _filteredItems {
    final query = _searchQuery.trim().toLowerCase();
    return widget.data.items.where((item) {
      final matchesType =
          _selectedType == ProductItemType.all ||
          item.itemType == _selectedType;
      if (!matchesType) return false;
      if (query.isEmpty) return true;
      return item.sku.toLowerCase().contains(query) ||
          item.nameAr.toLowerCase().contains(query) ||
          item.nameEn.toLowerCase().contains(query);
    }).toList();
  }

  ProductCatalogItemModel? get _selectedItem {
    final list = _filteredItems;
    if (list.isEmpty) return null;
    for (final item in list) {
      if (item.itemRef == _selectedItemRef) return item;
    }
    return list.first;
  }

  void _resetFilters() {
    setState(() {
      _searchQuery = '';
      _searchController.clear();
      _selectedType = ProductItemType.all;
      if (widget.data.items.isNotEmpty) {
        _selectedItemRef = widget.data.items.first.itemRef;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = _palette;
    final filtered = _filteredItems;
    final selected = _selectedItem;

    return Directionality(
      textDirection: _isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: palette.canvas,
        body: Column(
          children: [
            CatalogTopUtilityBar(
              palette: palette,
              isAr: _isAr,
              isDarkMode: _isDarkMode,
              isSidebarOpen: _isSidebarOpen,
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
                        CatalogNavigationSidebar(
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
                          padding: const EdgeInsets.all(CatalogSpacing.xl),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1440),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  CatalogPageHeader(
                                    palette: palette,
                                    isAr: _isAr,
                                    gapCode: widget.data.gapCode,
                                    gapNotice: _isAr
                                        ? widget.data.gapNoticeAr
                                        : widget.data.gapNoticeEn,
                                  ),
                                  const SizedBox(height: CatalogSpacing.lg),
                                  CatalogFilterToolbar(
                                    palette: palette,
                                    isAr: _isAr,
                                    searchController: _searchController,
                                    searchQuery: _searchQuery,
                                    selectedType: _selectedType,
                                    density: _density,
                                    onSearchChanged: (value) {
                                      setState(() => _searchQuery = value);
                                    },
                                    onTypeChanged: (type) {
                                      setState(() => _selectedType = type);
                                    },
                                    onDensityChanged: (density) {
                                      setState(() => _density = density);
                                    },
                                  ),
                                  const SizedBox(height: CatalogSpacing.lg),
                                  _buildWorkspaceGrid(
                                    palette: palette,
                                    isDesktop: isDesktop,
                                    filtered: filtered,
                                    selected: selected,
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

  Widget _buildWorkspaceGrid({
    required CatalogPalette palette,
    required bool isDesktop,
    required List<ProductCatalogItemModel> filtered,
    required ProductCatalogItemModel? selected,
  }) {
    final tableSection = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (filtered.isNotEmpty) ...[
          CatalogDataTable(
            palette: palette,
            isAr: _isAr,
            items: filtered,
            selectedItemRef: selected?.itemRef,
            density: _density,
            onSelectItem: (item) {
              setState(() => _selectedItemRef = item.itemRef);
            },
          ),
          const SizedBox(height: CatalogSpacing.md),
        ],
        CatalogEmptyFilterCard(
          palette: palette,
          isAr: _isAr,
          isPreviewMode: filtered.isNotEmpty,
          onResetFilters: _resetFilters,
        ),
      ],
    );

    final detailSection = ProductDetailSidePanel(
      palette: palette,
      isAr: _isAr,
      item: selected,
      onOpenInPricingSimulator: selected == null
          ? null
          : () => widget.onOpenInPricingSimulator?.call(selected),
    );

    if (!isDesktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          tableSection,
          const SizedBox(height: CatalogSpacing.lg),
          detailSection,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 8, child: tableSection),
        const SizedBox(width: CatalogSpacing.lg),
        Expanded(flex: 4, child: detailSection),
      ],
    );
  }
}

// ============================================================================
// 4. REUSABLE WIDGETS (With Stateful Hover, Focus, Pressed & Variant Styles)
// ============================================================================

class CatalogTopUtilityBar extends StatelessWidget {
  final CatalogPalette palette;
  final bool isAr;
  final bool isDarkMode;
  final bool isSidebarOpen;
  final CatalogScopeModel scope;
  final VoidCallback onToggleSidebar;
  final ValueChanged<CatalogLanguage> onSelectLanguage;
  final VoidCallback onToggleTheme;

  const CatalogTopUtilityBar({
    super.key,
    required this.palette,
    required this.isAr,
    required this.isDarkMode,
    required this.isSidebarOpen,
    required this.scope,
    required this.onToggleSidebar,
    required this.onSelectLanguage,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: CatalogSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(
          bottom: BorderSide(color: palette.borderDefault, width: 1),
        ),
      ),
      child: Row(
        children: [
          _ControlIconButton(
            palette: palette,
            icon: Icons.menu,
            tooltip: isAr ? 'طي أو توسيع القائمة الجانبية' : 'Toggle Sidebar',
            onPressed: onToggleSidebar,
          ),
          const SizedBox(width: CatalogSpacing.md),
          Flexible(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    isAr
                        ? 'نظام المبيعات والتدفق النقدي'
                        : 'Sales & Cashflow System',
                    style: CatalogTypography.heading(palette.onSurface),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: CatalogSpacing.md),
                _ScopePillBadge(palette: palette, isAr: isAr, scope: scope),
              ],
            ),
          ),
          const SizedBox(width: CatalogSpacing.md),
          _LanguageSwitcherPill(
            palette: palette,
            isAr: isAr,
            onSelectLanguage: onSelectLanguage,
          ),
          const SizedBox(width: CatalogSpacing.md),
          _ControlIconButton(
            palette: palette,
            icon: isDarkMode
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
            tooltip: isAr ? 'تبديل المظهر الفاتح والداكن' : 'Toggle Theme',
            onPressed: onToggleTheme,
          ),
          const SizedBox(width: CatalogSpacing.md),
          _UserAvatarChip(palette: palette, isAr: isAr, scope: scope),
        ],
      ),
    );
  }
}

class _ControlIconButton extends StatefulWidget {
  final CatalogPalette palette;
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const _ControlIconButton({
    required this.palette,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  State<_ControlIconButton> createState() => _ControlIconButtonState();
}

class _ControlIconButtonState extends State<_ControlIconButton> {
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
              borderRadius: BorderRadius.circular(CatalogRadii.control),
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
  final CatalogPalette palette;
  final bool isAr;
  final CatalogScopeModel scope;

  const _ScopePillBadge({
    required this.palette,
    required this.isAr,
    required this.scope,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: CatalogSpacing.md,
        vertical: CatalogSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(CatalogRadii.pill),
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
          const SizedBox(width: CatalogSpacing.xs),
          Text(
            isAr ? 'المستأجر: ' : 'Tenant: ',
            style: CatalogTypography.caption(palette.onSurfaceSecondary),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              scope.tenantId,
              style: CatalogTypography.caption(
                palette.onSurface,
                numeric: true,
              ),
            ),
          ),
          Text(
            isAr ? ' · الشركة: ' : ' · Company: ',
            style: CatalogTypography.caption(palette.onSurfaceSecondary),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              scope.companyId,
              style: CatalogTypography.caption(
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
  final CatalogPalette palette;
  final bool isAr;
  final ValueChanged<CatalogLanguage> onSelectLanguage;

  const _LanguageSwitcherPill({
    required this.palette,
    required this.isAr,
    required this.onSelectLanguage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(CatalogSpacing.xs),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(CatalogRadii.pill),
        border: Border.all(color: palette.borderControl, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SegmentedPillOption(
            palette: palette,
            label: 'العربية',
            isSelected: isAr,
            isPill: true,
            onTap: () => onSelectLanguage(CatalogLanguage.ar),
          ),
          _SegmentedPillOption(
            palette: palette,
            label: 'English',
            isSelected: !isAr,
            isPill: true,
            onTap: () => onSelectLanguage(CatalogLanguage.en),
          ),
        ],
      ),
    );
  }
}

class _SegmentedPillOption extends StatefulWidget {
  final CatalogPalette palette;
  final String label;
  final bool isSelected;
  final bool isPill;
  final VoidCallback onTap;

  const _SegmentedPillOption({
    required this.palette,
    required this.label,
    required this.isSelected,
    required this.isPill,
    required this.onTap,
  });

  @override
  State<_SegmentedPillOption> createState() => _SegmentedPillOptionState();
}

class _SegmentedPillOptionState extends State<_SegmentedPillOption> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final radius = widget.isPill ? CatalogRadii.pill : CatalogRadii.control;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(
            horizontal: CatalogSpacing.md,
            vertical: CatalogSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: widget.isSelected ? p.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(radius),
            border: widget.isSelected
                ? Border.all(color: p.borderDefault, width: 1)
                : Border.all(color: Colors.transparent, width: 1),
          ),
          child: Text(
            widget.label,
            style: CatalogTypography.label(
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
  final CatalogPalette palette;
  final bool isAr;
  final CatalogScopeModel scope;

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
        padding: const EdgeInsets.symmetric(horizontal: CatalogSpacing.sm),
        decoration: BoxDecoration(
          color: _hovered ? p.subtle : p.surface,
          borderRadius: BorderRadius.circular(CatalogRadii.control),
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
                borderRadius: BorderRadius.circular(CatalogRadii.pill),
              ),
              child: Text(
                widget.scope.userInitial,
                style: CatalogTypography.caption(p.onInfo),
              ),
            ),
            const SizedBox(width: CatalogSpacing.sm),
            Text(
              widget.isAr ? widget.scope.userNameAr : widget.scope.userNameEn,
              style: CatalogTypography.label(p.onSurface),
            ),
            const SizedBox(width: CatalogSpacing.xs),
            Icon(Icons.expand_more, size: 16, color: p.onSurfaceSecondary),
          ],
        ),
      ),
    );
  }
}

class CatalogNavigationSidebar extends StatelessWidget {
  final CatalogPalette palette;
  final bool isAr;
  final List<CatalogNavItemModel> readyItems;
  final List<CatalogNavItemModel> lockedItems;
  final String activeNavId;
  final ValueChanged<String> onSelectNav;

  const CatalogNavigationSidebar({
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
      padding: const EdgeInsets.all(CatalogSpacing.md),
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
              horizontal: CatalogSpacing.md,
              vertical: CatalogSpacing.xs,
            ),
            child: Text(
              isAr ? 'النطاق التشغيلي الجاهز' : 'Ready Operational Scope',
              style: CatalogTypography.caption(palette.onSurfaceSecondary),
            ),
          ),
          const SizedBox(height: CatalogSpacing.xs),
          for (final item in readyItems) ...[
            _SidebarNavTile(
              palette: palette,
              isAr: isAr,
              item: item,
              isActive: item.id == activeNavId,
              onTap: () => onSelectNav(item.id),
            ),
            const SizedBox(height: CatalogSpacing.xs),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(vertical: CatalogSpacing.md),
            child: Divider(
              height: 1,
              thickness: 1,
              color: palette.borderDefault,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: CatalogSpacing.md,
              vertical: CatalogSpacing.xs,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    isAr
                        ? 'العمليات التجارية (قيد التجهيز)'
                        : 'Commercial Ops (In Progress)',
                    style: CatalogTypography.caption(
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
          const SizedBox(height: CatalogSpacing.xs),
          for (final item in lockedItems) ...[
            _SidebarNavTile(
              palette: palette,
              isAr: isAr,
              item: item,
              isActive: false,
              onTap: null,
            ),
            const SizedBox(height: CatalogSpacing.xs),
          ],
        ],
      ),
    );
  }
}

class _SidebarNavTile extends StatefulWidget {
  final CatalogPalette palette;
  final bool isAr;
  final CatalogNavItemModel item;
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
            horizontal: CatalogSpacing.md,
            vertical: locked ? CatalogSpacing.xs : CatalogSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(CatalogRadii.control),
            border: border,
          ),
          child: Row(
            children: [
              Icon(widget.item.icon, size: locked ? 16 : 18, color: iconColor),
              const SizedBox(width: CatalogSpacing.md),
              Expanded(
                child: Text(
                  widget.isAr ? widget.item.labelAr : widget.item.labelEn,
                  style: CatalogTypography.label(textColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CatalogPageHeader extends StatelessWidget {
  final CatalogPalette palette;
  final bool isAr;
  final String gapCode;
  final String gapNotice;

  const CatalogPageHeader({
    super.key,
    required this.palette,
    required this.isAr,
    required this.gapCode,
    required this.gapNotice,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: CatalogSpacing.md,
      runSpacing: CatalogSpacing.md,
      children: [
        Text(
          isAr ? 'كتالوج المنتجات' : 'Product Catalog',
          style: CatalogTypography.display(palette.onSurface),
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: CatalogSpacing.md,
          runSpacing: CatalogSpacing.sm,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: CatalogSpacing.md,
                vertical: CatalogSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: palette.info,
                borderRadius: BorderRadius.circular(CatalogRadii.pill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.info_outline, size: 15, color: palette.onInfo),
                  const SizedBox(width: CatalogSpacing.xs),
                  Text(
                    '$gapNotice (',
                    style: CatalogTypography.label(palette.onInfo),
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      gapCode,
                      style: CatalogTypography.caption(
                        palette.onInfo,
                        numeric: true,
                      ),
                    ),
                  ),
                  Text(')', style: CatalogTypography.label(palette.onInfo)),
                ],
              ),
            ),
            MouseRegion(
              cursor: SystemMouseCursors.forbidden,
              child: Container(
                constraints: const BoxConstraints(minHeight: 36),
                padding: const EdgeInsets.symmetric(
                  horizontal: CatalogSpacing.lg,
                  vertical: CatalogSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: palette.subtle,
                  borderRadius: BorderRadius.circular(CatalogRadii.control),
                  border: Border.all(color: palette.borderDefault, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.add,
                      size: 18,
                      color: palette.onSurfaceSecondary,
                    ),
                    const SizedBox(width: CatalogSpacing.sm),
                    Text(
                      isAr ? 'إضافة منتج' : 'Add Product',
                      style: CatalogTypography.label(
                        palette.onSurfaceSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class CatalogFilterToolbar extends StatelessWidget {
  final CatalogPalette palette;
  final bool isAr;
  final TextEditingController searchController;
  final String searchQuery;
  final ProductItemType selectedType;
  final TableDensity density;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<ProductItemType> onTypeChanged;
  final ValueChanged<TableDensity> onDensityChanged;

  const CatalogFilterToolbar({
    super.key,
    required this.palette,
    required this.isAr,
    required this.searchController,
    required this.searchQuery,
    required this.selectedType,
    required this.density,
    required this.onSearchChanged,
    required this.onTypeChanged,
    required this.onDensityChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(CatalogSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(CatalogRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: CatalogSpacing.lg,
        runSpacing: CatalogSpacing.lg,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: CatalogSpacing.lg,
            runSpacing: CatalogSpacing.md,
            children: [
              SizedBox(
                width: 340,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAr ? 'البحث' : 'Search',
                      style: CatalogTypography.label(palette.onSurface),
                    ),
                    const SizedBox(height: CatalogSpacing.xs),
                    TextField(
                      controller: searchController,
                      onChanged: onSearchChanged,
                      style: CatalogTypography.body(palette.onSurface),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: palette.surface,
                        hintText: isAr
                            ? 'ابحث بالرمز (SKU) أو اسم المنتج...'
                            : 'Search by SKU or product name...',
                        hintStyle: CatalogTypography.body(
                          palette.onSurfaceSecondary,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          size: 18,
                          color: palette.onSurfaceSecondary,
                        ),
                        suffixIcon: searchQuery.isNotEmpty
                            ? IconButton(
                                icon: Icon(
                                  Icons.close,
                                  size: 16,
                                  color: palette.onSurfaceSecondary,
                                ),
                                onPressed: () {
                                  searchController.clear();
                                  onSearchChanged('');
                                },
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: CatalogSpacing.md,
                          vertical: CatalogSpacing.sm,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            CatalogRadii.control,
                          ),
                          borderSide: BorderSide(
                            color: palette.borderControl,
                            width: 1,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            CatalogRadii.control,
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
                width: 190,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAr ? 'نوع الصنف' : 'Item Type',
                      style: CatalogTypography.label(palette.onSurface),
                    ),
                    const SizedBox(height: CatalogSpacing.xs),
                    Container(
                      height: 38,
                      padding: const EdgeInsets.symmetric(
                        horizontal: CatalogSpacing.md,
                      ),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(
                          CatalogRadii.control,
                        ),
                        border: Border.all(
                          color: palette.borderControl,
                          width: 1,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<ProductItemType>(
                          value: selectedType,
                          isExpanded: true,
                          dropdownColor: palette.surface,
                          style: CatalogTypography.body(palette.onSurface),
                          icon: Icon(
                            Icons.expand_more,
                            size: 18,
                            color: palette.onSurfaceSecondary,
                          ),
                          items: [
                            DropdownMenuItem(
                              value: ProductItemType.all,
                              child: Text(isAr ? 'الكل' : 'All'),
                            ),
                            DropdownMenuItem(
                              value: ProductItemType.goods,
                              child: Text(isAr ? 'منتج مخزني' : 'Stock Item'),
                            ),
                            DropdownMenuItem(
                              value: ProductItemType.service,
                              child: Text(isAr ? 'خدمة' : 'Service'),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) onTypeChanged(val);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isAr ? 'كثافة العرض' : 'Display Density',
                style: CatalogTypography.label(palette.onSurface),
              ),
              const SizedBox(height: CatalogSpacing.xs),
              Container(
                padding: const EdgeInsets.all(CatalogSpacing.xs),
                decoration: BoxDecoration(
                  color: palette.subtle,
                  borderRadius: BorderRadius.circular(CatalogRadii.control),
                  border: Border.all(color: palette.borderControl, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _SegmentedPillOption(
                      palette: palette,
                      label: isAr ? 'مضغوط' : 'Compact',
                      isSelected: density == TableDensity.compact,
                      isPill: false,
                      onTap: () => onDensityChanged(TableDensity.compact),
                    ),
                    _SegmentedPillOption(
                      palette: palette,
                      label: isAr ? 'قياسي' : 'Standard',
                      isSelected: density == TableDensity.standard,
                      isPill: false,
                      onTap: () => onDensityChanged(TableDensity.standard),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CatalogDataTable extends StatelessWidget {
  final CatalogPalette palette;
  final bool isAr;
  final List<ProductCatalogItemModel> items;
  final String? selectedItemRef;
  final TableDensity density;
  final ValueChanged<ProductCatalogItemModel> onSelectItem;

  const CatalogDataTable({
    super.key,
    required this.palette,
    required this.isAr,
    required this.items,
    required this.selectedItemRef,
    required this.density,
    required this.onSelectItem,
  });

  double get _rowHeight => density == TableDensity.compact ? 36 : 48;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(CatalogRadii.card),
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
                    for (int i = 0; i < items.length; i++)
                      _CatalogTableRow(
                        palette: palette,
                        isAr: isAr,
                        item: items[i],
                        rowHeight: _rowHeight,
                        isStriped: i.isEven && i != 0,
                        isSelected: items[i].itemRef == selectedItemRef,
                        isLast: i == items.length - 1,
                        onTap: () => onSelectItem(items[i]),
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
            width: 120,
            label: isAr ? 'رمز المنتج (SKU)' : 'SKU',
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 240,
            label: isAr ? 'اسم المنتج' : 'Product Name',
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 130,
            label: isAr ? 'نوع الصنف' : 'Item Type',
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 120,
            label: isAr ? 'رمز الضريبة' : 'Tax Code',
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 110,
            label: isAr ? 'قابل للبيع' : 'Sellable',
            hasEndBorder: false,
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final CatalogPalette palette;
  final double width;
  final String label;
  final bool hasEndBorder;

  const _HeaderCell({
    required this.palette,
    required this.width,
    required this.label,
    required this.hasEndBorder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(
        horizontal: CatalogSpacing.md,
        vertical: CatalogSpacing.sm,
      ),
      decoration: BoxDecoration(
        border: hasEndBorder
            ? BorderDirectional(
                end: BorderSide(color: palette.borderDefault, width: 1),
              )
            : null,
      ),
      child: Text(label, style: CatalogTypography.label(palette.onSurface)),
    );
  }
}

class _CatalogTableRow extends StatefulWidget {
  final CatalogPalette palette;
  final bool isAr;
  final ProductCatalogItemModel item;
  final double rowHeight;
  final bool isStriped;
  final bool isSelected;
  final bool isLast;
  final VoidCallback onTap;

  const _CatalogTableRow({
    required this.palette,
    required this.isAr,
    required this.item,
    required this.rowHeight,
    required this.isStriped,
    required this.isSelected,
    required this.isLast,
    required this.onTap,
  });

  @override
  State<_CatalogTableRow> createState() => _CatalogTableRowState();
}

class _CatalogTableRowState extends State<_CatalogTableRow> {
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

    final itemTypeLabel = widget.item.itemType == ProductItemType.goods
        ? (widget.isAr ? 'منتج مخزني' : 'Stock Item')
        : (widget.isAr ? 'خدمة' : 'Service');

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          constraints: BoxConstraints(minHeight: widget.rowHeight),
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
                width: 120,
                hasEndBorder: true,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    widget.item.sku,
                    style: CatalogTypography.numeric(p.onSurface),
                  ),
                ),
              ),
              _DataCell(
                palette: p,
                width: 240,
                hasEndBorder: true,
                child: Text(
                  widget.isAr ? widget.item.nameAr : widget.item.nameEn,
                  style: CatalogTypography.body(p.onSurface),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              _DataCell(
                palette: p,
                width: 130,
                hasEndBorder: true,
                child: Text(
                  itemTypeLabel,
                  style: CatalogTypography.body(p.onSurface),
                ),
              ),
              _DataCell(
                palette: p,
                width: 120,
                hasEndBorder: true,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    widget.item.taxCode,
                    style: CatalogTypography.numeric(p.onSurface),
                  ),
                ),
              ),
              _DataCell(
                palette: p,
                width: 110,
                hasEndBorder: false,
                child: SellableStatusBadge(
                  palette: p,
                  isAr: widget.isAr,
                  isSellable: widget.item.isSellable,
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
  final CatalogPalette palette;
  final double width;
  final bool hasEndBorder;
  final Widget child;

  const _DataCell({
    required this.palette,
    required this.width,
    required this.hasEndBorder,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(
        horizontal: CatalogSpacing.md,
        vertical: CatalogSpacing.xs,
      ),
      alignment: AlignmentDirectional.centerStart,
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

class SellableStatusBadge extends StatelessWidget {
  final CatalogPalette palette;
  final bool isAr;
  final bool isSellable;

  const SellableStatusBadge({
    super.key,
    required this.palette,
    required this.isAr,
    required this.isSellable,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isSellable ? palette.success : palette.subtle;
    final fg = isSellable ? palette.onSuccess : palette.onSubtle;
    final icon = isSellable
        ? Icons.check_circle_outline
        : Icons.remove_circle_outline;
    final label = isSellable ? (isAr ? 'نعم' : 'Yes') : (isAr ? 'لا' : 'No');

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: CatalogSpacing.md,
        vertical: CatalogSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(CatalogRadii.pill),
        border: isSellable
            ? null
            : Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: CatalogSpacing.xs),
          Text(label, style: CatalogTypography.label(fg)),
        ],
      ),
    );
  }
}

class CatalogEmptyFilterCard extends StatelessWidget {
  final CatalogPalette palette;
  final bool isAr;
  final bool isPreviewMode;
  final VoidCallback onResetFilters;

  const CatalogEmptyFilterCard({
    super.key,
    required this.palette,
    required this.isAr,
    required this.isPreviewMode,
    required this.onResetFilters,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(CatalogSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(CatalogRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: CatalogSpacing.md,
        runSpacing: CatalogSpacing.md,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.search_off_outlined,
                size: 20,
                color: palette.onSurfaceSecondary,
              ),
              const SizedBox(width: CatalogSpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isPreviewMode)
                    Text(
                      isAr
                          ? 'نموذج حالة عدم تطابق التصفية'
                          : 'Empty Filter State Preview',
                      style: CatalogTypography.caption(
                        palette.onSurfaceSecondary,
                      ),
                    ),
                  Text(
                    isAr
                        ? 'لا توجد منتجات مطابقة للتصفية الحالية.'
                        : 'No products match the current filter.',
                    style: CatalogTypography.body(palette.onSurface),
                  ),
                ],
              ),
            ],
          ),
          _SecondaryActionButton(
            palette: palette,
            label: isAr ? 'إعادة ضبط الفلاتر' : 'Reset Filters',
            onPressed: onResetFilters,
          ),
        ],
      ),
    );
  }
}

class _SecondaryActionButton extends StatefulWidget {
  final CatalogPalette palette;
  final String label;
  final VoidCallback onPressed;

  const _SecondaryActionButton({
    required this.palette,
    required this.label,
    required this.onPressed,
  });

  @override
  State<_SecondaryActionButton> createState() => _SecondaryActionButtonState();
}

class _SecondaryActionButtonState extends State<_SecondaryActionButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return FocusableActionDetector(
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      mouseCursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(
            horizontal: CatalogSpacing.lg,
            vertical: CatalogSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: _hovered ? p.subtle : p.surface,
            borderRadius: BorderRadius.circular(CatalogRadii.control),
            border: Border.all(
              color: _focused ? p.focusRing : p.borderControl,
              width: _focused ? 2 : 1,
            ),
          ),
          child: Text(
            widget.label,
            style: CatalogTypography.label(p.onSurface),
          ),
        ),
      ),
    );
  }
}

class ProductDetailSidePanel extends StatelessWidget {
  final CatalogPalette palette;
  final bool isAr;
  final ProductCatalogItemModel? item;
  final VoidCallback? onOpenInPricingSimulator;

  const ProductDetailSidePanel({
    super.key,
    required this.palette,
    required this.isAr,
    required this.item,
    this.onOpenInPricingSimulator,
  });

  @override
  Widget build(BuildContext context) {
    final current = item;
    return Container(
      padding: const EdgeInsets.all(CatalogSpacing.xl),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(CatalogRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: current == null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAr ? 'تفاصيل الصنف المحدد' : 'Selected Item Details',
                  style: CatalogTypography.caption(palette.onSurfaceSecondary),
                ),
                const SizedBox(height: CatalogSpacing.sm),
                Text(
                  isAr ? 'لم يتم تحديد صنف' : 'No item selected',
                  style: CatalogTypography.body(palette.onSurfaceSecondary),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.only(bottom: CatalogSpacing.md),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: palette.borderDefault,
                        width: 1,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAr ? 'تفاصيل الصنف المحدد' : 'Selected Item Details',
                        style: CatalogTypography.caption(
                          palette.onSurfaceSecondary,
                        ),
                      ),
                      const SizedBox(height: CatalogSpacing.xs),
                      Text(
                        isAr ? current.nameAr : current.nameEn,
                        style: CatalogTypography.heading(palette.onSurface),
                      ),
                      const SizedBox(height: CatalogSpacing.xs),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          current.sku,
                          style: CatalogTypography.numeric(
                            palette.onSurfaceSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: CatalogSpacing.lg),
                Text(
                  isAr ? 'معرف الصنف (ItemRef)' : 'Item Reference (ItemRef)',
                  style: CatalogTypography.caption(palette.onSurfaceSecondary),
                ),
                const SizedBox(height: CatalogSpacing.xs),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: CatalogSpacing.sm,
                    vertical: CatalogSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: palette.subtle,
                    borderRadius: BorderRadius.circular(CatalogRadii.control),
                    border: Border.all(color: palette.borderDefault, width: 1),
                  ),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: SelectableText(
                      current.itemRef,
                      style: CatalogTypography.numeric(palette.onSurface),
                    ),
                  ),
                ),
                const SizedBox(height: CatalogSpacing.md),
                _DetailMetadataRow(
                  palette: palette,
                  label: isAr ? 'وحدة القياس الأساسية' : 'Base UOM',
                  value: current.baseUomId,
                  isNumericLtr: true,
                  showBottomBorder: true,
                ),
                const SizedBox(height: CatalogSpacing.md),
                _DetailMetadataRow(
                  palette: palette,
                  label: isAr ? 'رمز الضريبة' : 'Tax Code',
                  value: current.taxCode,
                  isNumericLtr: true,
                  showBottomBorder: true,
                ),
                const SizedBox(height: CatalogSpacing.md),
                _DetailMetadataRow(
                  palette: palette,
                  label: isAr ? 'الحالة الضريبية' : 'Tax Status',
                  value: isAr ? current.taxStatusAr : current.taxStatusEn,
                  isNumericLtr: false,
                  showBottomBorder: false,
                ),
                const SizedBox(height: CatalogSpacing.lg),
                _PrimaryActionButton(
                  palette: palette,
                  icon: Icons.calculate_outlined,
                  label: isAr
                      ? 'فتح في محاكي التسعير'
                      : 'Open in Pricing Simulator',
                  onPressed: onOpenInPricingSimulator,
                ),
              ],
            ),
    );
  }
}

class _DetailMetadataRow extends StatelessWidget {
  final CatalogPalette palette;
  final String label;
  final String value;
  final bool isNumericLtr;
  final bool showBottomBorder;

  const _DetailMetadataRow({
    required this.palette,
    required this.label,
    required this.value,
    required this.isNumericLtr,
    required this.showBottomBorder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: CatalogSpacing.sm),
      decoration: showBottomBorder
          ? BoxDecoration(
              border: Border(
                bottom: BorderSide(color: palette.borderDefault, width: 1),
              ),
            )
          : null,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: CatalogTypography.label(palette.onSurfaceSecondary),
          ),
          const SizedBox(width: CatalogSpacing.md),
          if (isNumericLtr)
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                value,
                style: CatalogTypography.numeric(palette.onSurface),
              ),
            )
          else
            Flexible(
              child: Text(
                value,
                style: CatalogTypography.body(palette.onSurface),
                textAlign: TextAlign.end,
              ),
            ),
        ],
      ),
    );
  }
}

class _PrimaryActionButton extends StatefulWidget {
  final CatalogPalette palette;
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  const _PrimaryActionButton({
    required this.palette,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  State<_PrimaryActionButton> createState() => _PrimaryActionButtonState();
}

class _PrimaryActionButtonState extends State<_PrimaryActionButton> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final enabled = widget.onPressed != null;

    double opacity = 1.0;
    if (!enabled) {
      opacity = 0.55;
    } else if (_pressed) {
      opacity = 0.85;
    } else if (_hovered) {
      opacity = 0.90;
    }

    return FocusableActionDetector(
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      mouseCursor: enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.forbidden,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        onTap: widget.onPressed,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 120),
          opacity: opacity,
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(
              horizontal: CatalogSpacing.lg,
              vertical: CatalogSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: p.primary,
              borderRadius: BorderRadius.circular(CatalogRadii.control),
              border: Border.all(
                color: _focused ? p.focusRing : p.primary,
                width: _focused ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(widget.icon, size: 18, color: p.onPrimary),
                const SizedBox(width: CatalogSpacing.sm),
                Text(widget.label, style: CatalogTypography.label(p.onPrimary)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
