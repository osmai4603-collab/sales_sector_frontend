import 'package:flutter/material.dart';

// ============================================================================
// 1. DESIGN SYSTEM TOKENS (WCAG 2.2 AA — Light & Dark Modes)
//    Note: Per DESIGN.md, this system uses flat neutral surfaces and 1px
//    borders with zero decorative gradients.
// ============================================================================

class ProductCreatePalette {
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
  final Color success;
  final Color onSuccess;
  final Color warning;
  final Color onWarning;
  final Color danger;
  final Color onDanger;

  const ProductCreatePalette({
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
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
    required this.danger,
    required this.onDanger,
  });

  static const ProductCreatePalette light = ProductCreatePalette(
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
    success: Color(0xFFDAFBE1),
    onSuccess: Color(0xFF116329),
    warning: Color(0xFFFFF8C5),
    onWarning: Color(0xFF7D4E00),
    danger: Color(0xFFFFEBE9),
    onDanger: Color(0xFFA40E26),
  );

  static const ProductCreatePalette dark = ProductCreatePalette(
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
    success: Color(0xFF12261E),
    onSuccess: Color(0xFF3FB950),
    warning: Color(0xFF2D2206),
    onWarning: Color(0xFFD29922),
    danger: Color(0xFF331418),
    onDanger: Color(0xFFFF7B72),
  );
}

class ProductCreateSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class ProductCreateRadii {
  static const double control = 6;
  static const double card = 6;
  static const double pill = 9999;
}

class ProductCreateTypography {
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

enum ProductCreateLanguage { ar, en }

enum ProductItemCategory { goods, service }

class ProductCreateScopeModel {
  final String tenantId;
  final String companyId;
  final String userNameAr;
  final String userNameEn;
  final String userInitial;

  const ProductCreateScopeModel({
    required this.tenantId,
    required this.companyId,
    required this.userNameAr,
    required this.userNameEn,
    required this.userInitial,
  });
}

class ProductCreateNavItemModel {
  final String id;
  final String labelAr;
  final String labelEn;
  final IconData icon;

  const ProductCreateNavItemModel({
    required this.id,
    required this.labelAr,
    required this.labelEn,
    required this.icon,
  });
}

class UomOptionModel {
  final String code;
  final String labelAr;
  final String labelEn;

  const UomOptionModel({
    required this.code,
    required this.labelAr,
    required this.labelEn,
  });
}

class CatalogPreviewRowModel {
  final String sku;
  final String nameAr;
  final String nameEn;
  final ProductItemCategory category;
  final String taxCode;
  final bool isSellable;

  const CatalogPreviewRowModel({
    required this.sku,
    required this.nameAr,
    required this.nameEn,
    required this.category,
    required this.taxCode,
    required this.isSellable,
  });
}

class CreateProductFormModel {
  final String sku;
  final String name;
  final ProductItemCategory category;
  final String uomCode;
  final bool isSellable;
  final String taxCode;

  const CreateProductFormModel({
    required this.sku,
    required this.name,
    required this.category,
    required this.uomCode,
    required this.isSellable,
    required this.taxCode,
  });
}

class ProductCatalogCreateData {
  final ProductCreateScopeModel scope;
  final List<ProductCreateNavItemModel> navItems;
  final List<UomOptionModel> uomOptions;
  final List<CatalogPreviewRowModel> previewRows;
  final String initialSku;
  final String initialTaxCode;

  const ProductCatalogCreateData({
    required this.scope,
    required this.navItems,
    required this.uomOptions,
    required this.previewRows,
    required this.initialSku,
    required this.initialTaxCode,
  });

  factory ProductCatalogCreateData.sample() {
    return const ProductCatalogCreateData(
      scope: ProductCreateScopeModel(
        tenantId: 'tenant-01',
        companyId: 'comp-ye-01',
        userNameAr: 'مدير المبيعات',
        userNameEn: 'Sales Manager',
        userInitial: 'م',
      ),
      navItems: [
        ProductCreateNavItemModel(
          id: 'reports',
          labelAr: 'التقارير والعمليات',
          labelEn: 'Reports & Operations',
          icon: Icons.bar_chart_outlined,
        ),
        ProductCreateNavItemModel(
          id: 'catalog',
          labelAr: 'كتالوج المنتجات',
          labelEn: 'Product Catalog',
          icon: Icons.inventory_2_outlined,
        ),
        ProductCreateNavItemModel(
          id: 'pricing',
          labelAr: 'محاكي التسعير',
          labelEn: 'Pricing Simulator',
          icon: Icons.calculate_outlined,
        ),
      ],
      uomOptions: [
        UomOptionModel(
          code: 'PCS',
          labelAr: 'PCS — قطعة',
          labelEn: 'PCS — Piece',
        ),
        UomOptionModel(
          code: 'BOX',
          labelAr: 'BOX — صندوق',
          labelEn: 'BOX — Box',
        ),
        UomOptionModel(
          code: 'KG',
          labelAr: 'KG — كيلوغرام',
          labelEn: 'KG — Kilogram',
        ),
      ],
      initialSku: 'SKU-1190',
      initialTaxCode: 'VAT-5',
      previewRows: [
        CatalogPreviewRowModel(
          sku: 'SKU-1042',
          nameAr: 'وحدة تحكم صناعية قياسية',
          nameEn: 'Standard Industrial Control Unit',
          category: ProductItemCategory.goods,
          taxCode: 'VAT-5',
          isSellable: true,
        ),
        CatalogPreviewRowModel(
          sku: 'SRV-2010',
          nameAr: 'خدمة التركيب والمعايرة الميدانية',
          nameEn: 'Field Installation & Calibration Service',
          category: ProductItemCategory.service,
          taxCode: 'VAT-5',
          isSellable: true,
        ),
      ],
    );
  }
}

// ============================================================================
// 3. MAIN STATEFUL SCREEN
// ============================================================================

class ProductCatalogCreateDrawerScreen extends StatefulWidget {
  final ProductCatalogCreateData data;
  final ValueChanged<String>? onNavigate;
  final ValueChanged<CreateProductFormModel>? onSaveProduct;

  const ProductCatalogCreateDrawerScreen({
    super.key,
    required this.data,
    this.onNavigate,
    this.onSaveProduct,
  });

  @override
  State<ProductCatalogCreateDrawerScreen> createState() =>
      _ProductCatalogCreateDrawerScreenState();
}

class _ProductCatalogCreateDrawerScreenState
    extends State<ProductCatalogCreateDrawerScreen> {
  bool _isDarkMode = false;
  ProductCreateLanguage _language = ProductCreateLanguage.ar;
  bool _isSidebarOpen = true;
  String _activeNavId = 'catalog';
  bool _isDrawerOpen = true;
  late List<CatalogPreviewRowModel> _rows;

  @override
  void initState() {
    super.initState();
    _rows = List<CatalogPreviewRowModel>.from(widget.data.previewRows);
  }

  ProductCreatePalette get _palette =>
      _isDarkMode ? ProductCreatePalette.dark : ProductCreatePalette.light;

  bool get _isAr => _language == ProductCreateLanguage.ar;

  void _handleSave(CreateProductFormModel form) {
    setState(() {
      _rows.insert(
        0,
        CatalogPreviewRowModel(
          sku: form.sku,
          nameAr: form.name,
          nameEn: form.name,
          category: form.category,
          taxCode: form.taxCode,
          isSellable: form.isSellable,
        ),
      );
      _isDrawerOpen = false;
    });
    widget.onSaveProduct?.call(form);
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
            ProductCreateTopUtilityBar(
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
              child: Stack(
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isDesktop = constraints.maxWidth >= 1024;
                      final showSidebar = isDesktop && _isSidebarOpen;

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (showSidebar)
                            ProductCreateNavigationSidebar(
                              palette: palette,
                              isAr: _isAr,
                              items: widget.data.navItems,
                              activeNavId: _activeNavId,
                              onSelectNav: (id) {
                                setState(() => _activeNavId = id);
                                widget.onNavigate?.call(id);
                              },
                            ),
                          Expanded(
                            child: UnderlyingCatalogPreview(
                              palette: palette,
                              isAr: _isAr,
                              rows: _rows,
                              onOpenDrawer: () {
                                setState(() => _isDrawerOpen = true);
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  if (_isDrawerOpen)
                    Positioned.directional(
                      textDirection: _isAr
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      top: 0,
                      bottom: 0,
                      end: 0,
                      child: CreateProductSlideOverDrawer(
                        palette: palette,
                        isAr: _isAr,
                        uomOptions: widget.data.uomOptions,
                        initialSku: widget.data.initialSku,
                        initialTaxCode: widget.data.initialTaxCode,
                        onClose: () {
                          setState(() => _isDrawerOpen = false);
                        },
                        onSave: _handleSave,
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
// 4. REUSABLE WIDGETS (With Stateful Hover, Focus, Pressed & Variant Styles)
// ============================================================================

class ProductCreateTopUtilityBar extends StatelessWidget {
  final ProductCreatePalette palette;
  final bool isAr;
  final bool isDarkMode;
  final ProductCreateScopeModel scope;
  final VoidCallback onToggleSidebar;
  final ValueChanged<ProductCreateLanguage> onSelectLanguage;
  final VoidCallback onToggleTheme;

  const ProductCreateTopUtilityBar({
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
      padding: const EdgeInsets.symmetric(horizontal: ProductCreateSpacing.lg),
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
          const SizedBox(width: ProductCreateSpacing.md),
          Flexible(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    isAr
                        ? 'نظام المبيعات والتدفق النقدي'
                        : 'Sales & Cashflow System',
                    style: ProductCreateTypography.heading(palette.onSurface),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: ProductCreateSpacing.md),
                _ScopePillBadge(palette: palette, isAr: isAr, scope: scope),
              ],
            ),
          ),
          const SizedBox(width: ProductCreateSpacing.md),
          _LanguageSwitcherPill(
            palette: palette,
            isAr: isAr,
            onSelectLanguage: onSelectLanguage,
          ),
          const SizedBox(width: ProductCreateSpacing.md),
          _UtilityIconButton(
            palette: palette,
            icon: isDarkMode
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
            tooltip: isAr ? 'تبديل المظهر الفاتح والداكن' : 'Toggle Theme',
            onPressed: onToggleTheme,
          ),
          const SizedBox(width: ProductCreateSpacing.md),
          _UserAvatarChip(palette: palette, isAr: isAr, scope: scope),
        ],
      ),
    );
  }
}

class _UtilityIconButton extends StatefulWidget {
  final ProductCreatePalette palette;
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
              borderRadius: BorderRadius.circular(ProductCreateRadii.control),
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
  final ProductCreatePalette palette;
  final bool isAr;
  final ProductCreateScopeModel scope;

  const _ScopePillBadge({
    required this.palette,
    required this.isAr,
    required this.scope,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: ProductCreateSpacing.md,
        vertical: ProductCreateSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(ProductCreateRadii.pill),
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
          const SizedBox(width: ProductCreateSpacing.xs),
          Text(
            isAr ? 'المستأجر: ' : 'Tenant: ',
            style: ProductCreateTypography.caption(palette.onSurfaceSecondary),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              scope.tenantId,
              style: ProductCreateTypography.caption(
                palette.onSurface,
                numeric: true,
              ),
            ),
          ),
          Text(
            isAr ? ' · الشركة: ' : ' · Company: ',
            style: ProductCreateTypography.caption(palette.onSurfaceSecondary),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              scope.companyId,
              style: ProductCreateTypography.caption(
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
  final ProductCreatePalette palette;
  final bool isAr;
  final ValueChanged<ProductCreateLanguage> onSelectLanguage;

  const _LanguageSwitcherPill({
    required this.palette,
    required this.isAr,
    required this.onSelectLanguage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(ProductCreateSpacing.xs),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(ProductCreateRadii.pill),
        border: Border.all(color: palette.borderControl, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LanguagePillOption(
            palette: palette,
            label: 'العربية',
            isSelected: isAr,
            onTap: () => onSelectLanguage(ProductCreateLanguage.ar),
          ),
          _LanguagePillOption(
            palette: palette,
            label: 'English',
            isSelected: !isAr,
            onTap: () => onSelectLanguage(ProductCreateLanguage.en),
          ),
        ],
      ),
    );
  }
}

class _LanguagePillOption extends StatefulWidget {
  final ProductCreatePalette palette;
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
            horizontal: ProductCreateSpacing.md,
            vertical: ProductCreateSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: widget.isSelected ? p.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(ProductCreateRadii.pill),
            border: widget.isSelected
                ? Border.all(color: p.borderDefault, width: 1)
                : Border.all(color: Colors.transparent, width: 1),
          ),
          child: Text(
            widget.label,
            style: ProductCreateTypography.label(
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
  final ProductCreatePalette palette;
  final bool isAr;
  final ProductCreateScopeModel scope;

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
        padding: const EdgeInsets.symmetric(
          horizontal: ProductCreateSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: _hovered ? p.subtle : p.surface,
          borderRadius: BorderRadius.circular(ProductCreateRadii.control),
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
                borderRadius: BorderRadius.circular(ProductCreateRadii.pill),
              ),
              child: Text(
                widget.scope.userInitial,
                style: ProductCreateTypography.caption(p.onInfo),
              ),
            ),
            const SizedBox(width: ProductCreateSpacing.sm),
            Text(
              widget.isAr ? widget.scope.userNameAr : widget.scope.userNameEn,
              style: ProductCreateTypography.label(p.onSurface),
            ),
            const SizedBox(width: ProductCreateSpacing.xs),
            Icon(Icons.expand_more, size: 16, color: p.onSurfaceSecondary),
          ],
        ),
      ),
    );
  }
}

class ProductCreateNavigationSidebar extends StatelessWidget {
  final ProductCreatePalette palette;
  final bool isAr;
  final List<ProductCreateNavItemModel> items;
  final String activeNavId;
  final ValueChanged<String> onSelectNav;

  const ProductCreateNavigationSidebar({
    super.key,
    required this.palette,
    required this.isAr,
    required this.items,
    required this.activeNavId,
    required this.onSelectNav,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(ProductCreateSpacing.md),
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
              horizontal: ProductCreateSpacing.md,
              vertical: ProductCreateSpacing.xs,
            ),
            child: Text(
              isAr ? 'النطاق التشغيلي الجاهز' : 'Ready Operational Scope',
              style: ProductCreateTypography.caption(
                palette.onSurfaceSecondary,
              ),
            ),
          ),
          const SizedBox(height: ProductCreateSpacing.xs),
          for (final item in items) ...[
            _SidebarNavTile(
              palette: palette,
              isAr: isAr,
              item: item,
              isActive: item.id == activeNavId,
              onTap: () => onSelectNav(item.id),
            ),
            const SizedBox(height: ProductCreateSpacing.xs),
          ],
        ],
      ),
    );
  }
}

class _SidebarNavTile extends StatefulWidget {
  final ProductCreatePalette palette;
  final bool isAr;
  final ProductCreateNavItemModel item;
  final bool isActive;
  final VoidCallback onTap;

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
    Color bgColor = Colors.transparent;
    Color textColor = p.onSurface;
    Color iconColor = p.onSurfaceSecondary;
    Border? border;

    if (widget.isActive) {
      bgColor = p.info;
      textColor = p.onInfo;
      iconColor = p.onInfo;
      border = Border.all(color: p.onInfo.withValues(alpha: 0.2), width: 1);
    } else if (_hovered) {
      bgColor = p.subtle;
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
          padding: const EdgeInsets.symmetric(
            horizontal: ProductCreateSpacing.md,
            vertical: ProductCreateSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(ProductCreateRadii.control),
            border: border,
          ),
          child: Row(
            children: [
              Icon(widget.item.icon, size: 18, color: iconColor),
              const SizedBox(width: ProductCreateSpacing.md),
              Expanded(
                child: Text(
                  widget.isAr ? widget.item.labelAr : widget.item.labelEn,
                  style: ProductCreateTypography.label(textColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class UnderlyingCatalogPreview extends StatelessWidget {
  final ProductCreatePalette palette;
  final bool isAr;
  final List<CatalogPreviewRowModel> rows;
  final VoidCallback onOpenDrawer;

  const UnderlyingCatalogPreview({
    super.key,
    required this.palette,
    required this.isAr,
    required this.rows,
    required this.onOpenDrawer,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(ProductCreateSpacing.xl),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: ProductCreateSpacing.md,
                runSpacing: ProductCreateSpacing.md,
                children: [
                  Text(
                    isAr ? 'كتالوج المنتجات' : 'Product Catalog',
                    style: ProductCreateTypography.display(palette.onSurface),
                  ),
                  _PrimaryButton(
                    palette: palette,
                    icon: Icons.add,
                    label: isAr ? 'إضافة منتج جديد' : 'Add New Product',
                    onPressed: onOpenDrawer,
                  ),
                ],
              ),
              const SizedBox(height: ProductCreateSpacing.lg),
              Container(
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(ProductCreateRadii.card),
                  border: Border.all(color: palette.borderDefault, width: 1),
                ),
                clipBehavior: Clip.antiAlias,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: constraints.maxWidth,
                        ),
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
                                    _PreviewCell(
                                      palette: palette,
                                      width: 120,
                                      hasEndBorder: true,
                                      child: Text(
                                        isAr ? 'رمز المنتج (SKU)' : 'SKU',
                                        style: ProductCreateTypography.label(
                                          palette.onSurface,
                                        ),
                                      ),
                                    ),
                                    _PreviewCell(
                                      palette: palette,
                                      width: 240,
                                      hasEndBorder: true,
                                      child: Text(
                                        isAr ? 'اسم المنتج' : 'Product Name',
                                        style: ProductCreateTypography.label(
                                          palette.onSurface,
                                        ),
                                      ),
                                    ),
                                    _PreviewCell(
                                      palette: palette,
                                      width: 130,
                                      hasEndBorder: true,
                                      child: Text(
                                        isAr ? 'نوع الصنف' : 'Item Type',
                                        style: ProductCreateTypography.label(
                                          palette.onSurface,
                                        ),
                                      ),
                                    ),
                                    _PreviewCell(
                                      palette: palette,
                                      width: 120,
                                      hasEndBorder: true,
                                      child: Text(
                                        isAr ? 'رمز الضريبة' : 'Tax Code',
                                        style: ProductCreateTypography.label(
                                          palette.onSurface,
                                        ),
                                      ),
                                    ),
                                    _PreviewCell(
                                      palette: palette,
                                      width: 110,
                                      hasEndBorder: false,
                                      child: Text(
                                        isAr ? 'قابل للبيع' : 'Sellable',
                                        style: ProductCreateTypography.label(
                                          palette.onSurface,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              for (int i = 0; i < rows.length; i++)
                                Container(
                                  constraints: const BoxConstraints(
                                    minHeight: 36,
                                  ),
                                  decoration: BoxDecoration(
                                    color: i.isOdd
                                        ? palette.subtle.withValues(alpha: 0.5)
                                        : palette.surface,
                                    border: i == rows.length - 1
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
                                      _PreviewCell(
                                        palette: palette,
                                        width: 120,
                                        hasEndBorder: true,
                                        child: Directionality(
                                          textDirection: TextDirection.ltr,
                                          child: Text(
                                            rows[i].sku,
                                            style:
                                                ProductCreateTypography.numeric(
                                                  palette.onSurface,
                                                ),
                                          ),
                                        ),
                                      ),
                                      _PreviewCell(
                                        palette: palette,
                                        width: 240,
                                        hasEndBorder: true,
                                        child: Text(
                                          isAr
                                              ? rows[i].nameAr
                                              : rows[i].nameEn,
                                          style: ProductCreateTypography.body(
                                            palette.onSurface,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      _PreviewCell(
                                        palette: palette,
                                        width: 130,
                                        hasEndBorder: true,
                                        child: Text(
                                          rows[i].category ==
                                                  ProductItemCategory.goods
                                              ? (isAr
                                                    ? 'منتج مخزني'
                                                    : 'Stock Item')
                                              : (isAr ? 'خدمة' : 'Service'),
                                          style: ProductCreateTypography.body(
                                            palette.onSurface,
                                          ),
                                        ),
                                      ),
                                      _PreviewCell(
                                        palette: palette,
                                        width: 120,
                                        hasEndBorder: true,
                                        child: Directionality(
                                          textDirection: TextDirection.ltr,
                                          child: Text(
                                            rows[i].taxCode,
                                            style:
                                                ProductCreateTypography.numeric(
                                                  palette.onSurface,
                                                ),
                                          ),
                                        ),
                                      ),
                                      _PreviewCell(
                                        palette: palette,
                                        width: 110,
                                        hasEndBorder: false,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: ProductCreateSpacing.md,
                                            vertical: ProductCreateSpacing.xs,
                                          ),
                                          decoration: BoxDecoration(
                                            color: rows[i].isSellable
                                                ? palette.success
                                                : palette.subtle,
                                            borderRadius: BorderRadius.circular(
                                              ProductCreateRadii.pill,
                                            ),
                                          ),
                                          child: Text(
                                            rows[i].isSellable
                                                ? (isAr ? 'نعم' : 'Yes')
                                                : (isAr ? 'لا' : 'No'),
                                            style:
                                                ProductCreateTypography.label(
                                                  rows[i].isSellable
                                                      ? palette.onSuccess
                                                      : palette
                                                            .onSurfaceSecondary,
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewCell extends StatelessWidget {
  final ProductCreatePalette palette;
  final double width;
  final bool hasEndBorder;
  final Widget child;

  const _PreviewCell({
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
        horizontal: ProductCreateSpacing.md,
        vertical: ProductCreateSpacing.xs,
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

class CreateProductSlideOverDrawer extends StatefulWidget {
  final ProductCreatePalette palette;
  final bool isAr;
  final List<UomOptionModel> uomOptions;
  final String initialSku;
  final String initialTaxCode;
  final VoidCallback onClose;
  final ValueChanged<CreateProductFormModel> onSave;

  const CreateProductSlideOverDrawer({
    super.key,
    required this.palette,
    required this.isAr,
    required this.uomOptions,
    required this.initialSku,
    required this.initialTaxCode,
    required this.onClose,
    required this.onSave,
  });

  @override
  State<CreateProductSlideOverDrawer> createState() =>
      _CreateProductSlideOverDrawerState();
}

class _CreateProductSlideOverDrawerState
    extends State<CreateProductSlideOverDrawer> {
  late final TextEditingController _skuController;
  final TextEditingController _nameController = TextEditingController();
  late final TextEditingController _taxCodeController;
  ProductItemCategory _category = ProductItemCategory.goods;
  late String _selectedUomCode;
  bool _isSellable = true;
  bool _taxValidationError = false;

  @override
  void initState() {
    super.initState();
    _skuController = TextEditingController(text: widget.initialSku);
    _taxCodeController = TextEditingController(text: widget.initialTaxCode);
    _selectedUomCode = widget.uomOptions.isNotEmpty
        ? widget.uomOptions.first.code
        : 'PCS';
  }

  @override
  void dispose() {
    _skuController.dispose();
    _nameController.dispose();
    _taxCodeController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    final tax = _taxCodeController.text.trim();
    if (_isSellable && tax.isEmpty) {
      setState(() => _taxValidationError = true);
      return;
    }
    setState(() => _taxValidationError = false);

    final sku = _skuController.text.trim().isEmpty
        ? widget.initialSku
        : _skuController.text.trim();
    final name = _nameController.text.trim().isEmpty
        ? (widget.isAr ? 'منتج جديد' : 'New Product')
        : _nameController.text.trim();

    widget.onSave(
      CreateProductFormModel(
        sku: sku,
        name: name,
        category: _category,
        uomCode: _selectedUomCode,
        isSellable: _isSellable,
        taxCode: tax.isEmpty ? 'EXEMPT' : tax,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return Container(
      width: 480,
      decoration: BoxDecoration(
        color: p.surface,
        border: BorderDirectional(
          start: BorderSide(color: p.borderDefault, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 24,
            offset: const Offset(-4, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(ProductCreateSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.only(
                      bottom: ProductCreateSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: p.borderDefault, width: 1),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          widget.isAr ? 'إضافة منتج جديد' : 'Add New Product',
                          style: ProductCreateTypography.heading(p.onSurface),
                        ),
                        _UtilityIconButton(
                          palette: p,
                          icon: Icons.close,
                          tooltip: widget.isAr ? 'إغلاق' : 'Close',
                          onPressed: widget.onClose,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: ProductCreateSpacing.lg),
                  _DrawerInputField(
                    palette: p,
                    label: widget.isAr ? 'رمز المنتج (SKU)' : 'Product SKU',
                    controller: _skuController,
                    hint: 'SKU-0000',
                    isLtrNumeric: true,
                  ),
                  const SizedBox(height: ProductCreateSpacing.md),
                  _DrawerInputField(
                    palette: p,
                    label: widget.isAr ? 'اسم المنتج' : 'Product Name',
                    controller: _nameController,
                    hint: widget.isAr
                        ? 'أدخل اسم المنتج أو الخدمة'
                        : 'Enter product or service name',
                  ),
                  const SizedBox(height: ProductCreateSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.isAr ? 'نوع الصنف' : 'Item Type',
                              style: ProductCreateTypography.label(p.onSurface),
                            ),
                            const SizedBox(height: ProductCreateSpacing.xs),
                            Container(
                              height: 38,
                              padding: const EdgeInsets.symmetric(
                                horizontal: ProductCreateSpacing.md,
                              ),
                              decoration: BoxDecoration(
                                color: p.surface,
                                borderRadius: BorderRadius.circular(
                                  ProductCreateRadii.control,
                                ),
                                border: Border.all(
                                  color: p.borderControl,
                                  width: 1,
                                ),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<ProductItemCategory>(
                                  value: _category,
                                  isExpanded: true,
                                  dropdownColor: p.surface,
                                  style: ProductCreateTypography.body(
                                    p.onSurface,
                                  ),
                                  items: [
                                    DropdownMenuItem(
                                      value: ProductItemCategory.goods,
                                      child: Text(
                                        widget.isAr ? 'مخزني' : 'Stock Item',
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: ProductItemCategory.service,
                                      child: Text(
                                        widget.isAr ? 'خدمة' : 'Service',
                                      ),
                                    ),
                                  ],
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _category = val);
                                    }
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: ProductCreateSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.isAr ? 'وحدة القياس الأساسية' : 'Base UOM',
                              style: ProductCreateTypography.label(p.onSurface),
                            ),
                            const SizedBox(height: ProductCreateSpacing.xs),
                            Container(
                              height: 38,
                              padding: const EdgeInsets.symmetric(
                                horizontal: ProductCreateSpacing.md,
                              ),
                              decoration: BoxDecoration(
                                color: p.surface,
                                borderRadius: BorderRadius.circular(
                                  ProductCreateRadii.control,
                                ),
                                border: Border.all(
                                  color: p.borderControl,
                                  width: 1,
                                ),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _selectedUomCode,
                                  isExpanded: true,
                                  dropdownColor: p.surface,
                                  style: ProductCreateTypography.numeric(
                                    p.onSurface,
                                  ),
                                  items: widget.uomOptions
                                      .map(
                                        (u) => DropdownMenuItem<String>(
                                          value: u.code,
                                          child: Text(
                                            widget.isAr ? u.labelAr : u.labelEn,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _selectedUomCode = val);
                                    }
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: ProductCreateSpacing.md),
                  InkWell(
                    onTap: () => setState(() {
                      _isSellable = !_isSellable;
                      if (!_isSellable) _taxValidationError = false;
                    }),
                    child: Row(
                      children: [
                        Checkbox(
                          value: _isSellable,
                          activeColor: p.primary,
                          onChanged: (v) => setState(() {
                            _isSellable = v ?? true;
                            if (!_isSellable) _taxValidationError = false;
                          }),
                        ),
                        Text(
                          widget.isAr ? 'قابل للبيع' : 'Is Sellable',
                          style: ProductCreateTypography.body(p.onSurface),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: ProductCreateSpacing.sm),
                  _DrawerInputField(
                    palette: p,
                    label: widget.isAr ? 'رمز الضريبة' : 'Tax Code',
                    controller: _taxCodeController,
                    hint: 'VAT-5 / VAT-0 / EXEMPT',
                    isLtrNumeric: true,
                    hasError: _taxValidationError,
                    onChanged: (_) {
                      if (_taxValidationError) {
                        setState(() => _taxValidationError = false);
                      }
                    },
                  ),
                  if (_isSellable) ...[
                    const SizedBox(height: ProductCreateSpacing.xs),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ProductCreateSpacing.md,
                        vertical: ProductCreateSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: _taxValidationError ? p.danger : p.warning,
                        borderRadius: BorderRadius.circular(
                          ProductCreateRadii.control,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _taxValidationError
                                ? Icons.error_outline
                                : Icons.warning_amber_rounded,
                            size: 15,
                            color: _taxValidationError
                                ? p.onDanger
                                : p.onWarning,
                          ),
                          const SizedBox(width: ProductCreateSpacing.xs),
                          Expanded(
                            child: Text(
                              widget.isAr
                                  ? 'مطلوب إدخال رمز الضريبة عند تفعيل خيار «قابل للبيع».'
                                  : 'Tax code is required when "Is Sellable" is enabled.',
                              style: ProductCreateTypography.caption(
                                _taxValidationError ? p.onDanger : p.onWarning,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(ProductCreateSpacing.xl),
            decoration: BoxDecoration(
              color: p.subtle.withValues(alpha: 0.5),
              border: Border(top: BorderSide(color: p.borderDefault, width: 1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _SecondaryButton(
                  palette: p,
                  label: widget.isAr ? 'إلغاء' : 'Cancel',
                  onPressed: widget.onClose,
                ),
                const SizedBox(width: ProductCreateSpacing.md),
                _PrimaryButton(
                  palette: p,
                  icon: Icons.save_outlined,
                  label: widget.isAr ? 'حفظ المنتج' : 'Save Product',
                  onPressed: _handleSubmit,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerInputField extends StatelessWidget {
  final ProductCreatePalette palette;
  final String label;
  final TextEditingController controller;
  final String? hint;
  final bool isLtrNumeric;
  final bool hasError;
  final ValueChanged<String>? onChanged;

  const _DrawerInputField({
    required this.palette,
    required this.label,
    required this.controller,
    this.hint,
    this.isLtrNumeric = false,
    this.hasError = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      controller: controller,
      onChanged: onChanged,
      style: isLtrNumeric
          ? ProductCreateTypography.numeric(palette.onSurface)
          : ProductCreateTypography.body(palette.onSurface),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: palette.surface,
        hintText: hint,
        hintStyle: ProductCreateTypography.body(palette.onSurfaceSecondary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: ProductCreateSpacing.md,
          vertical: ProductCreateSpacing.sm,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ProductCreateRadii.control),
          borderSide: BorderSide(
            color: hasError ? palette.onDanger : palette.borderControl,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ProductCreateRadii.control),
          borderSide: BorderSide(
            color: hasError ? palette.onDanger : palette.focusRing,
            width: 2,
          ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: ProductCreateTypography.label(palette.onSurface)),
        const SizedBox(height: ProductCreateSpacing.xs),
        isLtrNumeric
            ? Directionality(textDirection: TextDirection.ltr, child: field)
            : field,
      ],
    );
  }
}

class _PrimaryButton extends StatefulWidget {
  final ProductCreatePalette palette;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _PrimaryButton({
    required this.palette,
    required this.icon,
    required this.label,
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
    return FocusableActionDetector(
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      mouseCursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 120),
          opacity: _hovered ? 0.9 : 1.0,
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(
              horizontal: ProductCreateSpacing.lg,
              vertical: ProductCreateSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: p.primary,
              borderRadius: BorderRadius.circular(ProductCreateRadii.control),
              border: Border.all(
                color: _focused ? p.focusRing : p.primary,
                width: _focused ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(widget.icon, size: 18, color: p.onPrimary),
                const SizedBox(width: ProductCreateSpacing.sm),
                Text(
                  widget.label,
                  style: ProductCreateTypography.label(p.onPrimary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SecondaryButton extends StatefulWidget {
  final ProductCreatePalette palette;
  final String label;
  final VoidCallback onPressed;

  const _SecondaryButton({
    required this.palette,
    required this.label,
    required this.onPressed,
  });

  @override
  State<_SecondaryButton> createState() => _SecondaryButtonState();
}

class _SecondaryButtonState extends State<_SecondaryButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(
            horizontal: ProductCreateSpacing.lg,
            vertical: ProductCreateSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: _hovered ? p.subtle : p.surface,
            borderRadius: BorderRadius.circular(ProductCreateRadii.control),
            border: Border.all(color: p.borderControl, width: 1),
          ),
          child: Text(
            widget.label,
            style: ProductCreateTypography.label(p.onSurface),
          ),
        ),
      ),
    );
  }
}
