import 'dart:async';
import 'package:flutter/material.dart';

// ============================================================================
// 1. DESIGN SYSTEM TOKENS (WCAG 2.2 AA — Light & Dark Modes)
//    Note: Per DESIGN.md, this system uses flat neutral surfaces and 1px
//    borders with zero decorative gradients.
// ============================================================================

class PricingPalette {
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
  final Color danger;
  final Color onDanger;

  const PricingPalette({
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
    required this.danger,
    required this.onDanger,
  });

  static const PricingPalette light = PricingPalette(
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
    danger: Color(0xFFFFEBE9),
    onDanger: Color(0xFFA40E26),
  );

  static const PricingPalette dark = PricingPalette(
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
    danger: Color(0xFF331418),
    onDanger: Color(0xFFFF7B72),
  );
}

class PricingSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class PricingRadii {
  static const double control = 6;
  static const double card = 6;
  static const double pill = 9999;
}

class PricingTypography {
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

enum PricingLanguage { ar, en }

class PricingScopeModel {
  final String tenantId;
  final String companyId;
  final String userNameAr;
  final String userNameEn;
  final String userInitial;

  const PricingScopeModel({
    required this.tenantId,
    required this.companyId,
    required this.userNameAr,
    required this.userNameEn,
    required this.userInitial,
  });
}

class PricingNavItemModel {
  final String id;
  final String labelAr;
  final String labelEn;
  final IconData icon;
  final bool isLocked;

  const PricingNavItemModel({
    required this.id,
    required this.labelAr,
    required this.labelEn,
    required this.icon,
    this.isLocked = false,
  });
}

class CurrencyOptionModel {
  final String code;
  final String labelAr;
  final String labelEn;

  const CurrencyOptionModel({
    required this.code,
    required this.labelAr,
    required this.labelEn,
  });
}

class PricingLineItemModel {
  final String id;
  final String sku;
  final String nameAr;
  final String nameEn;
  final double quantity;
  final double unitPrice;
  final double lineDiscount;
  final double taxRate;

  const PricingLineItemModel({
    required this.id,
    required this.sku,
    required this.nameAr,
    required this.nameEn,
    required this.quantity,
    required this.unitPrice,
    required this.lineDiscount,
    this.taxRate = 0.05,
  });

  double get netAmount {
    final gross = quantity * unitPrice;
    final net = gross - lineDiscount;
    return net < 0 ? 0 : net;
  }

  double get taxAmount => netAmount * taxRate;

  double get lineTotal => netAmount + taxAmount;

  PricingLineItemModel copyWith({
    double? quantity,
    double? unitPrice,
    double? lineDiscount,
  }) {
    return PricingLineItemModel(
      id: id,
      sku: sku,
      nameAr: nameAr,
      nameEn: nameEn,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      lineDiscount: lineDiscount ?? this.lineDiscount,
      taxRate: taxRate,
    );
  }
}

class PricingSummaryModel {
  final double subtotal;
  final double lineDiscounts;
  final double documentDiscount;
  final double totalTax;
  final double grandTotal;
  final bool requiresManagerApproval;

  const PricingSummaryModel({
    required this.subtotal,
    required this.lineDiscounts,
    required this.documentDiscount,
    required this.totalTax,
    required this.grandTotal,
    required this.requiresManagerApproval,
  });

  factory PricingSummaryModel.compute({
    required List<PricingLineItemModel> lines,
    required double documentDiscountPercent,
    double approvalThresholdPercent = 5.0,
  }) {
    double subtotal = 0;
    double lineDiscounts = 0;
    double totalTaxBeforeDocDiscount = 0;

    for (final line in lines) {
      subtotal += line.quantity * line.unitPrice;
      lineDiscounts += line.lineDiscount;
      totalTaxBeforeDocDiscount += line.taxAmount;
    }

    final docDiscount = subtotal * (documentDiscountPercent / 100.0);
    final discountRatio = subtotal > 0 ? (docDiscount / subtotal) : 0.0;
    final adjustedTax = totalTaxBeforeDocDiscount * (1 - discountRatio);
    final grandTotal = subtotal - lineDiscounts - docDiscount + adjustedTax;

    final effectiveDiscountPercent = subtotal > 0
        ? ((lineDiscounts + docDiscount) / subtotal) * 100.0
        : 0.0;

    return PricingSummaryModel(
      subtotal: subtotal,
      lineDiscounts: lineDiscounts,
      documentDiscount: docDiscount,
      totalTax: adjustedTax < 0 ? 0 : adjustedTax,
      grandTotal: grandTotal < 0 ? 0 : grandTotal,
      requiresManagerApproval:
          effectiveDiscountPercent >= approvalThresholdPercent,
    );
  }
}

class PricingSimulatorData {
  final PricingScopeModel scope;
  final List<PricingNavItemModel> readyNavItems;
  final List<PricingNavItemModel> lockedNavItems;
  final List<CurrencyOptionModel> currencies;
  final String initialCurrencyCode;
  final double initialDocumentDiscountPercent;
  final List<PricingLineItemModel> initialLines;
  final double approvalThresholdPercent;

  const PricingSimulatorData({
    required this.scope,
    required this.readyNavItems,
    required this.lockedNavItems,
    required this.currencies,
    required this.initialCurrencyCode,
    required this.initialDocumentDiscountPercent,
    required this.initialLines,
    this.approvalThresholdPercent = 5.0,
  });

  factory PricingSimulatorData.sample() {
    return const PricingSimulatorData(
      scope: PricingScopeModel(
        tenantId: 'tenant-01',
        companyId: 'comp-ye-01',
        userNameAr: 'مدير المبيعات',
        userNameEn: 'Sales Manager',
        userInitial: 'م',
      ),
      readyNavItems: [
        PricingNavItemModel(
          id: 'reports',
          labelAr: 'التقارير والعمليات',
          labelEn: 'Reports & Operations',
          icon: Icons.bar_chart_outlined,
        ),
        PricingNavItemModel(
          id: 'catalog',
          labelAr: 'كتالوج المنتجات',
          labelEn: 'Product Catalog',
          icon: Icons.inventory_2_outlined,
        ),
        PricingNavItemModel(
          id: 'pricing',
          labelAr: 'محاكي التسعير',
          labelEn: 'Pricing Simulator',
          icon: Icons.calculate_outlined,
        ),
      ],
      lockedNavItems: [
        PricingNavItemModel(
          id: 'customers',
          labelAr: 'العملاء',
          labelEn: 'Customers',
          icon: Icons.group_outlined,
          isLocked: true,
        ),
        PricingNavItemModel(
          id: 'quotations',
          labelAr: 'عروض الأسعار',
          labelEn: 'Quotations',
          icon: Icons.request_quote_outlined,
          isLocked: true,
        ),
        PricingNavItemModel(
          id: 'orders',
          labelAr: 'أوامر البيع',
          labelEn: 'Sales Orders',
          icon: Icons.shopping_cart_outlined,
          isLocked: true,
        ),
        PricingNavItemModel(
          id: 'deliveries',
          labelAr: 'التسليمات',
          labelEn: 'Deliveries',
          icon: Icons.local_shipping_outlined,
          isLocked: true,
        ),
        PricingNavItemModel(
          id: 'invoices',
          labelAr: 'الفواتير',
          labelEn: 'Invoices',
          icon: Icons.receipt_long_outlined,
          isLocked: true,
        ),
        PricingNavItemModel(
          id: 'payments',
          labelAr: 'المدفوعات',
          labelEn: 'Payments',
          icon: Icons.payments_outlined,
          isLocked: true,
        ),
        PricingNavItemModel(
          id: 'returns',
          labelAr: 'المرتجعات',
          labelEn: 'Sales Returns',
          icon: Icons.assignment_return_outlined,
          isLocked: true,
        ),
      ],
      currencies: [
        CurrencyOptionModel(
          code: 'YER',
          labelAr: 'YER — ريال يمني',
          labelEn: 'YER — Yemeni Rial',
        ),
        CurrencyOptionModel(
          code: 'SAR',
          labelAr: 'SAR — ريال سعودي',
          labelEn: 'SAR — Saudi Riyal',
        ),
      ],
      initialCurrencyCode: 'YER',
      initialDocumentDiscountPercent: 2.00,
      approvalThresholdPercent: 5.0,
      initialLines: [
        PricingLineItemModel(
          id: 'line-1',
          sku: 'SKU-1042',
          nameAr: 'وحدة تحكم صناعية قياسية',
          nameEn: 'Standard Industrial Control Unit',
          quantity: 2,
          unitPrice: 45000.000,
          lineDiscount: 3000.000,
          taxRate: 0.05,
        ),
        PricingLineItemModel(
          id: 'line-2',
          sku: 'SRV-2010',
          nameAr: 'خدمة التركيب والمعايرة الميدانية',
          nameEn: 'Field Installation & Calibration Service',
          quantity: 2,
          unitPrice: 12500.000,
          lineDiscount: 1000.000,
          taxRate: 0.05,
        ),
        PricingLineItemModel(
          id: 'line-3',
          sku: 'SKU-1120',
          nameAr: 'صمام تحكم هيدروليكي ثنائي',
          nameEn: 'Dual Hydraulic Control Valve',
          quantity: 1,
          unitPrice: 10000.000,
          lineDiscount: 1000.000,
          taxRate: 0.05,
        ),
      ],
    );
  }
}

// ============================================================================
// 3. FORMATTING HELPERS
// ============================================================================

String formatDecimal3(double value) {
  final isNegative = value < 0;
  final fixed = value.abs().toStringAsFixed(3);
  final parts = fixed.split('.');
  final intPart = parts[0];
  final decPart = parts[1];
  final buffer = StringBuffer();
  for (int i = 0; i < intPart.length; i++) {
    final reverseIndex = intPart.length - i;
    buffer.write(intPart[i]);
    if (reverseIndex > 1 && reverseIndex % 3 == 1) {
      buffer.write(',');
    }
  }
  return '${isNegative ? '-' : ''}${buffer.toString()}.$decPart';
}

String formatQuantity(double value) {
  if (value == value.roundToDouble()) {
    return value.toInt().toString();
  }
  return value.toStringAsFixed(2);
}

// ============================================================================
// 4. MAIN STATEFUL SCREEN
// ============================================================================

class PricingSimulatorScreen extends StatefulWidget {
  final PricingSimulatorData data;
  final ValueChanged<String>? onNavigate;

  const PricingSimulatorScreen({
    super.key,
    required this.data,
    this.onNavigate,
  });

  @override
  State<PricingSimulatorScreen> createState() => _PricingSimulatorScreenState();
}

class _PricingSimulatorScreenState extends State<PricingSimulatorScreen> {
  bool _isDarkMode = false;
  PricingLanguage _language = PricingLanguage.ar;
  bool _isSidebarOpen = true;
  String _activeNavId = 'pricing';
  late String _currencyCode;
  late double _documentDiscountPercent;
  late List<PricingLineItemModel> _lines;
  late PricingSummaryModel _summary;
  bool _isCalculating = false;
  int _nextLineCounter = 4;

  late final TextEditingController _docDiscountController;

  @override
  void initState() {
    super.initState();
    _currencyCode = widget.data.initialCurrencyCode;
    _documentDiscountPercent = widget.data.initialDocumentDiscountPercent;
    _lines = List<PricingLineItemModel>.from(widget.data.initialLines);
    _docDiscountController = TextEditingController(
      text: _documentDiscountPercent.toStringAsFixed(2),
    );
    _summary = _computeSummary();
  }

  @override
  void dispose() {
    _docDiscountController.dispose();
    super.dispose();
  }

  PricingPalette get _palette =>
      _isDarkMode ? PricingPalette.dark : PricingPalette.light;

  bool get _isAr => _language == PricingLanguage.ar;

  PricingSummaryModel _computeSummary() {
    return PricingSummaryModel.compute(
      lines: _lines,
      documentDiscountPercent: _documentDiscountPercent,
      approvalThresholdPercent: widget.data.approvalThresholdPercent,
    );
  }

  void _resetAll() {
    setState(() {
      _currencyCode = widget.data.initialCurrencyCode;
      _documentDiscountPercent = widget.data.initialDocumentDiscountPercent;
      _docDiscountController.text = _documentDiscountPercent.toStringAsFixed(2);
      _lines = List<PricingLineItemModel>.from(widget.data.initialLines);
      _summary = _computeSummary();
    });
  }

  void _addLine() {
    setState(() {
      _lines.add(
        PricingLineItemModel(
          id: 'line-${_nextLineCounter++}',
          sku: 'SKU-1088',
          nameAr: 'حساس ضغط رقمي عالي الدقة',
          nameEn: 'High-Precision Digital Pressure Sensor',
          quantity: 1,
          unitPrice: 8500.000,
          lineDiscount: 0.000,
          taxRate: 0.05,
        ),
      );
      _summary = _computeSummary();
    });
  }

  void _removeLine(String id) {
    setState(() {
      _lines.removeWhere((line) => line.id == id);
      _summary = _computeSummary();
    });
  }

  void _updateLine(String id, PricingLineItemModel updated) {
    setState(() {
      final index = _lines.indexWhere((line) => line.id == id);
      if (index != -1) {
        _lines[index] = updated;
        _summary = _computeSummary();
      }
    });
  }

  Future<void> _recalculatePrice() async {
    if (_isCalculating) return;
    setState(() => _isCalculating = true);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    setState(() {
      _summary = _computeSummary();
      _isCalculating = false;
    });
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
            PricingTopUtilityBar(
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
                        PricingNavigationSidebar(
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
                          padding: const EdgeInsets.all(PricingSpacing.xl),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1440),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  PricingPageHeader(
                                    palette: palette,
                                    isAr: _isAr,
                                    onReset: _resetAll,
                                  ),
                                  const SizedBox(height: PricingSpacing.lg),
                                  _buildMainGrid(
                                    palette: palette,
                                    isDesktop: isDesktop,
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

  Widget _buildMainGrid({
    required PricingPalette palette,
    required bool isDesktop,
  }) {
    final leftRegion = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PricingContextBar(
          palette: palette,
          isAr: _isAr,
          currencies: widget.data.currencies,
          selectedCurrencyCode: _currencyCode,
          docDiscountController: _docDiscountController,
          onCurrencyChanged: (code) {
            setState(() => _currencyCode = code);
          },
          onDocDiscountChanged: (value) {
            final parsed =
                double.tryParse(value.replaceAll(',', '').trim()) ?? 0.0;
            setState(() {
              _documentDiscountPercent = parsed.clamp(0.0, 100.0);
              _summary = _computeSummary();
            });
          },
        ),
        const SizedBox(height: PricingSpacing.lg),
        PricingLinesTable(
          palette: palette,
          isAr: _isAr,
          lines: _lines,
          onUpdateLine: _updateLine,
          onDeleteLine: _removeLine,
        ),
        const SizedBox(height: PricingSpacing.md),
        PricingActionBar(
          palette: palette,
          isAr: _isAr,
          isCalculating: _isCalculating,
          onAddLine: _addLine,
          onCalculatePrice: _recalculatePrice,
        ),
      ],
    );

    final summaryCard = PricingSummaryCard(
      palette: palette,
      isAr: _isAr,
      currencyCode: _currencyCode,
      summary: _summary,
    );

    if (!isDesktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          leftRegion,
          const SizedBox(height: PricingSpacing.lg),
          summaryCard,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 8, child: leftRegion),
        const SizedBox(width: PricingSpacing.lg),
        Expanded(flex: 4, child: summaryCard),
      ],
    );
  }
}

// ============================================================================
// 5. REUSABLE WIDGETS (With Stateful Hover, Focus, Pressed & Variant Styles)
// ============================================================================

class PricingTopUtilityBar extends StatelessWidget {
  final PricingPalette palette;
  final bool isAr;
  final bool isDarkMode;
  final PricingScopeModel scope;
  final VoidCallback onToggleSidebar;
  final ValueChanged<PricingLanguage> onSelectLanguage;
  final VoidCallback onToggleTheme;

  const PricingTopUtilityBar({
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
      padding: const EdgeInsets.symmetric(horizontal: PricingSpacing.lg),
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
          const SizedBox(width: PricingSpacing.md),
          Flexible(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    isAr
                        ? 'نظام المبيعات والتدفق النقدي'
                        : 'Sales & Cashflow System',
                    style: PricingTypography.heading(palette.onSurface),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: PricingSpacing.md),
                _ScopePillBadge(palette: palette, isAr: isAr, scope: scope),
              ],
            ),
          ),
          const SizedBox(width: PricingSpacing.md),
          _LanguageSwitcherPill(
            palette: palette,
            isAr: isAr,
            onSelectLanguage: onSelectLanguage,
          ),
          const SizedBox(width: PricingSpacing.md),
          _UtilityIconButton(
            palette: palette,
            icon: isDarkMode
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
            tooltip: isAr ? 'تبديل المظهر الفاتح والداكن' : 'Toggle Theme',
            onPressed: onToggleTheme,
          ),
          const SizedBox(width: PricingSpacing.md),
          _UserAvatarChip(palette: palette, isAr: isAr, scope: scope),
        ],
      ),
    );
  }
}

class _UtilityIconButton extends StatefulWidget {
  final PricingPalette palette;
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
              borderRadius: BorderRadius.circular(PricingRadii.control),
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
  final PricingPalette palette;
  final bool isAr;
  final PricingScopeModel scope;

  const _ScopePillBadge({
    required this.palette,
    required this.isAr,
    required this.scope,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: PricingSpacing.md,
        vertical: PricingSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(PricingRadii.pill),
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
          const SizedBox(width: PricingSpacing.xs),
          Text(
            isAr ? 'المستأجر: ' : 'Tenant: ',
            style: PricingTypography.caption(palette.onSurfaceSecondary),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              scope.tenantId,
              style: PricingTypography.caption(
                palette.onSurface,
                numeric: true,
              ),
            ),
          ),
          Text(
            isAr ? ' · الشركة: ' : ' · Company: ',
            style: PricingTypography.caption(palette.onSurfaceSecondary),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              scope.companyId,
              style: PricingTypography.caption(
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
  final PricingPalette palette;
  final bool isAr;
  final ValueChanged<PricingLanguage> onSelectLanguage;

  const _LanguageSwitcherPill({
    required this.palette,
    required this.isAr,
    required this.onSelectLanguage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(PricingSpacing.xs),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(PricingRadii.pill),
        border: Border.all(color: palette.borderControl, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LanguagePillOption(
            palette: palette,
            label: 'العربية',
            isSelected: isAr,
            onTap: () => onSelectLanguage(PricingLanguage.ar),
          ),
          _LanguagePillOption(
            palette: palette,
            label: 'English',
            isSelected: !isAr,
            onTap: () => onSelectLanguage(PricingLanguage.en),
          ),
        ],
      ),
    );
  }
}

class _LanguagePillOption extends StatefulWidget {
  final PricingPalette palette;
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
            horizontal: PricingSpacing.md,
            vertical: PricingSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: widget.isSelected ? p.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(PricingRadii.pill),
            border: widget.isSelected
                ? Border.all(color: p.borderDefault, width: 1)
                : Border.all(color: Colors.transparent, width: 1),
          ),
          child: Text(
            widget.label,
            style: PricingTypography.label(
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
  final PricingPalette palette;
  final bool isAr;
  final PricingScopeModel scope;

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
        padding: const EdgeInsets.symmetric(horizontal: PricingSpacing.sm),
        decoration: BoxDecoration(
          color: _hovered ? p.subtle : p.surface,
          borderRadius: BorderRadius.circular(PricingRadii.control),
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
                borderRadius: BorderRadius.circular(PricingRadii.pill),
              ),
              child: Text(
                widget.scope.userInitial,
                style: PricingTypography.caption(p.onInfo),
              ),
            ),
            const SizedBox(width: PricingSpacing.sm),
            Text(
              widget.isAr ? widget.scope.userNameAr : widget.scope.userNameEn,
              style: PricingTypography.label(p.onSurface),
            ),
            const SizedBox(width: PricingSpacing.xs),
            Icon(Icons.expand_more, size: 16, color: p.onSurfaceSecondary),
          ],
        ),
      ),
    );
  }
}

class PricingNavigationSidebar extends StatelessWidget {
  final PricingPalette palette;
  final bool isAr;
  final List<PricingNavItemModel> readyItems;
  final List<PricingNavItemModel> lockedItems;
  final String activeNavId;
  final ValueChanged<String> onSelectNav;

  const PricingNavigationSidebar({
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
      padding: const EdgeInsets.all(PricingSpacing.md),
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
              horizontal: PricingSpacing.md,
              vertical: PricingSpacing.xs,
            ),
            child: Text(
              isAr ? 'النطاق التشغيلي الجاهز' : 'Ready Operational Scope',
              style: PricingTypography.caption(palette.onSurfaceSecondary),
            ),
          ),
          const SizedBox(height: PricingSpacing.xs),
          for (final item in readyItems) ...[
            _SidebarNavTile(
              palette: palette,
              isAr: isAr,
              item: item,
              isActive: item.id == activeNavId,
              onTap: () => onSelectNav(item.id),
            ),
            const SizedBox(height: PricingSpacing.xs),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(vertical: PricingSpacing.md),
            child: Divider(
              height: 1,
              thickness: 1,
              color: palette.borderDefault,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: PricingSpacing.md,
              vertical: PricingSpacing.xs,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    isAr
                        ? 'العمليات التجارية (قيد التجهيز)'
                        : 'Commercial Ops (In Progress)',
                    style: PricingTypography.caption(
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
          const SizedBox(height: PricingSpacing.xs),
          for (final item in lockedItems) ...[
            _SidebarNavTile(
              palette: palette,
              isAr: isAr,
              item: item,
              isActive: false,
              onTap: null,
            ),
            const SizedBox(height: PricingSpacing.xs),
          ],
        ],
      ),
    );
  }
}

class _SidebarNavTile extends StatefulWidget {
  final PricingPalette palette;
  final bool isAr;
  final PricingNavItemModel item;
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
            horizontal: PricingSpacing.md,
            vertical: locked ? PricingSpacing.xs : PricingSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(PricingRadii.control),
            border: border,
          ),
          child: Row(
            children: [
              Icon(widget.item.icon, size: locked ? 16 : 18, color: iconColor),
              const SizedBox(width: PricingSpacing.md),
              Expanded(
                child: Text(
                  widget.isAr ? widget.item.labelAr : widget.item.labelEn,
                  style: PricingTypography.label(textColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PricingPageHeader extends StatelessWidget {
  final PricingPalette palette;
  final bool isAr;
  final VoidCallback onReset;

  const PricingPageHeader({
    super.key,
    required this.palette,
    required this.isAr,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: PricingSpacing.md,
      runSpacing: PricingSpacing.md,
      children: [
        Text(
          isAr ? 'محاكي التسعير' : 'Pricing Simulator',
          style: PricingTypography.display(palette.onSurface),
        ),
        _SecondaryButton(
          palette: palette,
          icon: Icons.restart_alt,
          label: isAr ? 'إعادة ضبط' : 'Reset',
          onPressed: onReset,
        ),
      ],
    );
  }
}

class PricingContextBar extends StatelessWidget {
  final PricingPalette palette;
  final bool isAr;
  final List<CurrencyOptionModel> currencies;
  final String selectedCurrencyCode;
  final TextEditingController docDiscountController;
  final ValueChanged<String> onCurrencyChanged;
  final ValueChanged<String> onDocDiscountChanged;

  const PricingContextBar({
    super.key,
    required this.palette,
    required this.isAr,
    required this.currencies,
    required this.selectedCurrencyCode,
    required this.docDiscountController,
    required this.onCurrencyChanged,
    required this.onDocDiscountChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(PricingSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(PricingRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Wrap(
        spacing: PricingSpacing.lg,
        runSpacing: PricingSpacing.md,
        crossAxisAlignment: WrapCrossAlignment.end,
        children: [
          SizedBox(
            width: 210,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAr ? 'العملة' : 'Currency',
                  style: PricingTypography.label(palette.onSurface),
                ),
                const SizedBox(height: PricingSpacing.xs),
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(
                    horizontal: PricingSpacing.md,
                  ),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(PricingRadii.control),
                    border: Border.all(color: palette.borderControl, width: 1),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedCurrencyCode,
                      isExpanded: true,
                      dropdownColor: palette.surface,
                      style: PricingTypography.numeric(palette.onSurface),
                      icon: Icon(
                        Icons.expand_more,
                        size: 18,
                        color: palette.onSurfaceSecondary,
                      ),
                      items: currencies
                          .map(
                            (c) => DropdownMenuItem<String>(
                              value: c.code,
                              child: Text(isAr ? c.labelAr : c.labelEn),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) onCurrencyChanged(val);
                      },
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
                  isAr ? 'خصم المستند (%)' : 'Document Discount (%)',
                  style: PricingTypography.label(palette.onSurface),
                ),
                const SizedBox(height: PricingSpacing.xs),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: TextField(
                    controller: docDiscountController,
                    onChanged: onDocDiscountChanged,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: PricingTypography.numeric(palette.onSurface),
                    decoration: InputDecoration(
                      isDense: true,
                      filled: true,
                      fillColor: palette.surface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: PricingSpacing.md,
                        vertical: PricingSpacing.sm,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          PricingRadii.control,
                        ),
                        borderSide: BorderSide(
                          color: palette.borderControl,
                          width: 1,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          PricingRadii.control,
                        ),
                        borderSide: BorderSide(
                          color: palette.focusRing,
                          width: 2,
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
    );
  }
}

class PricingLinesTable extends StatelessWidget {
  final PricingPalette palette;
  final bool isAr;
  final List<PricingLineItemModel> lines;
  final void Function(String id, PricingLineItemModel updated) onUpdateLine;
  final ValueChanged<String> onDeleteLine;

  const PricingLinesTable({
    super.key,
    required this.palette,
    required this.isAr,
    required this.lines,
    required this.onUpdateLine,
    required this.onDeleteLine,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(PricingRadii.card),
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
                    if (lines.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(PricingSpacing.xl),
                        child: Center(
                          child: Text(
                            isAr
                                ? 'لا توجد سطور تسعير. اضغط "إضافة سطر" للبدء.'
                                : 'No pricing lines. Click "Add Line" to start.',
                            style: PricingTypography.body(
                              palette.onSurfaceSecondary,
                            ),
                          ),
                        ),
                      )
                    else
                      for (int i = 0; i < lines.length; i++)
                        _PricingLineRow(
                          key: ValueKey(lines[i].id),
                          palette: palette,
                          isAr: isAr,
                          line: lines[i],
                          isStriped: i.isOdd,
                          isLast: i == lines.length - 1,
                          onUpdate: (updated) =>
                              onUpdateLine(lines[i].id, updated),
                          onDelete: () => onDeleteLine(lines[i].id),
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
            width: 210,
            label: isAr ? 'الصنف' : 'Item',
            alignEnd: false,
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 88,
            label: isAr ? 'الكمية' : 'Qty',
            alignEnd: false,
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 120,
            label: isAr ? 'سعر الوحدة' : 'Unit Price',
            alignEnd: true,
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 110,
            label: isAr ? 'خصم السطر' : 'Line Disc.',
            alignEnd: true,
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 100,
            label: isAr ? 'الضريبة' : 'Tax',
            alignEnd: true,
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 115,
            label: isAr ? 'إجمالي السطر' : 'Line Total',
            alignEnd: true,
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 52,
            label: '',
            alignEnd: false,
            hasEndBorder: false,
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final PricingPalette palette;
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
        horizontal: PricingSpacing.md,
        vertical: PricingSpacing.sm,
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
      child: Text(label, style: PricingTypography.label(palette.onSurface)),
    );
  }
}

class _PricingLineRow extends StatefulWidget {
  final PricingPalette palette;
  final bool isAr;
  final PricingLineItemModel line;
  final bool isStriped;
  final bool isLast;
  final ValueChanged<PricingLineItemModel> onUpdate;
  final VoidCallback onDelete;

  const _PricingLineRow({
    super.key,
    required this.palette,
    required this.isAr,
    required this.line,
    required this.isStriped,
    required this.isLast,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<_PricingLineRow> createState() => _PricingLineRowState();
}

class _PricingLineRowState extends State<_PricingLineRow> {
  late TextEditingController _qtyController;
  late TextEditingController _priceController;
  late TextEditingController _discountController;

  @override
  void initState() {
    super.initState();
    _qtyController = TextEditingController(
      text: formatQuantity(widget.line.quantity),
    );
    _priceController = TextEditingController(
      text: formatDecimal3(widget.line.unitPrice),
    );
    _discountController = TextEditingController(
      text: formatDecimal3(widget.line.lineDiscount),
    );
  }

  @override
  void didUpdateWidget(covariant _PricingLineRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.line.quantity != widget.line.quantity) {
      final formatted = formatQuantity(widget.line.quantity);
      if (_qtyController.text != formatted) {
        _qtyController.text = formatted;
      }
    }
    if (oldWidget.line.unitPrice != widget.line.unitPrice) {
      final formatted = formatDecimal3(widget.line.unitPrice);
      if (_priceController.text != formatted) {
        _priceController.text = formatted;
      }
    }
    if (oldWidget.line.lineDiscount != widget.line.lineDiscount) {
      final formatted = formatDecimal3(widget.line.lineDiscount);
      if (_discountController.text != formatted) {
        _discountController.text = formatted;
      }
    }
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _priceController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  double _parseNum(String raw) {
    return double.tryParse(raw.replaceAll(',', '').trim()) ?? 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final bgColor = widget.isStriped
        ? p.subtle.withValues(alpha: 0.4)
        : p.surface;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        border: widget.isLast
            ? null
            : Border(bottom: BorderSide(color: p.borderDefault, width: 1)),
      ),
      child: Row(
        children: [
          _TableCell(
            palette: p,
            width: 210,
            hasEndBorder: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    widget.line.sku,
                    style: PricingTypography.numeric(p.onSurfaceSecondary),
                  ),
                ),
                Text(
                  widget.isAr ? widget.line.nameAr : widget.line.nameEn,
                  style: PricingTypography.body(p.onSurface),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          _TableCell(
            palette: p,
            width: 88,
            hasEndBorder: true,
            padding: const EdgeInsets.all(PricingSpacing.sm),
            child: _InlineNumericField(
              palette: p,
              controller: _qtyController,
              alignEnd: false,
              onChanged: (val) {
                widget.onUpdate(widget.line.copyWith(quantity: _parseNum(val)));
              },
            ),
          ),
          _TableCell(
            palette: p,
            width: 120,
            hasEndBorder: true,
            padding: const EdgeInsets.symmetric(
              horizontal: PricingSpacing.xs,
              vertical: PricingSpacing.sm,
            ),
            child: _InlineNumericField(
              palette: p,
              controller: _priceController,
              alignEnd: true,
              onChanged: (val) {
                widget.onUpdate(
                  widget.line.copyWith(unitPrice: _parseNum(val)),
                );
              },
            ),
          ),
          _TableCell(
            palette: p,
            width: 110,
            hasEndBorder: true,
            padding: const EdgeInsets.symmetric(
              horizontal: PricingSpacing.xs,
              vertical: PricingSpacing.sm,
            ),
            child: _InlineNumericField(
              palette: p,
              controller: _discountController,
              alignEnd: true,
              onChanged: (val) {
                widget.onUpdate(
                  widget.line.copyWith(lineDiscount: _parseNum(val)),
                );
              },
            ),
          ),
          _TableCell(
            palette: p,
            width: 100,
            hasEndBorder: true,
            alignment: AlignmentDirectional.centerEnd,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                formatDecimal3(widget.line.taxAmount),
                style: PricingTypography.numeric(p.onSurfaceSecondary),
              ),
            ),
          ),
          _TableCell(
            palette: p,
            width: 115,
            hasEndBorder: true,
            alignment: AlignmentDirectional.centerEnd,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                formatDecimal3(widget.line.lineTotal),
                style: PricingTypography.numeric(
                  p.onSurface,
                  weight: FontWeight.w600,
                ),
              ),
            ),
          ),
          _TableCell(
            palette: p,
            width: 52,
            hasEndBorder: false,
            alignment: Alignment.center,
            padding: const EdgeInsets.all(PricingSpacing.xs),
            child: _DeleteLineButton(
              palette: p,
              tooltip: widget.isAr
                  ? 'حذف السطر ${widget.line.sku}'
                  : 'Delete line ${widget.line.sku}',
              onPressed: widget.onDelete,
            ),
          ),
        ],
      ),
    );
  }
}

class _TableCell extends StatelessWidget {
  final PricingPalette palette;
  final double width;
  final bool hasEndBorder;
  final AlignmentGeometry alignment;
  final EdgeInsetsGeometry padding;
  final Widget child;

  const _TableCell({
    required this.palette,
    required this.width,
    required this.hasEndBorder,
    this.alignment = AlignmentDirectional.centerStart,
    this.padding = const EdgeInsets.symmetric(
      horizontal: PricingSpacing.md,
      vertical: PricingSpacing.sm,
    ),
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: padding,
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

class _InlineNumericField extends StatelessWidget {
  final PricingPalette palette;
  final TextEditingController controller;
  final bool alignEnd;
  final ValueChanged<String> onChanged;

  const _InlineNumericField({
    required this.palette,
    required this.controller,
    required this.alignEnd,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textAlign: alignEnd ? TextAlign.end : TextAlign.start,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: PricingTypography.numeric(palette.onSurface),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: palette.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: PricingSpacing.sm,
            vertical: 6,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(PricingRadii.control),
            borderSide: BorderSide(color: palette.borderControl, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(PricingRadii.control),
            borderSide: BorderSide(color: palette.focusRing, width: 2),
          ),
        ),
      ),
    );
  }
}

class _DeleteLineButton extends StatefulWidget {
  final PricingPalette palette;
  final String tooltip;
  final VoidCallback onPressed;

  const _DeleteLineButton({
    required this.palette,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  State<_DeleteLineButton> createState() => _DeleteLineButtonState();
}

class _DeleteLineButtonState extends State<_DeleteLineButton> {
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
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: _hovered ? p.danger : Colors.transparent,
              borderRadius: BorderRadius.circular(PricingRadii.control),
              border: _focused
                  ? Border.all(color: p.focusRing, width: 2)
                  : null,
            ),
            child: Icon(
              Icons.delete_outline,
              size: 18,
              color: _hovered ? p.onDanger : p.onSurfaceSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class PricingActionBar extends StatelessWidget {
  final PricingPalette palette;
  final bool isAr;
  final bool isCalculating;
  final VoidCallback onAddLine;
  final VoidCallback onCalculatePrice;

  const PricingActionBar({
    super.key,
    required this.palette,
    required this.isAr,
    required this.isCalculating,
    required this.onAddLine,
    required this.onCalculatePrice,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: PricingSpacing.md,
      runSpacing: PricingSpacing.md,
      children: [
        _SecondaryButton(
          palette: palette,
          icon: Icons.add,
          label: isAr ? 'إضافة سطر' : 'Add Line',
          onPressed: onAddLine,
        ),
        _PrimaryCalculateButton(
          palette: palette,
          label: isAr ? 'احتساب السعر' : 'Calculate Price',
          isLoading: isCalculating,
          onPressed: onCalculatePrice,
        ),
      ],
    );
  }
}

class _SecondaryButton extends StatefulWidget {
  final PricingPalette palette;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _SecondaryButton({
    required this.palette,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  State<_SecondaryButton> createState() => _SecondaryButtonState();
}

class _SecondaryButtonState extends State<_SecondaryButton> {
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
            horizontal: PricingSpacing.lg,
            vertical: PricingSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: _hovered ? p.subtle : p.surface,
            borderRadius: BorderRadius.circular(PricingRadii.control),
            border: Border.all(
              color: _focused ? p.focusRing : p.borderControl,
              width: _focused ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 18, color: p.onSurface),
              const SizedBox(width: PricingSpacing.sm),
              Text(widget.label, style: PricingTypography.label(p.onSurface)),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrimaryCalculateButton extends StatefulWidget {
  final PricingPalette palette;
  final String label;
  final bool isLoading;
  final VoidCallback onPressed;

  const _PrimaryCalculateButton({
    required this.palette,
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  State<_PrimaryCalculateButton> createState() =>
      _PrimaryCalculateButtonState();
}

class _PrimaryCalculateButtonState extends State<_PrimaryCalculateButton> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    double opacity = 1.0;
    if (widget.isLoading) {
      opacity = 0.75;
    } else if (_pressed) {
      opacity = 0.85;
    } else if (_hovered) {
      opacity = 0.90;
    }

    return FocusableActionDetector(
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      mouseCursor: widget.isLoading
          ? SystemMouseCursors.progress
          : SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: widget.isLoading
            ? null
            : (_) => setState(() => _pressed = true),
        onTapUp: widget.isLoading
            ? null
            : (_) => setState(() => _pressed = false),
        onTapCancel: widget.isLoading
            ? null
            : () => setState(() => _pressed = false),
        onTap: widget.isLoading ? null : widget.onPressed,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 120),
          opacity: opacity,
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(
              horizontal: PricingSpacing.xl,
              vertical: PricingSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: p.primary,
              borderRadius: BorderRadius.circular(PricingRadii.control),
              border: Border.all(
                color: _focused ? p.focusRing : p.primary,
                width: _focused ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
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
                  Icon(Icons.calculate_outlined, size: 18, color: p.onPrimary),
                const SizedBox(width: PricingSpacing.sm),
                Text(widget.label, style: PricingTypography.label(p.onPrimary)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PricingSummaryCard extends StatelessWidget {
  final PricingPalette palette;
  final bool isAr;
  final String currencyCode;
  final PricingSummaryModel summary;

  const PricingSummaryCard({
    super.key,
    required this.palette,
    required this.isAr,
    required this.currencyCode,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(PricingSpacing.xl),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(PricingRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isAr ? 'ملخص التسعير' : 'Pricing Summary',
            style: PricingTypography.heading(palette.onSurface),
          ),
          if (summary.requiresManagerApproval) ...[
            const SizedBox(height: PricingSpacing.md),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: PricingSpacing.md,
                  vertical: PricingSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: palette.warning,
                  borderRadius: BorderRadius.circular(PricingRadii.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 16,
                      color: palette.onWarning,
                    ),
                    const SizedBox(width: PricingSpacing.xs),
                    Flexible(
                      child: Text(
                        isAr
                            ? 'يتطلب اعتماد المدير للخصم'
                            : 'Manager approval required for discount',
                        style: PricingTypography.label(palette.onWarning),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: PricingSpacing.lg),
          _SummaryBreakdownRow(
            palette: palette,
            label: isAr ? 'المجموع الفرعي' : 'Subtotal',
            value: '${formatDecimal3(summary.subtotal)} $currencyCode',
          ),
          const SizedBox(height: PricingSpacing.md),
          _SummaryBreakdownRow(
            palette: palette,
            label: isAr ? 'خصم السطور' : 'Line Discounts',
            value: '${formatDecimal3(-summary.lineDiscounts)} $currencyCode',
          ),
          const SizedBox(height: PricingSpacing.md),
          _SummaryBreakdownRow(
            palette: palette,
            label: isAr ? 'خصم المستند' : 'Document Discount',
            value: '${formatDecimal3(-summary.documentDiscount)} $currencyCode',
          ),
          const SizedBox(height: PricingSpacing.md),
          _SummaryBreakdownRow(
            palette: palette,
            label: isAr ? 'إجمالي الضريبة' : 'Total Tax',
            value: '${formatDecimal3(summary.totalTax)} $currencyCode',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: PricingSpacing.md),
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
                style: PricingTypography.heading(palette.onSurface),
              ),
              const SizedBox(width: PricingSpacing.sm),
              Flexible(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '${formatDecimal3(summary.grandTotal)} ',
                          style: PricingTypography.heading(
                            palette.onSurface,
                            numeric: true,
                          ),
                        ),
                        TextSpan(
                          text: currencyCode,
                          style: PricingTypography.caption(
                            palette.onSurfaceSecondary,
                            numeric: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryBreakdownRow extends StatelessWidget {
  final PricingPalette palette;
  final String label;
  final String value;

  const _SummaryBreakdownRow({
    required this.palette,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: PricingTypography.body(palette.onSurfaceSecondary)),
        const SizedBox(width: PricingSpacing.md),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            value,
            style: PricingTypography.numeric(palette.onSurface),
          ),
        ),
      ],
    );
  }
}
