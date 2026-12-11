import 'dart:async';
import 'package:flutter/material.dart';

// ============================================================================
// 1. DESIGN SYSTEM TOKENS (WCAG 2.2 AA — Light & Dark Modes)
//    Note: Per DESIGN.md, this system uses flat neutral surfaces and 1px
//    borders with zero decorative gradients.
// ============================================================================

class ReturnsPalette {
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

  const ReturnsPalette({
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

  static const ReturnsPalette light = ReturnsPalette(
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

  static const ReturnsPalette dark = ReturnsPalette(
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

class ReturnsSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class ReturnsRadii {
  static const double control = 6;
  static const double card = 6;
  static const double pill = 9999;
}

class ReturnsMotion {
  static const Duration stateChange = Duration(milliseconds: 100);
  static const Duration surfaceEnter = Duration(milliseconds: 180);
  static const Duration surfaceExit = Duration(milliseconds: 150);
  static const Curve stateCurve = Curves.easeOut;
}

class ReturnsTypography {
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

enum ReturnsLanguage { ar, en }

enum ReturnLifecycleStatus {
  requested,
  approved,
  inspected,
  completed,
  rejected,
}

enum ReturnInspectionStatus { pending, passed, rejected }

class ReturnsScopeModel {
  final String tenantId;
  final String companyId;
  final String userNameAr;
  final String userNameEn;
  final String userInitial;

  const ReturnsScopeModel({
    required this.tenantId,
    required this.companyId,
    required this.userNameAr,
    required this.userNameEn,
    required this.userInitial,
  });

  String userName(ReturnsLanguage lang) =>
      lang == ReturnsLanguage.ar ? userNameAr : userNameEn;
}

class ReturnsNavItemModel {
  final String id;
  final String section;
  final String titleAr;
  final String titleEn;
  final IconData icon;
  final bool isActive;
  final bool isDisabled;

  const ReturnsNavItemModel({
    required this.id,
    required this.section,
    required this.titleAr,
    required this.titleEn,
    required this.icon,
    this.isActive = false,
    this.isDisabled = false,
  });

  String title(ReturnsLanguage lang) =>
      lang == ReturnsLanguage.ar ? titleAr : titleEn;
}

class ReturnLineModel {
  final String sku;
  final String nameAr;
  final String nameEn;
  final int returnedQty;
  final String reasonAr;
  final String reasonEn;
  final ReturnInspectionStatus inspectionStatus;

  const ReturnLineModel({
    required this.sku,
    required this.nameAr,
    required this.nameEn,
    required this.returnedQty,
    required this.reasonAr,
    required this.reasonEn,
    required this.inspectionStatus,
  });

  String name(ReturnsLanguage lang) =>
      lang == ReturnsLanguage.ar ? nameAr : nameEn;

  String reason(ReturnsLanguage lang) =>
      lang == ReturnsLanguage.ar ? reasonAr : reasonEn;

  ReturnLineModel copyWith({ReturnInspectionStatus? inspectionStatus}) {
    return ReturnLineModel(
      sku: sku,
      nameAr: nameAr,
      nameEn: nameEn,
      returnedQty: returnedQty,
      reasonAr: reasonAr,
      reasonEn: reasonEn,
      inspectionStatus: inspectionStatus ?? this.inspectionStatus,
    );
  }
}

class SalesReturnModel {
  final String returnNumber;
  final String invoiceNumber;
  final ReturnLifecycleStatus status;
  final String? creditNoteNumber;
  final String createdAt;
  final String? rejectionReason;
  final List<ReturnLineModel> lines;

  const SalesReturnModel({
    required this.returnNumber,
    required this.invoiceNumber,
    required this.status,
    this.creditNoteNumber,
    required this.createdAt,
    this.rejectionReason,
    required this.lines,
  });

  bool get canAdvance =>
      status == ReturnLifecycleStatus.requested ||
      status == ReturnLifecycleStatus.approved ||
      status == ReturnLifecycleStatus.inspected;

  bool get canReject =>
      status != ReturnLifecycleStatus.completed &&
      status != ReturnLifecycleStatus.rejected;

  String? nextStepLabel(ReturnsLanguage lang) {
    final bool isAr = lang == ReturnsLanguage.ar;
    switch (status) {
      case ReturnLifecycleStatus.requested:
        return isAr ? 'اعتماد' : 'Approve';
      case ReturnLifecycleStatus.approved:
        return isAr ? 'تأكيد الفحص' : 'Confirm Inspection';
      case ReturnLifecycleStatus.inspected:
        return isAr ? 'إكمال المرتجع' : 'Complete Return';
      case ReturnLifecycleStatus.completed:
      case ReturnLifecycleStatus.rejected:
        return null;
    }
  }

  IconData nextStepIcon() {
    switch (status) {
      case ReturnLifecycleStatus.requested:
        return Icons.fact_check_outlined;
      case ReturnLifecycleStatus.approved:
        return Icons.biotech_outlined;
      case ReturnLifecycleStatus.inspected:
        return Icons.task_alt;
      case ReturnLifecycleStatus.completed:
      case ReturnLifecycleStatus.rejected:
        return Icons.check;
    }
  }

  SalesReturnModel copyWith({
    ReturnLifecycleStatus? status,
    String? creditNoteNumber,
    String? rejectionReason,
    List<ReturnLineModel>? lines,
  }) {
    return SalesReturnModel(
      returnNumber: returnNumber,
      invoiceNumber: invoiceNumber,
      status: status ?? this.status,
      creditNoteNumber: creditNoteNumber ?? this.creditNoteNumber,
      createdAt: createdAt,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      lines: lines ?? this.lines,
    );
  }
}

class SalesReturnsData {
  final ReturnsScopeModel scope;
  final List<ReturnsNavItemModel> navItems;
  final List<SalesReturnModel> returnsList;

  const SalesReturnsData({
    required this.scope,
    required this.navItems,
    required this.returnsList,
  });

  factory SalesReturnsData.sample() {
    return const SalesReturnsData(
      scope: ReturnsScopeModel(
        tenantId: 'tenant-01',
        companyId: 'comp-ye-01',
        userNameAr: 'مدير المبيعات',
        userNameEn: 'Sales Manager',
        userInitial: 'م',
      ),
      navItems: [
        ReturnsNavItemModel(
          id: 'reports',
          section: 'ready',
          titleAr: 'التقارير والعمليات',
          titleEn: 'Reports & Ops',
          icon: Icons.bar_chart_outlined,
        ),
        ReturnsNavItemModel(
          id: 'catalog',
          section: 'ready',
          titleAr: 'كتالوج المنتجات',
          titleEn: 'Product Catalog',
          icon: Icons.inventory_2_outlined,
        ),
        ReturnsNavItemModel(
          id: 'pricing',
          section: 'ready',
          titleAr: 'محاكي التسعير',
          titleEn: 'Pricing Simulator',
          icon: Icons.calculate_outlined,
        ),
        ReturnsNavItemModel(
          id: 'customers',
          section: 'commerce',
          titleAr: 'العملاء',
          titleEn: 'Customers',
          icon: Icons.group_outlined,
        ),
        ReturnsNavItemModel(
          id: 'quotations',
          section: 'commerce',
          titleAr: 'عروض الأسعار',
          titleEn: 'Quotations',
          icon: Icons.request_quote_outlined,
        ),
        ReturnsNavItemModel(
          id: 'orders',
          section: 'commerce',
          titleAr: 'أوامر البيع',
          titleEn: 'Sales Orders',
          icon: Icons.shopping_cart_outlined,
        ),
        ReturnsNavItemModel(
          id: 'deliveries',
          section: 'commerce',
          titleAr: 'التسليمات',
          titleEn: 'Deliveries',
          icon: Icons.local_shipping_outlined,
        ),
        ReturnsNavItemModel(
          id: 'invoices',
          section: 'commerce',
          titleAr: 'الفواتير',
          titleEn: 'Invoices',
          icon: Icons.receipt_long_outlined,
        ),
        ReturnsNavItemModel(
          id: 'payments',
          section: 'commerce',
          titleAr: 'المدفوعات',
          titleEn: 'Payments',
          icon: Icons.payments_outlined,
        ),
        ReturnsNavItemModel(
          id: 'returns',
          section: 'commerce',
          titleAr: 'المرتجعات',
          titleEn: 'Returns',
          icon: Icons.assignment_return_outlined,
          isActive: true,
        ),
      ],
      returnsList: [
        SalesReturnModel(
          returnNumber: 'RET-2026-00038',
          invoiceNumber: 'INV-2026-00312',
          status: ReturnLifecycleStatus.approved,
          creditNoteNumber: null,
          createdAt: '2026-12-10',
          lines: [
            ReturnLineModel(
              sku: 'SKU-1042',
              nameAr: 'وحدة تحكم صناعية قياسية',
              nameEn: 'Standard Industrial Controller',
              returnedQty: 1,
              reasonAr: 'عدم مطابقة المواصفات الفنية',
              reasonEn: 'Technical specification mismatch',
              inspectionStatus: ReturnInspectionStatus.pending,
            ),
          ],
        ),
        SalesReturnModel(
          returnNumber: 'RET-2026-00035',
          invoiceNumber: 'INV-2026-00291',
          status: ReturnLifecycleStatus.completed,
          creditNoteNumber: 'CN-2026-00039',
          createdAt: '2026-12-06',
          lines: [
            ReturnLineModel(
              sku: 'SKU-3018',
              nameAr: 'قاطع كهربائي ثلاثي الطور',
              nameEn: 'Three-Phase Circuit Breaker',
              returnedQty: 2,
              reasonAr: 'تلف أثناء الشحن',
              reasonEn: 'Damaged during transit',
              inspectionStatus: ReturnInspectionStatus.passed,
            ),
          ],
        ),
      ],
    );
  }
}

// ============================================================================
// 3. MAIN SCREEN (Stateful Container)
// ============================================================================

class SalesReturnsScreen extends StatefulWidget {
  final SalesReturnsData data;
  final bool initialDarkMode;
  final ReturnsLanguage initialLanguage;
  final VoidCallback? onNewReturnTap;
  final ValueChanged<SalesReturnModel>? onReturnUpdated;
  final ValueChanged<String>? onNavigate;

  const SalesReturnsScreen({
    super.key,
    required this.data,
    this.initialDarkMode = false,
    this.initialLanguage = ReturnsLanguage.ar,
    this.onNewReturnTap,
    this.onReturnUpdated,
    this.onNavigate,
  });

  @override
  State<SalesReturnsScreen> createState() => _SalesReturnsScreenState();
}

class _SalesReturnsScreenState extends State<SalesReturnsScreen> {
  late bool _isDarkMode;
  late ReturnsLanguage _language;
  late bool _isSidebarOpen;
  late List<SalesReturnModel> _returns;
  late int _selectedIndex;
  bool _isAdvancing = false;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.initialDarkMode;
    _language = widget.initialLanguage;
    _isSidebarOpen = true;
    _returns = List<SalesReturnModel>.from(widget.data.returnsList);
    _selectedIndex = 0;
  }

  ReturnsPalette get _palette =>
      _isDarkMode ? ReturnsPalette.dark : ReturnsPalette.light;

  SalesReturnModel get _selectedReturn => _returns[_selectedIndex];

  bool get _isAr => _language == ReturnsLanguage.ar;

  Future<void> _handleAdvanceStep() async {
    if (_isAdvancing || !_selectedReturn.canAdvance) return;
    setState(() => _isAdvancing = true);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    ReturnLifecycleStatus nextStatus;
    String? creditNote = _selectedReturn.creditNoteNumber;
    List<ReturnLineModel> updatedLines = _selectedReturn.lines;

    switch (_selectedReturn.status) {
      case ReturnLifecycleStatus.requested:
        nextStatus = ReturnLifecycleStatus.approved;
        break;
      case ReturnLifecycleStatus.approved:
        nextStatus = ReturnLifecycleStatus.inspected;
        updatedLines = updatedLines
            .map(
              (l) =>
                  l.copyWith(inspectionStatus: ReturnInspectionStatus.passed),
            )
            .toList();
        break;
      case ReturnLifecycleStatus.inspected:
        nextStatus = ReturnLifecycleStatus.completed;
        creditNote = 'CN-2026-00040';
        break;
      case ReturnLifecycleStatus.completed:
      case ReturnLifecycleStatus.rejected:
        setState(() => _isAdvancing = false);
        return;
    }

    final SalesReturnModel updated = _selectedReturn.copyWith(
      status: nextStatus,
      creditNoteNumber: creditNote,
      lines: updatedLines,
    );

    setState(() {
      _returns[_selectedIndex] = updated;
      _isAdvancing = false;
    });

    widget.onReturnUpdated?.call(updated);
    _showSnackBar(
      nextStatus == ReturnLifecycleStatus.completed
          ? (_isAr
                ? 'تم إكمال المرتجع وإصدار الإشعار الدائن تلقائيًا ($creditNote).'
                : 'Return completed and Credit Note ($creditNote) automatically issued.')
          : (_isAr
                ? 'تم تحديث مرحلة المرتجع ${updated.returnNumber}.'
                : 'Updated lifecycle stage for ${updated.returnNumber}.'),
    );
  }

  Future<void> _openRejectModal() async {
    if (!_selectedReturn.canReject) return;

    final String? reason = await showDialog<String>(
      context: context,
      barrierColor: _isDarkMode
          ? const Color(0xCC0D1117)
          : const Color(0x801F2328),
      builder: (BuildContext dialogContext) {
        return Directionality(
          textDirection: _isAr ? TextDirection.rtl : TextDirection.ltr,
          child: RejectReturnDialog(
            palette: _palette,
            language: _language,
            returnNumber: _selectedReturn.returnNumber,
          ),
        );
      },
    );

    if (reason != null && mounted) {
      final SalesReturnModel updated = _selectedReturn.copyWith(
        status: ReturnLifecycleStatus.rejected,
        rejectionReason: reason,
        lines: _selectedReturn.lines
            .map(
              (l) =>
                  l.copyWith(inspectionStatus: ReturnInspectionStatus.rejected),
            )
            .toList(),
      );
      setState(() {
        _returns[_selectedIndex] = updated;
      });
      widget.onReturnUpdated?.call(updated);
      _showSnackBar(
        _isAr
            ? 'تم رفض المرتجع ${updated.returnNumber} وإغلاق دورته.'
            : 'Return ${updated.returnNumber} rejected and closed.',
      );
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: _palette.onSurface,
        behavior: SnackBarBehavior.floating,
        content: Text(message, style: ReturnsTypography.body(_palette.surface)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ReturnsPalette p = _palette;
    final bool isWide = MediaQuery.of(context).size.width >= 1024;

    return Directionality(
      textDirection: _isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: p.canvas,
        body: Column(
          children: [
            ReturnsTopUtilityBar(
              palette: p,
              language: _language,
              isDarkMode: _isDarkMode,
              isSidebarOpen: _isSidebarOpen,
              scope: widget.data.scope,
              onToggleSidebar: () {
                setState(() => _isSidebarOpen = !_isSidebarOpen);
              },
              onLanguageChanged: (ReturnsLanguage lang) {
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
                    ReturnsNavigationSidebar(
                      palette: p,
                      language: _language,
                      items: widget.data.navItems,
                      onItemTap: (ReturnsNavItemModel item) {
                        if (item.isDisabled) return;
                        widget.onNavigate?.call(item.id);
                      },
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(ReturnsSpacing.xl),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1440),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ReturnsPageHeader(
                                palette: p,
                                language: _language,
                                onNewReturnTap: () {
                                  if (widget.onNewReturnTap != null) {
                                    widget.onNewReturnTap!();
                                  } else {
                                    _showSnackBar(
                                      _isAr
                                          ? 'فتح نموذج طلب مرتجع جديد.'
                                          : 'Opening new return request form.',
                                    );
                                  }
                                },
                              ),
                              const SizedBox(height: ReturnsSpacing.lg),
                              SalesReturnsListTable(
                                palette: p,
                                language: _language,
                                returnsList: _returns,
                                selectedIndex: _selectedIndex,
                                onSelectReturn: (int index) {
                                  setState(() => _selectedIndex = index);
                                },
                              ),
                              const SizedBox(height: ReturnsSpacing.lg),
                              ReturnLifecycleStepperCard(
                                palette: p,
                                language: _language,
                                returnModel: _selectedReturn,
                              ),
                              const SizedBox(height: ReturnsSpacing.lg),
                              ReturnLinesTable(
                                palette: p,
                                language: _language,
                                lines: _selectedReturn.lines,
                              ),
                              const SizedBox(height: ReturnsSpacing.lg),
                              ReturnActionBar(
                                palette: p,
                                language: _language,
                                returnModel: _selectedReturn,
                                isAdvancing: _isAdvancing,
                                onRejectTap: _openRejectModal,
                                onAdvanceTap: _handleAdvanceStep,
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
// 4. REUSABLE SHELL WIDGETS
// ============================================================================

class ReturnsTopUtilityBar extends StatelessWidget {
  final ReturnsPalette palette;
  final ReturnsLanguage language;
  final bool isDarkMode;
  final bool isSidebarOpen;
  final ReturnsScopeModel scope;
  final VoidCallback onToggleSidebar;
  final ValueChanged<ReturnsLanguage> onLanguageChanged;
  final VoidCallback onToggleTheme;

  const ReturnsTopUtilityBar({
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

  bool get _isAr => language == ReturnsLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final bool showUserName = MediaQuery.of(context).size.width >= 640;

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: ReturnsSpacing.lg),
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
                ReturnsIconButton(
                  palette: palette,
                  icon: Icons.menu,
                  tooltip: _isAr
                      ? 'طي أو توسيع القائمة الجانبية'
                      : 'Toggle navigation sidebar',
                  onTap: onToggleSidebar,
                ),
                const SizedBox(width: ReturnsSpacing.md),
                Flexible(
                  child: Text(
                    _isAr
                        ? 'نظام المبيعات والتدفق النقدي'
                        : 'Sales & Cashflow System',
                    style: ReturnsTypography.heading(palette.onSurface),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: ReturnsSpacing.md),
                if (MediaQuery.of(context).size.width >= 900)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ReturnsSpacing.md,
                      vertical: ReturnsSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: palette.subtle,
                      borderRadius: BorderRadius.circular(ReturnsRadii.pill),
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
                        const SizedBox(width: ReturnsSpacing.xs),
                        Text(
                          _isAr ? 'المستأجر: ' : 'Tenant: ',
                          style: ReturnsTypography.caption(
                            palette.onSurfaceSecondary,
                          ),
                        ),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            scope.tenantId,
                            style: ReturnsTypography.numeric(
                              palette.onSurface,
                              fontSize: 12,
                              weight: FontWeight.w400,
                            ),
                          ),
                        ),
                        Text(
                          _isAr ? ' · الشركة: ' : ' · Company: ',
                          style: ReturnsTypography.caption(
                            palette.onSurfaceSecondary,
                          ),
                        ),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            scope.companyId,
                            style: ReturnsTypography.numeric(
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
              const SizedBox(width: ReturnsSpacing.md),
              ReturnsIconButton(
                palette: palette,
                icon: isDarkMode
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                tooltip: _isAr
                    ? 'تبديل المظهر الفاتح والداكن'
                    : 'Toggle Light/Dark theme',
                onTap: onToggleTheme,
              ),
              const SizedBox(width: ReturnsSpacing.md),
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
  final ReturnsPalette palette;
  final ReturnsLanguage language;
  final ValueChanged<ReturnsLanguage> onChanged;

  const _LanguageTogglePill({
    required this.palette,
    required this.language,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(ReturnsSpacing.xs),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(ReturnsRadii.pill),
        border: Border.all(color: palette.borderControl, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LanguageOption(
            palette: palette,
            label: 'العربية',
            isSelected: language == ReturnsLanguage.ar,
            onTap: () => onChanged(ReturnsLanguage.ar),
          ),
          _LanguageOption(
            palette: palette,
            label: 'English',
            isSelected: language == ReturnsLanguage.en,
            onTap: () => onChanged(ReturnsLanguage.en),
          ),
        ],
      ),
    );
  }
}

class _LanguageOption extends StatefulWidget {
  final ReturnsPalette palette;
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
          duration: ReturnsMotion.stateChange,
          curve: ReturnsMotion.stateCurve,
          padding: const EdgeInsets.symmetric(
            horizontal: ReturnsSpacing.md,
            vertical: ReturnsSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? widget.palette.surface
                : Colors.transparent,
            borderRadius: BorderRadius.circular(ReturnsRadii.pill),
            border: widget.isSelected
                ? Border.all(color: widget.palette.borderDefault, width: 1)
                : null,
          ),
          child: Text(
            widget.label,
            style: ReturnsTypography.label(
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
  final ReturnsPalette palette;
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
        duration: ReturnsMotion.stateChange,
        curve: ReturnsMotion.stateCurve,
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsets.symmetric(
          horizontal: ReturnsSpacing.sm,
          vertical: ReturnsSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: _hovered ? widget.palette.subtle : widget.palette.surface,
          borderRadius: BorderRadius.circular(ReturnsRadii.control),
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
                borderRadius: BorderRadius.circular(ReturnsRadii.pill),
              ),
              child: Text(
                widget.initial,
                style: ReturnsTypography.caption(
                  widget.palette.onInfo,
                  weight: FontWeight.w500,
                ),
              ),
            ),
            if (widget.showName) ...[
              const SizedBox(width: ReturnsSpacing.sm),
              Text(
                widget.name,
                style: ReturnsTypography.label(widget.palette.onSurface),
              ),
            ],
            const SizedBox(width: ReturnsSpacing.sm),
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

class ReturnsNavigationSidebar extends StatelessWidget {
  final ReturnsPalette palette;
  final ReturnsLanguage language;
  final List<ReturnsNavItemModel> items;
  final ValueChanged<ReturnsNavItemModel> onItemTap;

  const ReturnsNavigationSidebar({
    super.key,
    required this.palette,
    required this.language,
    required this.items,
    required this.onItemTap,
  });

  bool get _isAr => language == ReturnsLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final List<ReturnsNavItemModel> readyItems = items
        .where((i) => i.section == 'ready')
        .toList();
    final List<ReturnsNavItemModel> commerceItems = items
        .where((i) => i.section == 'commerce')
        .toList();

    return Container(
      width: 250,
      padding: const EdgeInsets.all(ReturnsSpacing.md),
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
              horizontal: ReturnsSpacing.md,
              vertical: ReturnsSpacing.xs,
            ),
            child: Text(
              _isAr ? 'النطاق التشغيلي الجاهز' : 'Operational Scope',
              style: ReturnsTypography.caption(palette.onSurfaceSecondary),
            ),
          ),
          const SizedBox(height: ReturnsSpacing.xs),
          ...readyItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: ReturnsSpacing.xs),
              child: _SidebarNavTile(
                palette: palette,
                language: language,
                item: item,
                onTap: () => onItemTap(item),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: ReturnsSpacing.md),
            child: Divider(
              height: 1,
              thickness: 1,
              color: palette.borderDefault,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ReturnsSpacing.md,
              vertical: ReturnsSpacing.xs,
            ),
            child: Text(
              _isAr ? 'العمليات التجارية' : 'Commercial Operations',
              style: ReturnsTypography.caption(palette.onSurfaceSecondary),
            ),
          ),
          const SizedBox(height: ReturnsSpacing.xs),
          ...commerceItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: ReturnsSpacing.xs),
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
  final ReturnsPalette palette;
  final ReturnsLanguage language;
  final ReturnsNavItemModel item;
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
          duration: ReturnsMotion.stateChange,
          curve: ReturnsMotion.stateCurve,
          constraints: BoxConstraints(minHeight: isDisabled ? 32 : 36),
          padding: EdgeInsets.symmetric(
            horizontal: ReturnsSpacing.md,
            vertical: isDisabled ? ReturnsSpacing.xs : ReturnsSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(ReturnsRadii.control),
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
              const SizedBox(width: ReturnsSpacing.md),
              Expanded(
                child: Text(
                  widget.item.title(widget.language),
                  style: ReturnsTypography.label(textColor),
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
// 5. PAGE HEADER & SALES RETURNS LIST TABLE
// ============================================================================

class ReturnsPageHeader extends StatelessWidget {
  final ReturnsPalette palette;
  final ReturnsLanguage language;
  final VoidCallback onNewReturnTap;

  const ReturnsPageHeader({
    super.key,
    required this.palette,
    required this.language,
    required this.onNewReturnTap,
  });

  bool get _isAr => language == ReturnsLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: ReturnsSpacing.md,
      runSpacing: ReturnsSpacing.md,
      children: [
        Text(
          _isAr ? 'مرتجعات المبيعات' : 'Sales Returns',
          style: ReturnsTypography.display(palette.onSurface),
        ),
        ReturnsActionButton(
          palette: palette,
          variant: ReturnsButtonVariant.primary,
          icon: Icons.add,
          label: _isAr ? 'طلب مرتجع جديد' : 'New Return Request',
          onTap: onNewReturnTap,
        ),
      ],
    );
  }
}

class SalesReturnsListTable extends StatelessWidget {
  final ReturnsPalette palette;
  final ReturnsLanguage language;
  final List<SalesReturnModel> returnsList;
  final int selectedIndex;
  final ValueChanged<int> onSelectReturn;

  const SalesReturnsListTable({
    super.key,
    required this.palette,
    required this.language,
    required this.returnsList,
    required this.selectedIndex,
    required this.onSelectReturn,
  });

  bool get _isAr => language == ReturnsLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(ReturnsRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 920),
          child: Table(
            columnWidths: const {
              0: FlexColumnWidth(1.4),
              1: FlexColumnWidth(1.4),
              2: FlexColumnWidth(1.2),
              3: FlexColumnWidth(1.4),
              4: FlexColumnWidth(1.2),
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
                    bottom: BorderSide(color: palette.borderDefault, width: 1),
                  ),
                ),
                children: [
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'رقم المرتجع' : 'Return #',
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'رقم الفاتورة' : 'Invoice #',
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'الحالة' : 'Status',
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'رقم الإشعار الدائن' : 'Credit Note #',
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'تاريخ الإنشاء' : 'Created Date',
                  ),
                ],
              ),
              ...List<TableRow>.generate(returnsList.length, (int index) {
                final SalesReturnModel ret = returnsList[index];
                final bool isSelected = index == selectedIndex;
                final Color rowBg = isSelected
                    ? palette.info.withValues(alpha: 0.6)
                    : (index.isOdd
                          ? palette.subtle.withValues(alpha: 0.4)
                          : palette.surface);

                return TableRow(
                  decoration: BoxDecoration(color: rowBg),
                  children: [
                    _ClickableCell(
                      onTap: () => onSelectReturn(index),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          ret.returnNumber,
                          style: ReturnsTypography.numeric(palette.onSurface),
                        ),
                      ),
                    ),
                    _ClickableCell(
                      onTap: () => onSelectReturn(index),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          ret.invoiceNumber,
                          style: ReturnsTypography.numeric(palette.onSurface),
                        ),
                      ),
                    ),
                    _ClickableCell(
                      onTap: () => onSelectReturn(index),
                      child: ReturnStatusBadge.fromLifecycle(
                        palette: palette,
                        language: language,
                        status: ret.status,
                      ),
                    ),
                    _ClickableCell(
                      onTap: () => onSelectReturn(index),
                      child: ret.creditNoteNumber == null
                          ? Text(
                              '—',
                              style: ReturnsTypography.body(
                                palette.onSurfaceSecondary,
                              ),
                            )
                          : Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                ret.creditNoteNumber!,
                                style: ReturnsTypography.numeric(
                                  palette.onSurface,
                                ),
                              ),
                            ),
                    ),
                    _ClickableCell(
                      onTap: () => onSelectReturn(index),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          ret.createdAt,
                          style: ReturnsTypography.numeric(
                            palette.onSurfaceSecondary,
                          ),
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
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final ReturnsPalette palette;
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
        horizontal: ReturnsSpacing.md,
        vertical: ReturnsSpacing.sm,
      ),
      child: Align(
        alignment: alignEnd
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: Text(label, style: ReturnsTypography.label(palette.onSurface)),
      ),
    );
  }
}

class _ClickableCell extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;

  const _ClickableCell({required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(
          horizontal: ReturnsSpacing.md,
          vertical: ReturnsSpacing.xs,
        ),
        alignment: AlignmentDirectional.centerStart,
        child: child,
      ),
    );
  }
}

// ============================================================================
// 6. 4-STEP RTL LIFECYCLE STEPPER, LINES TABLE & ACTION BAR
// ============================================================================

enum _StepVisualState { completed, current, upcoming, rejected }

class ReturnLifecycleStepperCard extends StatelessWidget {
  final ReturnsPalette palette;
  final ReturnsLanguage language;
  final SalesReturnModel returnModel;

  const ReturnLifecycleStepperCard({
    super.key,
    required this.palette,
    required this.language,
    required this.returnModel,
  });

  bool get _isAr => language == ReturnsLanguage.ar;

  _StepVisualState _stateForStep(int stepNumber) {
    if (returnModel.status == ReturnLifecycleStatus.rejected) {
      return stepNumber == 1
          ? _StepVisualState.completed
          : _StepVisualState.rejected;
    }

    int activeStep;
    switch (returnModel.status) {
      case ReturnLifecycleStatus.requested:
        activeStep = 1;
        break;
      case ReturnLifecycleStatus.approved:
        activeStep = 2;
        break;
      case ReturnLifecycleStatus.inspected:
        activeStep = 3;
        break;
      case ReturnLifecycleStatus.completed:
        return _StepVisualState.completed;
      case ReturnLifecycleStatus.rejected:
        activeStep = 1;
        break;
    }

    if (stepNumber < activeStep) return _StepVisualState.completed;
    if (stepNumber == activeStep) return _StepVisualState.current;
    return _StepVisualState.upcoming;
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final int cols = width >= 1024 ? 4 : (width >= 640 ? 2 : 1);

    final List<Widget> steps = [
      _LifecycleStepTile(
        palette: palette,
        titleAr: '1. تم الطلب',
        titleEn: '1. Requested',
        subtitle: 'Requested',
        icon: Icons.check_circle_outline,
        state: _stateForStep(1),
        language: language,
      ),
      _LifecycleStepTile(
        palette: palette,
        titleAr: '2. معتمد',
        titleEn: '2. Approved',
        subtitle: 'Approved',
        icon: Icons.pending_actions_outlined,
        state: _stateForStep(2),
        language: language,
      ),
      _LifecycleStepTile(
        palette: palette,
        titleAr: '3. تم الفحص',
        titleEn: '3. Inspected',
        subtitle: 'Inspected',
        icon: Icons.biotech_outlined,
        state: _stateForStep(3),
        language: language,
      ),
      _LifecycleStepTile(
        palette: palette,
        titleAr: '4. مكتمل',
        titleEn: '4. Completed',
        subtitle: 'Completed',
        icon: Icons.task_alt,
        state: _stateForStep(4),
        language: language,
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(ReturnsSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(ReturnsRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: ReturnsSpacing.md,
            runSpacing: ReturnsSpacing.xs,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _isAr ? 'دورة حياة المرتجع ' : 'Return Lifecycle ',
                    style: ReturnsTypography.heading(palette.onSurface),
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      returnModel.returnNumber,
                      style: ReturnsTypography.heading(
                        palette.onSurface,
                        numeric: true,
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _isAr ? 'مرتبط بالفاتورة ' : 'Linked to Invoice ',
                    style: ReturnsTypography.caption(
                      palette.onSurfaceSecondary,
                    ),
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      returnModel.invoiceNumber,
                      style: ReturnsTypography.numeric(
                        palette.onSurfaceSecondary,
                        fontSize: 12,
                        weight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: ReturnsSpacing.lg),
          if (cols == 4)
            Row(
              children: [
                Expanded(child: steps[0]),
                const SizedBox(width: ReturnsSpacing.md),
                Expanded(child: steps[1]),
                const SizedBox(width: ReturnsSpacing.md),
                Expanded(child: steps[2]),
                const SizedBox(width: ReturnsSpacing.md),
                Expanded(child: steps[3]),
              ],
            )
          else if (cols == 2)
            Column(
              children: [
                Row(
                  children: [
                    Expanded(child: steps[0]),
                    const SizedBox(width: ReturnsSpacing.md),
                    Expanded(child: steps[1]),
                  ],
                ),
                const SizedBox(height: ReturnsSpacing.md),
                Row(
                  children: [
                    Expanded(child: steps[2]),
                    const SizedBox(width: ReturnsSpacing.md),
                    Expanded(child: steps[3]),
                  ],
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                steps[0],
                const SizedBox(height: ReturnsSpacing.md),
                steps[1],
                const SizedBox(height: ReturnsSpacing.md),
                steps[2],
                const SizedBox(height: ReturnsSpacing.md),
                steps[3],
              ],
            ),
          const SizedBox(height: ReturnsSpacing.lg),
          Container(
            padding: const EdgeInsets.all(ReturnsSpacing.md),
            decoration: BoxDecoration(
              color: returnModel.status == ReturnLifecycleStatus.rejected
                  ? palette.danger
                  : palette.info,
              borderRadius: BorderRadius.circular(ReturnsRadii.control),
              border: Border.all(
                color:
                    (returnModel.status == ReturnLifecycleStatus.rejected
                            ? palette.onDanger
                            : palette.onInfo)
                        .withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  returnModel.status == ReturnLifecycleStatus.rejected
                      ? Icons.block
                      : Icons.info_outline,
                  size: 18,
                  color: returnModel.status == ReturnLifecycleStatus.rejected
                      ? palette.onDanger
                      : palette.onInfo,
                ),
                const SizedBox(width: ReturnsSpacing.sm),
                Expanded(
                  child: Text(
                    returnModel.status == ReturnLifecycleStatus.rejected
                        ? (_isAr
                              ? 'تم رفض المرتجع وإغلاق الدورة: ${returnModel.rejectionReason ?? ""}'
                              : 'Return rejected and closed: ${returnModel.rejectionReason ?? ""}')
                        : (_isAr
                              ? 'إكمال المرتجع يُصدر إشعارًا دائنًا تلقائيًا.'
                              : 'Completing the return automatically issues a Credit Note.'),
                    style: ReturnsTypography.body(
                      returnModel.status == ReturnLifecycleStatus.rejected
                          ? palette.onDanger
                          : palette.onInfo,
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

class _LifecycleStepTile extends StatelessWidget {
  final ReturnsPalette palette;
  final ReturnsLanguage language;
  final String titleAr;
  final String titleEn;
  final String subtitle;
  final IconData icon;
  final _StepVisualState state;

  const _LifecycleStepTile({
    required this.palette,
    required this.language,
    required this.titleAr,
    required this.titleEn,
    required this.subtitle,
    required this.icon,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    Color border;
    IconData displayIcon = icon;

    switch (state) {
      case _StepVisualState.completed:
        bg = palette.success;
        fg = palette.onSuccess;
        border = palette.onSuccess.withValues(alpha: 0.2);
        displayIcon = Icons.check_circle_outline;
        break;
      case _StepVisualState.current:
        bg = palette.info;
        fg = palette.onInfo;
        border = palette.primary;
        break;
      case _StepVisualState.upcoming:
        bg = palette.subtle;
        fg = palette.onSurfaceSecondary;
        border = palette.borderDefault;
        break;
      case _StepVisualState.rejected:
        bg = palette.danger;
        fg = palette.onDanger;
        border = palette.onDanger.withValues(alpha: 0.25);
        displayIcon = Icons.cancel_outlined;
        break;
    }

    return AnimatedContainer(
      duration: ReturnsMotion.stateChange,
      curve: ReturnsMotion.stateCurve,
      padding: const EdgeInsets.all(ReturnsSpacing.md),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(ReturnsRadii.control),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        children: [
          Icon(displayIcon, size: 18, color: fg),
          const SizedBox(width: ReturnsSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  language == ReturnsLanguage.ar ? titleAr : titleEn,
                  style: ReturnsTypography.label(fg),
                ),
                Text(subtitle, style: ReturnsTypography.caption(fg)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ReturnLinesTable extends StatelessWidget {
  final ReturnsPalette palette;
  final ReturnsLanguage language;
  final List<ReturnLineModel> lines;

  const ReturnLinesTable({
    super.key,
    required this.palette,
    required this.language,
    required this.lines,
  });

  bool get _isAr => language == ReturnsLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(ReturnsRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 880),
          child: Table(
            columnWidths: const {
              0: FlexColumnWidth(2.2),
              1: FlexColumnWidth(1.1),
              2: FlexColumnWidth(1.8),
              3: FlexColumnWidth(1.2),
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
                    bottom: BorderSide(color: palette.borderDefault, width: 1),
                  ),
                ),
                children: [
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'الصنف' : 'Item',
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'الكمية المرتجعة' : 'Returned Qty',
                    alignEnd: true,
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'سبب الإرجاع' : 'Return Reason',
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'حالة الفحص' : 'Inspection Status',
                  ),
                ],
              ),
              ...lines.map((ReturnLineModel line) {
                return TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ReturnsSpacing.md,
                        vertical: ReturnsSpacing.sm,
                      ),
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '${line.name(language)} (',
                            style: ReturnsTypography.body(palette.onSurface),
                          ),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              line.sku,
                              style: ReturnsTypography.numeric(
                                palette.onSurface,
                              ),
                            ),
                          ),
                          Text(
                            ')',
                            style: ReturnsTypography.body(palette.onSurface),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ReturnsSpacing.md,
                        vertical: ReturnsSpacing.sm,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '${line.returnedQty}',
                            style: ReturnsTypography.numeric(palette.onSurface),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ReturnsSpacing.md,
                        vertical: ReturnsSpacing.sm,
                      ),
                      child: Text(
                        line.reason(language),
                        style: ReturnsTypography.body(palette.onSurface),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ReturnsSpacing.md,
                        vertical: ReturnsSpacing.xs,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: ReturnStatusBadge.fromInspection(
                          palette: palette,
                          language: language,
                          status: line.inspectionStatus,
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
    );
  }
}

class ReturnActionBar extends StatelessWidget {
  final ReturnsPalette palette;
  final ReturnsLanguage language;
  final SalesReturnModel returnModel;
  final bool isAdvancing;
  final VoidCallback onRejectTap;
  final VoidCallback onAdvanceTap;

  const ReturnActionBar({
    super.key,
    required this.palette,
    required this.language,
    required this.returnModel,
    required this.isAdvancing,
    required this.onRejectTap,
    required this.onAdvanceTap,
  });

  bool get _isAr => language == ReturnsLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final String? nextLabel = returnModel.nextStepLabel(language);

    return Wrap(
      alignment: WrapAlignment.end,
      spacing: ReturnsSpacing.sm,
      runSpacing: ReturnsSpacing.sm,
      children: [
        ReturnsActionButton(
          palette: palette,
          variant: ReturnsButtonVariant.dangerOutlined,
          icon: Icons.block,
          label: _isAr ? 'رفض المرتجع' : 'Reject Return',
          isDisabled: !returnModel.canReject,
          onTap: onRejectTap,
        ),
        if (nextLabel != null)
          ReturnsActionButton(
            palette: palette,
            variant: ReturnsButtonVariant.primary,
            icon: returnModel.nextStepIcon(),
            label: nextLabel,
            isLoading: isAdvancing,
            isDisabled: !returnModel.canAdvance,
            onTap: onAdvanceTap,
          ),
      ],
    );
  }
}

// ============================================================================
// 7. REJECT RETURN MODAL (With Live 0/500 Character Counter)
// ============================================================================

class RejectReturnDialog extends StatefulWidget {
  final ReturnsPalette palette;
  final ReturnsLanguage language;
  final String returnNumber;

  const RejectReturnDialog({
    super.key,
    required this.palette,
    required this.language,
    required this.returnNumber,
  });

  @override
  State<RejectReturnDialog> createState() => _RejectReturnDialogState();
}

class _RejectReturnDialogState extends State<RejectReturnDialog> {
  final TextEditingController _reasonController = TextEditingController();
  int _charCount = 0;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  bool get _isAr => widget.language == ReturnsLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final ReturnsPalette p = widget.palette;
    final bool canConfirm = _reasonController.text.trim().isNotEmpty;

    return Dialog(
      backgroundColor: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ReturnsRadii.card),
        side: BorderSide(color: p.borderDefault, width: 1),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(ReturnsSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: p.danger,
                      borderRadius: BorderRadius.circular(ReturnsRadii.pill),
                    ),
                    child: Icon(
                      Icons.warning_amber_rounded,
                      size: 20,
                      color: p.onDanger,
                    ),
                  ),
                  const SizedBox(width: ReturnsSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isAr
                              ? 'تأكيد رفض المرتجع'
                              : 'Confirm Return Rejection',
                          style: ReturnsTypography.heading(p.onSurface),
                        ),
                        const SizedBox(height: ReturnsSpacing.xs),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              _isAr ? 'رفض المرتجع ' : 'Rejecting return ',
                              style: ReturnsTypography.body(
                                p.onSurfaceSecondary,
                              ),
                            ),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                widget.returnNumber,
                                style: ReturnsTypography.numeric(p.onSurface),
                              ),
                            ),
                            Text(
                              _isAr
                                  ? ' إجراء نهائي يغلق دورة المرتجع دون إصدار إشعار دائن.'
                                  : ' is final and closes the return without issuing a credit note.',
                              style: ReturnsTypography.body(
                                p.onSurfaceSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: ReturnsSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isAr
                        ? 'سبب الرفض (حد أقصى 500 حرف)'
                        : 'Rejection Reason (max 500 chars)',
                    style: ReturnsTypography.label(p.onSurface),
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '$_charCount/500',
                      style: ReturnsTypography.numeric(
                        p.onSurfaceSecondary,
                        fontSize: 12,
                        weight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: ReturnsSpacing.xs),
              TextField(
                controller: _reasonController,
                maxLines: 4,
                maxLength: 500,
                onChanged: (String value) {
                  setState(() => _charCount = value.length);
                },
                style: ReturnsTypography.body(p.onSurface),
                decoration: InputDecoration(
                  counterText: '',
                  hintText: _isAr
                      ? 'أدخل سبب رفض المرتجع...'
                      : 'Enter rejection reason...',
                  hintStyle: ReturnsTypography.body(p.onSurfaceSecondary),
                  contentPadding: const EdgeInsets.all(ReturnsSpacing.md),
                  filled: true,
                  fillColor: p.surface,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(ReturnsRadii.control),
                    borderSide: BorderSide(color: p.borderControl, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(ReturnsRadii.control),
                    borderSide: BorderSide(color: p.focusRing, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: ReturnsSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ReturnsActionButton(
                    palette: p,
                    variant: ReturnsButtonVariant.secondary,
                    label: _isAr ? 'إلغاء' : 'Cancel',
                    onTap: () => Navigator.of(context).pop(null),
                  ),
                  const SizedBox(width: ReturnsSpacing.sm),
                  ReturnsActionButton(
                    palette: p,
                    variant: ReturnsButtonVariant.dangerSolid,
                    label: _isAr ? 'تأكيد الرفض' : 'Confirm Rejection',
                    isDisabled: !canConfirm,
                    onTap: () => Navigator.of(
                      context,
                    ).pop(_reasonController.text.trim()),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 8. BADGES & REUSABLE STATEFUL BUTTONS
// ============================================================================

enum ReturnsBadgeTone { info, success, warning, danger, subtle }

class ReturnStatusBadge extends StatelessWidget {
  final ReturnsPalette palette;
  final ReturnsBadgeTone tone;
  final IconData icon;
  final String label;

  const ReturnStatusBadge({
    super.key,
    required this.palette,
    required this.tone,
    required this.icon,
    required this.label,
  });

  factory ReturnStatusBadge.fromLifecycle({
    required ReturnsPalette palette,
    required ReturnsLanguage language,
    required ReturnLifecycleStatus status,
  }) {
    final bool isAr = language == ReturnsLanguage.ar;
    switch (status) {
      case ReturnLifecycleStatus.requested:
        return ReturnStatusBadge(
          palette: palette,
          tone: ReturnsBadgeTone.info,
          icon: Icons.inbox_outlined,
          label: isAr ? 'تم الطلب' : 'Requested',
        );
      case ReturnLifecycleStatus.approved:
        return ReturnStatusBadge(
          palette: palette,
          tone: ReturnsBadgeTone.warning,
          icon: Icons.fact_check_outlined,
          label: isAr ? 'معتمد' : 'Approved',
        );
      case ReturnLifecycleStatus.inspected:
        return ReturnStatusBadge(
          palette: palette,
          tone: ReturnsBadgeTone.info,
          icon: Icons.biotech_outlined,
          label: isAr ? 'تم الفحص' : 'Inspected',
        );
      case ReturnLifecycleStatus.completed:
        return ReturnStatusBadge(
          palette: palette,
          tone: ReturnsBadgeTone.success,
          icon: Icons.check_circle_outline,
          label: isAr ? 'مكتمل' : 'Completed',
        );
      case ReturnLifecycleStatus.rejected:
        return ReturnStatusBadge(
          palette: palette,
          tone: ReturnsBadgeTone.danger,
          icon: Icons.block,
          label: isAr ? 'مرفوض' : 'Rejected',
        );
    }
  }

  factory ReturnStatusBadge.fromInspection({
    required ReturnsPalette palette,
    required ReturnsLanguage language,
    required ReturnInspectionStatus status,
  }) {
    final bool isAr = language == ReturnsLanguage.ar;
    switch (status) {
      case ReturnInspectionStatus.pending:
        return ReturnStatusBadge(
          palette: palette,
          tone: ReturnsBadgeTone.warning,
          icon: Icons.hourglass_top,
          label: isAr ? 'بانتظار الفحص' : 'Pending Inspection',
        );
      case ReturnInspectionStatus.passed:
        return ReturnStatusBadge(
          palette: palette,
          tone: ReturnsBadgeTone.success,
          icon: Icons.check_circle_outline,
          label: isAr ? 'اجتاز الفحص' : 'Passed',
        );
      case ReturnInspectionStatus.rejected:
        return ReturnStatusBadge(
          palette: palette,
          tone: ReturnsBadgeTone.danger,
          icon: Icons.cancel_outlined,
          label: isAr ? 'مرفوض' : 'Rejected',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    switch (tone) {
      case ReturnsBadgeTone.info:
        bg = palette.info;
        fg = palette.onInfo;
        break;
      case ReturnsBadgeTone.success:
        bg = palette.success;
        fg = palette.onSuccess;
        break;
      case ReturnsBadgeTone.warning:
        bg = palette.warning;
        fg = palette.onWarning;
        break;
      case ReturnsBadgeTone.danger:
        bg = palette.danger;
        fg = palette.onDanger;
        break;
      case ReturnsBadgeTone.subtle:
        bg = palette.subtle;
        fg = palette.onSubtle;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: ReturnsSpacing.md,
        vertical: ReturnsSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(ReturnsRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: ReturnsSpacing.xs),
          Text(label, style: ReturnsTypography.caption(fg)),
        ],
      ),
    );
  }
}

enum ReturnsButtonVariant { primary, secondary, dangerOutlined, dangerSolid }

class ReturnsActionButton extends StatefulWidget {
  final ReturnsPalette palette;
  final ReturnsButtonVariant variant;
  final IconData? icon;
  final String label;
  final VoidCallback onTap;
  final bool isDisabled;
  final bool isLoading;

  const ReturnsActionButton({
    super.key,
    required this.palette,
    required this.variant,
    this.icon,
    required this.label,
    required this.onTap,
    this.isDisabled = false,
    this.isLoading = false,
  });

  @override
  State<ReturnsActionButton> createState() => _ReturnsActionButtonState();
}

class _ReturnsActionButtonState extends State<ReturnsActionButton> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final bool effectiveDisabled = widget.isDisabled || widget.isLoading;
    final ReturnsPalette p = widget.palette;

    Color bg;
    Color fg;
    Color borderColor;

    switch (widget.variant) {
      case ReturnsButtonVariant.primary:
        bg = effectiveDisabled
            ? p.primary.withValues(alpha: 0.5)
            : (_pressed
                  ? p.primary.withValues(alpha: 0.82)
                  : (_hovered ? p.primary.withValues(alpha: 0.9) : p.primary));
        fg = p.onPrimary;
        borderColor = effectiveDisabled
            ? p.primary.withValues(alpha: 0.5)
            : p.primary;
        break;
      case ReturnsButtonVariant.secondary:
        bg = effectiveDisabled
            ? p.surface
            : (_hovered || _pressed ? p.subtle : p.surface);
        fg = effectiveDisabled ? p.onSurfaceSecondary : p.onSurface;
        borderColor = effectiveDisabled ? p.borderDefault : p.borderControl;
        break;
      case ReturnsButtonVariant.dangerOutlined:
        bg = effectiveDisabled
            ? p.surface
            : (_hovered || _pressed ? p.danger : p.surface);
        fg = effectiveDisabled ? p.onSurfaceSecondary : p.onDanger;
        borderColor = effectiveDisabled ? p.borderDefault : p.onDanger;
        break;
      case ReturnsButtonVariant.dangerSolid:
        bg = effectiveDisabled
            ? p.onDanger.withValues(alpha: 0.5)
            : (_hovered || _pressed
                  ? p.onDanger.withValues(alpha: 0.9)
                  : p.onDanger);
        fg = p.onPrimary;
        borderColor = effectiveDisabled
            ? p.onDanger.withValues(alpha: 0.5)
            : p.onDanger;
        break;
    }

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
            duration: ReturnsMotion.stateChange,
            curve: ReturnsMotion.stateCurve,
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(
              horizontal: ReturnsSpacing.xl,
              vertical: ReturnsSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(ReturnsRadii.control),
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
                  const SizedBox(width: ReturnsSpacing.sm),
                ] else if (widget.icon != null) ...[
                  Icon(widget.icon, size: 18, color: fg),
                  const SizedBox(width: ReturnsSpacing.sm),
                ],
                Text(widget.label, style: ReturnsTypography.label(fg)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ReturnsIconButton extends StatefulWidget {
  final ReturnsPalette palette;
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const ReturnsIconButton({
    super.key,
    required this.palette,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  State<ReturnsIconButton> createState() => _ReturnsIconButtonState();
}

class _ReturnsIconButtonState extends State<ReturnsIconButton> {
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
              duration: ReturnsMotion.stateChange,
              curve: ReturnsMotion.stateCurve,
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _hovered
                    ? widget.palette.subtle
                    : widget.palette.surface,
                borderRadius: BorderRadius.circular(ReturnsRadii.control),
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
