import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ============================================================================
// 1. DESIGN SYSTEM TOKENS (WCAG 2.2 AA — Light & Dark Modes)
//    Note: Per DESIGN.md, this system uses flat neutral surfaces and 1px
//    borders with zero decorative gradients.
// ============================================================================

class DeliveryPalette {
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

  const DeliveryPalette({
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

  static const DeliveryPalette light = DeliveryPalette(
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

  static const DeliveryPalette dark = DeliveryPalette(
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

class DeliverySpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class DeliveryRadii {
  static const double control = 6;
  static const double card = 6;
  static const double pill = 9999;
}

class DeliveryMotion {
  static const Duration stateChange = Duration(milliseconds: 100);
  static const Duration surfaceEnter = Duration(milliseconds: 180);
  static const Duration surfaceExit = Duration(milliseconds: 150);
  static const Curve stateCurve = Curves.easeOut;
}

class DeliveryTypography {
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

enum DeliveryLanguage { ar, en }

enum DeliveryRecordStatus { recordedFinal }

class DeliveryScopeModel {
  final String tenantId;
  final String companyId;
  final String userNameAr;
  final String userNameEn;
  final String userInitial;

  const DeliveryScopeModel({
    required this.tenantId,
    required this.companyId,
    required this.userNameAr,
    required this.userNameEn,
    required this.userInitial,
  });

  String userName(DeliveryLanguage lang) =>
      lang == DeliveryLanguage.ar ? userNameAr : userNameEn;
}

class DeliveryNavItemModel {
  final String id;
  final String section;
  final String titleAr;
  final String titleEn;
  final IconData icon;
  final bool isActive;
  final bool isDisabled;

  const DeliveryNavItemModel({
    required this.id,
    required this.section,
    required this.titleAr,
    required this.titleEn,
    required this.icon,
    this.isActive = false,
    this.isDisabled = false,
  });

  String title(DeliveryLanguage lang) =>
      lang == DeliveryLanguage.ar ? titleAr : titleEn;
}

class DeliveryHistoryModel {
  final String deliveryNumber;
  final String orderNumber;
  final String deliveryDate;
  final int lineCount;
  final DeliveryRecordStatus status;

  const DeliveryHistoryModel({
    required this.deliveryNumber,
    required this.orderNumber,
    required this.deliveryDate,
    required this.lineCount,
    this.status = DeliveryRecordStatus.recordedFinal,
  });
}

class DeliveryLineInputModel {
  final String sku;
  final String nameAr;
  final String nameEn;
  final int orderedQty;
  final int previouslyDeliveredQty;
  final int deliverNowQty;

  const DeliveryLineInputModel({
    required this.sku,
    required this.nameAr,
    required this.nameEn,
    required this.orderedQty,
    required this.previouslyDeliveredQty,
    required this.deliverNowQty,
  });

  int get remainingQty => orderedQty - previouslyDeliveredQty;

  bool get isValid => deliverNowQty >= 0 && deliverNowQty <= remainingQty;

  String name(DeliveryLanguage lang) =>
      lang == DeliveryLanguage.ar ? nameAr : nameEn;

  DeliveryLineInputModel copyWith({
    int? previouslyDeliveredQty,
    int? deliverNowQty,
  }) {
    return DeliveryLineInputModel(
      sku: sku,
      nameAr: nameAr,
      nameEn: nameEn,
      orderedQty: orderedQty,
      previouslyDeliveredQty:
          previouslyDeliveredQty ?? this.previouslyDeliveredQty,
      deliverNowQty: deliverNowQty ?? this.deliverNowQty,
    );
  }
}

class ConfirmedOrderDeliveryContext {
  final String orderNumber;
  final String customerNameAr;
  final String customerNameEn;
  final String deliveryDate;
  final List<DeliveryLineInputModel> lines;

  const ConfirmedOrderDeliveryContext({
    required this.orderNumber,
    required this.customerNameAr,
    required this.customerNameEn,
    required this.deliveryDate,
    required this.lines,
  });

  String customerName(DeliveryLanguage lang) =>
      lang == DeliveryLanguage.ar ? customerNameAr : customerNameEn;

  bool get allLinesValid => lines.every((l) => l.isValid);

  bool get hasAnyQuantityToDeliver => lines.any((l) => l.deliverNowQty > 0);

  bool get canSubmit => allLinesValid && hasAnyQuantityToDeliver;

  ConfirmedOrderDeliveryContext copyWith({
    String? deliveryDate,
    List<DeliveryLineInputModel>? lines,
  }) {
    return ConfirmedOrderDeliveryContext(
      orderNumber: orderNumber,
      customerNameAr: customerNameAr,
      customerNameEn: customerNameEn,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      lines: lines ?? this.lines,
    );
  }
}

class DeliveryRecordingData {
  final DeliveryScopeModel scope;
  final List<DeliveryNavItemModel> navItems;
  final List<DeliveryHistoryModel> deliveries;
  final ConfirmedOrderDeliveryContext activeOrder;

  const DeliveryRecordingData({
    required this.scope,
    required this.navItems,
    required this.deliveries,
    required this.activeOrder,
  });

  factory DeliveryRecordingData.sample() {
    return const DeliveryRecordingData(
      scope: DeliveryScopeModel(
        tenantId: 'tenant-01',
        companyId: 'comp-ye-01',
        userNameAr: 'مدير المبيعات',
        userNameEn: 'Sales Manager',
        userInitial: 'م',
      ),
      navItems: [
        DeliveryNavItemModel(
          id: 'reports',
          section: 'ready',
          titleAr: 'التقارير والعمليات',
          titleEn: 'Reports & Ops',
          icon: Icons.bar_chart_outlined,
        ),
        DeliveryNavItemModel(
          id: 'catalog',
          section: 'ready',
          titleAr: 'كتالوج المنتجات',
          titleEn: 'Product Catalog',
          icon: Icons.inventory_2_outlined,
        ),
        DeliveryNavItemModel(
          id: 'pricing',
          section: 'ready',
          titleAr: 'محاكي التسعير',
          titleEn: 'Pricing Simulator',
          icon: Icons.calculate_outlined,
        ),
        DeliveryNavItemModel(
          id: 'customers',
          section: 'commerce',
          titleAr: 'العملاء',
          titleEn: 'Customers',
          icon: Icons.group_outlined,
        ),
        DeliveryNavItemModel(
          id: 'quotations',
          section: 'commerce',
          titleAr: 'عروض الأسعار',
          titleEn: 'Quotations',
          icon: Icons.request_quote_outlined,
        ),
        DeliveryNavItemModel(
          id: 'orders',
          section: 'commerce',
          titleAr: 'أوامر البيع',
          titleEn: 'Sales Orders',
          icon: Icons.shopping_cart_outlined,
        ),
        DeliveryNavItemModel(
          id: 'deliveries',
          section: 'commerce',
          titleAr: 'التسليمات',
          titleEn: 'Deliveries',
          icon: Icons.local_shipping_outlined,
          isActive: true,
        ),
        DeliveryNavItemModel(
          id: 'invoices',
          section: 'commerce',
          titleAr: 'الفواتير',
          titleEn: 'Invoices',
          icon: Icons.receipt_long_outlined,
          isDisabled: true,
        ),
        DeliveryNavItemModel(
          id: 'payments',
          section: 'commerce',
          titleAr: 'المدفوعات',
          titleEn: 'Payments',
          icon: Icons.payments_outlined,
          isDisabled: true,
        ),
        DeliveryNavItemModel(
          id: 'returns',
          section: 'commerce',
          titleAr: 'المرتجعات',
          titleEn: 'Returns',
          icon: Icons.assignment_return_outlined,
          isDisabled: true,
        ),
      ],
      deliveries: [
        DeliveryHistoryModel(
          deliveryNumber: 'DEL-2026-00094',
          orderNumber: 'SO-2026-00181',
          deliveryDate: '2026-12-09',
          lineCount: 2,
        ),
        DeliveryHistoryModel(
          deliveryNumber: 'DEL-2026-00091',
          orderNumber: 'SO-2026-00174',
          deliveryDate: '2026-12-06',
          lineCount: 4,
        ),
      ],
      activeOrder: ConfirmedOrderDeliveryContext(
        orderNumber: 'SO-2026-00181',
        customerNameAr: 'مؤسسة الأفق للتوريدات الصناعية',
        customerNameEn: 'Al-Ufuq Industrial Supplies Est.',
        deliveryDate: '2026-12-10',
        lines: [
          DeliveryLineInputModel(
            sku: 'SKU-1042',
            nameAr: 'وحدة تحكم صناعية قياسية',
            nameEn: 'Standard Industrial Controller',
            orderedQty: 10,
            previouslyDeliveredQty: 6,
            deliverNowQty: 4,
          ),
          DeliveryLineInputModel(
            sku: 'SKU-3018',
            nameAr: 'قاطع كهربائي ثلاثي الطور',
            nameEn: 'Three-Phase Circuit Breaker',
            orderedQty: 20,
            previouslyDeliveredQty: 12,
            deliverNowQty: 5,
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 3. MAIN SCREEN (Stateful Container)
// ============================================================================

class DeliveryRecordingScreen extends StatefulWidget {
  final DeliveryRecordingData data;
  final bool initialDarkMode;
  final DeliveryLanguage initialLanguage;
  final ValueChanged<DeliveryHistoryModel>? onDeliveryRecorded;
  final ValueChanged<String>? onNavigate;

  const DeliveryRecordingScreen({
    super.key,
    required this.data,
    this.initialDarkMode = false,
    this.initialLanguage = DeliveryLanguage.ar,
    this.onDeliveryRecorded,
    this.onNavigate,
  });

  @override
  State<DeliveryRecordingScreen> createState() =>
      _DeliveryRecordingScreenState();
}

class _DeliveryRecordingScreenState extends State<DeliveryRecordingScreen> {
  late bool _isDarkMode;
  late DeliveryLanguage _language;
  late bool _isSidebarOpen;
  late List<DeliveryHistoryModel> _deliveries;
  late ConfirmedOrderDeliveryContext _activeOrder;
  late TextEditingController _deliveryDateController;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.initialDarkMode;
    _language = widget.initialLanguage;
    _isSidebarOpen = true;
    _deliveries = List<DeliveryHistoryModel>.from(widget.data.deliveries);
    _activeOrder = widget.data.activeOrder;
    _deliveryDateController = TextEditingController(
      text: _activeOrder.deliveryDate,
    );
  }

  @override
  void dispose() {
    _deliveryDateController.dispose();
    super.dispose();
  }

  DeliveryPalette get _palette =>
      _isDarkMode ? DeliveryPalette.dark : DeliveryPalette.light;

  bool get _isAr => _language == DeliveryLanguage.ar;

  void _updateLineQuantity(int index, int newQty) {
    final List<DeliveryLineInputModel> updatedLines =
        List<DeliveryLineInputModel>.from(_activeOrder.lines);
    updatedLines[index] = updatedLines[index].copyWith(deliverNowQty: newQty);
    setState(() {
      _activeOrder = _activeOrder.copyWith(lines: updatedLines);
    });
  }

  Future<void> _openConfirmationModal() async {
    if (!_activeOrder.canSubmit || _isSubmitting) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      barrierColor: _isDarkMode
          ? const Color(0xCC0D1117)
          : const Color(0x801F2328),
      builder: (BuildContext dialogContext) {
        return Directionality(
          textDirection: _isAr ? TextDirection.rtl : TextDirection.ltr,
          child: DeliveryConfirmationDialog(
            palette: _palette,
            language: _language,
            orderNumber: _activeOrder.orderNumber,
          ),
        );
      },
    );

    if (confirmed == true && mounted) {
      setState(() => _isSubmitting = true);
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;

      final int deliveredLineCount = _activeOrder.lines
          .where((l) => l.deliverNowQty > 0)
          .length;

      final DeliveryHistoryModel newRecord = DeliveryHistoryModel(
        deliveryNumber: 'DEL-2026-00095',
        orderNumber: _activeOrder.orderNumber,
        deliveryDate: _deliveryDateController.text.trim().isEmpty
            ? _activeOrder.deliveryDate
            : _deliveryDateController.text.trim(),
        lineCount: deliveredLineCount,
      );

      final List<DeliveryLineInputModel> nextLines = _activeOrder.lines
          .map(
            (l) => l.copyWith(
              previouslyDeliveredQty:
                  l.previouslyDeliveredQty + l.deliverNowQty,
              deliverNowQty: 0,
            ),
          )
          .toList();

      setState(() {
        _deliveries.insert(0, newRecord);
        _activeOrder = _activeOrder.copyWith(lines: nextLines);
        _isSubmitting = false;
      });

      widget.onDeliveryRecorded?.call(newRecord);
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: _palette.onSurface,
          behavior: SnackBarBehavior.floating,
          content: Text(
            _isAr
                ? 'تم تسجيل التسليم ${newRecord.deliveryNumber} بشكل نهائي.'
                : 'Delivery ${newRecord.deliveryNumber} permanently recorded.',
            style: DeliveryTypography.body(_palette.surface),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final DeliveryPalette p = _palette;
    final bool isWide = MediaQuery.of(context).size.width >= 1024;

    return Directionality(
      textDirection: _isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: p.canvas,
        body: Column(
          children: [
            DeliveryTopUtilityBar(
              palette: p,
              language: _language,
              isDarkMode: _isDarkMode,
              isSidebarOpen: _isSidebarOpen,
              scope: widget.data.scope,
              onToggleSidebar: () {
                setState(() => _isSidebarOpen = !_isSidebarOpen);
              },
              onLanguageChanged: (DeliveryLanguage lang) {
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
                    DeliveryNavigationSidebar(
                      palette: p,
                      language: _language,
                      items: widget.data.navItems,
                      onItemTap: (DeliveryNavItemModel item) {
                        if (item.isDisabled) return;
                        widget.onNavigate?.call(item.id);
                      },
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(DeliverySpacing.xl),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1440),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                _isAr
                                    ? 'تسجيل التسليمات'
                                    : 'Delivery Recording',
                                style: DeliveryTypography.display(p.onSurface),
                              ),
                              const SizedBox(height: DeliverySpacing.lg),
                              DeliveriesHistoryTable(
                                palette: p,
                                language: _language,
                                deliveries: _deliveries,
                              ),
                              const SizedBox(height: DeliverySpacing.lg),
                              OrderDeliveryContextHeader(
                                palette: p,
                                language: _language,
                                order: _activeOrder,
                                dateController: _deliveryDateController,
                              ),
                              const SizedBox(height: DeliverySpacing.lg),
                              DeliveryImmutabilityBanner(
                                palette: p,
                                language: _language,
                              ),
                              const SizedBox(height: DeliverySpacing.lg),
                              DeliveryLinesGrid(
                                palette: p,
                                language: _language,
                                lines: _activeOrder.lines,
                                onQuantityChanged: _updateLineQuantity,
                              ),
                              const SizedBox(height: DeliverySpacing.lg),
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: DeliveryActionButton(
                                  palette: p,
                                  variant: DeliveryButtonVariant.primary,
                                  icon: Icons.local_shipping_outlined,
                                  label: _isAr
                                      ? 'تسجيل التسليم'
                                      : 'Record Delivery',
                                  isLoading: _isSubmitting,
                                  isDisabled: !_activeOrder.canSubmit,
                                  onTap: _openConfirmationModal,
                                ),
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

class DeliveryTopUtilityBar extends StatelessWidget {
  final DeliveryPalette palette;
  final DeliveryLanguage language;
  final bool isDarkMode;
  final bool isSidebarOpen;
  final DeliveryScopeModel scope;
  final VoidCallback onToggleSidebar;
  final ValueChanged<DeliveryLanguage> onLanguageChanged;
  final VoidCallback onToggleTheme;

  const DeliveryTopUtilityBar({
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

  bool get _isAr => language == DeliveryLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final bool showUserName = MediaQuery.of(context).size.width >= 640;

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: DeliverySpacing.lg),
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
                DeliveryIconButton(
                  palette: palette,
                  icon: Icons.menu,
                  tooltip: _isAr
                      ? 'طي أو توسيع القائمة الجانبية'
                      : 'Toggle navigation sidebar',
                  onTap: onToggleSidebar,
                ),
                const SizedBox(width: DeliverySpacing.md),
                Flexible(
                  child: Text(
                    _isAr
                        ? 'نظام المبيعات والتدفق النقدي'
                        : 'Sales & Cashflow System',
                    style: DeliveryTypography.heading(palette.onSurface),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: DeliverySpacing.md),
                if (MediaQuery.of(context).size.width >= 900)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: DeliverySpacing.md,
                      vertical: DeliverySpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: palette.subtle,
                      borderRadius: BorderRadius.circular(DeliveryRadii.pill),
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
                        const SizedBox(width: DeliverySpacing.xs),
                        Text(
                          _isAr ? 'المستأجر: ' : 'Tenant: ',
                          style: DeliveryTypography.caption(
                            palette.onSurfaceSecondary,
                          ),
                        ),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            scope.tenantId,
                            style: DeliveryTypography.numeric(
                              palette.onSurface,
                              fontSize: 12,
                              weight: FontWeight.w400,
                            ),
                          ),
                        ),
                        Text(
                          _isAr ? ' · الشركة: ' : ' · Company: ',
                          style: DeliveryTypography.caption(
                            palette.onSurfaceSecondary,
                          ),
                        ),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            scope.companyId,
                            style: DeliveryTypography.numeric(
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
              const SizedBox(width: DeliverySpacing.md),
              DeliveryIconButton(
                palette: palette,
                icon: isDarkMode
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                tooltip: _isAr
                    ? 'تبديل المظهر الفاتح والداكن'
                    : 'Toggle Light/Dark theme',
                onTap: onToggleTheme,
              ),
              const SizedBox(width: DeliverySpacing.md),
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
  final DeliveryPalette palette;
  final DeliveryLanguage language;
  final ValueChanged<DeliveryLanguage> onChanged;

  const _LanguageTogglePill({
    required this.palette,
    required this.language,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(DeliverySpacing.xs),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(DeliveryRadii.pill),
        border: Border.all(color: palette.borderControl, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LanguageOption(
            palette: palette,
            label: 'العربية',
            isSelected: language == DeliveryLanguage.ar,
            onTap: () => onChanged(DeliveryLanguage.ar),
          ),
          _LanguageOption(
            palette: palette,
            label: 'English',
            isSelected: language == DeliveryLanguage.en,
            onTap: () => onChanged(DeliveryLanguage.en),
          ),
        ],
      ),
    );
  }
}

class _LanguageOption extends StatefulWidget {
  final DeliveryPalette palette;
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
          duration: DeliveryMotion.stateChange,
          curve: DeliveryMotion.stateCurve,
          padding: const EdgeInsets.symmetric(
            horizontal: DeliverySpacing.md,
            vertical: DeliverySpacing.xs,
          ),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? widget.palette.surface
                : Colors.transparent,
            borderRadius: BorderRadius.circular(DeliveryRadii.pill),
            border: widget.isSelected
                ? Border.all(color: widget.palette.borderDefault, width: 1)
                : null,
          ),
          child: Text(
            widget.label,
            style: DeliveryTypography.label(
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
  final DeliveryPalette palette;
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
        duration: DeliveryMotion.stateChange,
        curve: DeliveryMotion.stateCurve,
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsets.symmetric(
          horizontal: DeliverySpacing.sm,
          vertical: DeliverySpacing.xs,
        ),
        decoration: BoxDecoration(
          color: _hovered ? widget.palette.subtle : widget.palette.surface,
          borderRadius: BorderRadius.circular(DeliveryRadii.control),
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
                borderRadius: BorderRadius.circular(DeliveryRadii.pill),
              ),
              child: Text(
                widget.initial,
                style: DeliveryTypography.caption(
                  widget.palette.onInfo,
                  weight: FontWeight.w500,
                ),
              ),
            ),
            if (widget.showName) ...[
              const SizedBox(width: DeliverySpacing.sm),
              Text(
                widget.name,
                style: DeliveryTypography.label(widget.palette.onSurface),
              ),
            ],
            const SizedBox(width: DeliverySpacing.sm),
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

class DeliveryNavigationSidebar extends StatelessWidget {
  final DeliveryPalette palette;
  final DeliveryLanguage language;
  final List<DeliveryNavItemModel> items;
  final ValueChanged<DeliveryNavItemModel> onItemTap;

  const DeliveryNavigationSidebar({
    super.key,
    required this.palette,
    required this.language,
    required this.items,
    required this.onItemTap,
  });

  bool get _isAr => language == DeliveryLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final List<DeliveryNavItemModel> readyItems = items
        .where((i) => i.section == 'ready')
        .toList();
    final List<DeliveryNavItemModel> commerceItems = items
        .where((i) => i.section == 'commerce')
        .toList();

    return Container(
      width: 250,
      padding: const EdgeInsets.all(DeliverySpacing.md),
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
              horizontal: DeliverySpacing.md,
              vertical: DeliverySpacing.xs,
            ),
            child: Text(
              _isAr ? 'النطاق التشغيلي الجاهز' : 'Operational Scope',
              style: DeliveryTypography.caption(palette.onSurfaceSecondary),
            ),
          ),
          const SizedBox(height: DeliverySpacing.xs),
          ...readyItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: DeliverySpacing.xs),
              child: _SidebarNavTile(
                palette: palette,
                language: language,
                item: item,
                onTap: () => onItemTap(item),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: DeliverySpacing.md),
            child: Divider(
              height: 1,
              thickness: 1,
              color: palette.borderDefault,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DeliverySpacing.md,
              vertical: DeliverySpacing.xs,
            ),
            child: Text(
              _isAr ? 'العمليات التجارية' : 'Commercial Operations',
              style: DeliveryTypography.caption(palette.onSurfaceSecondary),
            ),
          ),
          const SizedBox(height: DeliverySpacing.xs),
          ...commerceItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: DeliverySpacing.xs),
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
  final DeliveryPalette palette;
  final DeliveryLanguage language;
  final DeliveryNavItemModel item;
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
          duration: DeliveryMotion.stateChange,
          curve: DeliveryMotion.stateCurve,
          constraints: BoxConstraints(minHeight: isDisabled ? 32 : 36),
          padding: EdgeInsets.symmetric(
            horizontal: DeliverySpacing.md,
            vertical: isDisabled ? DeliverySpacing.xs : DeliverySpacing.sm,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(DeliveryRadii.control),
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
              const SizedBox(width: DeliverySpacing.md),
              Expanded(
                child: Text(
                  widget.item.title(widget.language),
                  style: DeliveryTypography.label(textColor),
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
// 5. DELIVERIES HISTORY TABLE
// ============================================================================

class DeliveriesHistoryTable extends StatelessWidget {
  final DeliveryPalette palette;
  final DeliveryLanguage language;
  final List<DeliveryHistoryModel> deliveries;

  const DeliveriesHistoryTable({
    super.key,
    required this.palette,
    required this.language,
    required this.deliveries,
  });

  bool get _isAr => language == DeliveryLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(DeliveryRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 900),
          child: Table(
            columnWidths: const {
              0: FlexColumnWidth(1.5),
              1: FlexColumnWidth(1.5),
              2: FlexColumnWidth(1.3),
              3: FlexColumnWidth(1.0),
              4: FlexColumnWidth(1.4),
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
                    label: _isAr ? 'رقم التسليم' : 'Delivery #',
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'رقم أمر البيع' : 'Sales Order #',
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'تاريخ التسليم' : 'Delivery Date',
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'عدد السطور' : 'Lines',
                    alignEnd: true,
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'الحالة' : 'Status',
                  ),
                ],
              ),
              ...List<TableRow>.generate(deliveries.length, (int index) {
                final DeliveryHistoryModel item = deliveries[index];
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
                          item.deliveryNumber,
                          style: DeliveryTypography.numeric(palette.onSurface),
                        ),
                      ),
                    ),
                    _DataCell(
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          item.orderNumber,
                          style: DeliveryTypography.numeric(palette.onSurface),
                        ),
                      ),
                    ),
                    _DataCell(
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          item.deliveryDate,
                          style: DeliveryTypography.numeric(
                            palette.onSurfaceSecondary,
                          ),
                        ),
                      ),
                    ),
                    _DataCell(
                      alignEnd: true,
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '${item.lineCount}',
                          style: DeliveryTypography.numeric(palette.onSurface),
                        ),
                      ),
                    ),
                    _DataCell(
                      child: DeliveryStatusBadge(
                        palette: palette,
                        icon: Icons.lock_outline,
                        label: _isAr ? 'مُسجّل (نهائي)' : 'Recorded (Final)',
                        useLabelSize: false,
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
  final DeliveryPalette palette;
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
        horizontal: DeliverySpacing.md,
        vertical: DeliverySpacing.sm,
      ),
      child: Align(
        alignment: alignEnd
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: Text(label, style: DeliveryTypography.label(palette.onSurface)),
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
        horizontal: DeliverySpacing.md,
        vertical: DeliverySpacing.xs,
      ),
      alignment: alignEnd
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: child,
    );
  }
}

// ============================================================================
// 6. ORDER CONTEXT HEADER, IMMUTABILITY BANNER & DELIVERY LINES GRID
// ============================================================================

class OrderDeliveryContextHeader extends StatelessWidget {
  final DeliveryPalette palette;
  final DeliveryLanguage language;
  final ConfirmedOrderDeliveryContext order;
  final TextEditingController dateController;

  const OrderDeliveryContextHeader({
    super.key,
    required this.palette,
    required this.language,
    required this.order,
    required this.dateController,
  });

  bool get _isAr => language == DeliveryLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final bool isThreeCol = MediaQuery.of(context).size.width >= 768;

    final Widget orderCol = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _isAr ? 'رقم أمر البيع المؤكد' : 'Confirmed Sales Order #',
          style: DeliveryTypography.caption(palette.onSurfaceSecondary),
        ),
        const SizedBox(height: DeliverySpacing.xs),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: DeliverySpacing.sm,
          children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                order.orderNumber,
                style: DeliveryTypography.heading(
                  palette.onSurface,
                  numeric: true,
                ),
              ),
            ),
            DeliveryStatusBadge(
              palette: palette,
              icon: Icons.check_circle_outline,
              label: _isAr ? 'مؤكد' : 'Confirmed',
              useLabelSize: false,
            ),
          ],
        ),
      ],
    );

    final Widget customerCol = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _isAr ? 'العميل' : 'Customer',
          style: DeliveryTypography.caption(palette.onSurfaceSecondary),
        ),
        const SizedBox(height: DeliverySpacing.xs),
        Text(
          order.customerName(language),
          style: DeliveryTypography.body(
            palette.onSurface,
            weight: FontWeight.w500,
          ),
        ),
      ],
    );

    final Widget dateCol = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _isAr ? 'تاريخ التسليم' : 'Delivery Date',
          style: DeliveryTypography.label(palette.onSurface),
        ),
        const SizedBox(height: DeliverySpacing.xs),
        Directionality(
          textDirection: TextDirection.ltr,
          child: TextField(
            controller: dateController,
            style: DeliveryTypography.numeric(palette.onSurface),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: DeliverySpacing.md,
                vertical: DeliverySpacing.sm,
              ),
              filled: true,
              fillColor: palette.surface,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(DeliveryRadii.control),
                borderSide: BorderSide(color: palette.borderControl, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(DeliveryRadii.control),
                borderSide: BorderSide(color: palette.focusRing, width: 2),
              ),
            ),
          ),
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(DeliverySpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(DeliveryRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: isThreeCol
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: orderCol),
                const SizedBox(width: DeliverySpacing.lg),
                Expanded(child: customerCol),
                const SizedBox(width: DeliverySpacing.lg),
                Expanded(child: dateCol),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                orderCol,
                const SizedBox(height: DeliverySpacing.lg),
                customerCol,
                const SizedBox(height: DeliverySpacing.lg),
                dateCol,
              ],
            ),
    );
  }
}

class DeliveryImmutabilityBanner extends StatelessWidget {
  final DeliveryPalette palette;
  final DeliveryLanguage language;

  const DeliveryImmutabilityBanner({
    super.key,
    required this.palette,
    required this.language,
  });

  bool get _isAr => language == DeliveryLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(DeliverySpacing.md),
      decoration: BoxDecoration(
        color: palette.warning,
        borderRadius: BorderRadius.circular(DeliveryRadii.card),
        border: Border.all(
          color: palette.onWarning.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, size: 20, color: palette.onWarning),
          const SizedBox(width: DeliverySpacing.md),
          Expanded(
            child: Text(
              _isAr
                  ? 'تنبيه: سجل التسليم غير قابل للتعديل أو الحذف بعد الحفظ.'
                  : 'Warning: Delivery records cannot be edited or deleted once saved.',
              style: DeliveryTypography.body(
                palette.onWarning,
                weight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DeliveryLinesGrid extends StatelessWidget {
  final DeliveryPalette palette;
  final DeliveryLanguage language;
  final List<DeliveryLineInputModel> lines;
  final void Function(int index, int value) onQuantityChanged;

  const DeliveryLinesGrid({
    super.key,
    required this.palette,
    required this.language,
    required this.lines,
    required this.onQuantityChanged,
  });

  bool get _isAr => language == DeliveryLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(DeliveryRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 880),
          child: Table(
            columnWidths: const {
              0: FlexColumnWidth(2.4),
              1: FlexColumnWidth(1.1),
              2: FlexColumnWidth(1.1),
              3: FlexColumnWidth(1.0),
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
                    label: _isAr ? 'الصنف' : 'Item',
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'الكمية المطلوبة' : 'Ordered Qty',
                    alignEnd: true,
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'المُسلّم سابقًا' : 'Prev. Delivered',
                    alignEnd: true,
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'المتبقي' : 'Remaining',
                    alignEnd: true,
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'الكمية المُسلّمة الآن' : 'Deliver Now',
                    alignEnd: true,
                  ),
                ],
              ),
              ...List<TableRow>.generate(lines.length, (int index) {
                final DeliveryLineInputModel line = lines[index];
                return TableRow(
                  decoration: BoxDecoration(
                    color: index.isOdd
                        ? palette.subtle.withValues(alpha: 0.4)
                        : palette.surface,
                  ),
                  children: [
                    _DataCell(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '${line.name(language)} (',
                            style: DeliveryTypography.body(palette.onSurface),
                          ),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              line.sku,
                              style: DeliveryTypography.numeric(
                                palette.onSurface,
                              ),
                            ),
                          ),
                          Text(
                            ')',
                            style: DeliveryTypography.body(palette.onSurface),
                          ),
                        ],
                      ),
                    ),
                    _DataCell(
                      alignEnd: true,
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '${line.orderedQty}',
                          style: DeliveryTypography.numeric(palette.onSurface),
                        ),
                      ),
                    ),
                    _DataCell(
                      alignEnd: true,
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '${line.previouslyDeliveredQty}',
                          style: DeliveryTypography.numeric(
                            palette.onSurfaceSecondary,
                          ),
                        ),
                      ),
                    ),
                    _DataCell(
                      alignEnd: true,
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '${line.remainingQty}',
                          style: DeliveryTypography.numeric(
                            palette.onSurface,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    _DataCell(
                      alignEnd: true,
                      child: DeliveryQuantityInput(
                        palette: palette,
                        initialValue: line.deliverNowQty,
                        maxAllowed: line.remainingQty,
                        isValid: line.isValid,
                        onChanged: (int val) => onQuantityChanged(index, val),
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

class DeliveryQuantityInput extends StatefulWidget {
  final DeliveryPalette palette;
  final int initialValue;
  final int maxAllowed;
  final bool isValid;
  final ValueChanged<int> onChanged;

  const DeliveryQuantityInput({
    super.key,
    required this.palette,
    required this.initialValue,
    required this.maxAllowed,
    required this.isValid,
    required this.onChanged,
  });

  @override
  State<DeliveryQuantityInput> createState() => _DeliveryQuantityInputState();
}

class _DeliveryQuantityInputState extends State<DeliveryQuantityInput> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.initialValue}');
  }

  @override
  void didUpdateWidget(covariant DeliveryQuantityInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue &&
        int.tryParse(_controller.text) != widget.initialValue) {
      _controller.text = '${widget.initialValue}';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DeliveryPalette p = widget.palette;
    final bool hasError = !widget.isValid;

    return SizedBox(
      width: 100,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: TextField(
          controller: _controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          textAlign: TextAlign.end,
          onChanged: (String text) {
            final int parsed = int.tryParse(text) ?? 0;
            widget.onChanged(parsed);
          },
          style: DeliveryTypography.numeric(
            hasError ? p.onDanger : p.onSurface,
          ),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: DeliverySpacing.sm,
              vertical: DeliverySpacing.xs,
            ),
            filled: true,
            fillColor: hasError ? p.danger : p.surface,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(DeliveryRadii.control),
              borderSide: BorderSide(
                color: hasError ? p.onDanger : p.borderControl,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(DeliveryRadii.control),
              borderSide: BorderSide(
                color: hasError ? p.onDanger : p.focusRing,
                width: 2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 7. CONFIRMATION MODAL & REUSABLE BADGES / BUTTONS
// ============================================================================

class DeliveryConfirmationDialog extends StatelessWidget {
  final DeliveryPalette palette;
  final DeliveryLanguage language;
  final String orderNumber;

  const DeliveryConfirmationDialog({
    super.key,
    required this.palette,
    required this.language,
    required this.orderNumber,
  });

  bool get _isAr => language == DeliveryLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DeliveryRadii.card),
        side: BorderSide(color: palette.borderDefault, width: 1),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(DeliverySpacing.xl),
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
                      color: palette.warning,
                      borderRadius: BorderRadius.circular(DeliveryRadii.pill),
                    ),
                    child: Icon(
                      Icons.warning_amber_rounded,
                      size: 20,
                      color: palette.onWarning,
                    ),
                  ),
                  const SizedBox(width: DeliverySpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isAr
                              ? 'تأكيد تسجيل التسليم النهائي'
                              : 'Confirm Final Delivery Recording',
                          style: DeliveryTypography.heading(palette.onSurface),
                        ),
                        const SizedBox(height: DeliverySpacing.xs),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              _isAr
                                  ? 'سيتم حفظ سجل التسليم لأمر البيع '
                                  : 'The delivery record for sales order ',
                              style: DeliveryTypography.body(
                                palette.onSurfaceSecondary,
                              ),
                            ),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                orderNumber,
                                style: DeliveryTypography.numeric(
                                  palette.onSurface,
                                ),
                              ),
                            ),
                            Text(
                              _isAr
                                  ? ' بشكل نهائي غير قابل للتعديل أو الحذف.'
                                  : ' will be permanently saved and cannot be edited or deleted.',
                              style: DeliveryTypography.body(
                                palette.onSurfaceSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: DeliverySpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  DeliveryActionButton(
                    palette: palette,
                    variant: DeliveryButtonVariant.secondary,
                    label: _isAr ? 'إلغاء' : 'Cancel',
                    onTap: () => Navigator.of(context).pop(false),
                  ),
                  const SizedBox(width: DeliverySpacing.sm),
                  DeliveryActionButton(
                    palette: palette,
                    variant: DeliveryButtonVariant.primary,
                    label: _isAr
                        ? 'تأكيد التسليم النهائي'
                        : 'Confirm Final Delivery',
                    onTap: () => Navigator.of(context).pop(true),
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

class DeliveryStatusBadge extends StatelessWidget {
  final DeliveryPalette palette;
  final IconData icon;
  final String label;
  final bool useLabelSize;

  const DeliveryStatusBadge({
    super.key,
    required this.palette,
    required this.icon,
    required this.label,
    this.useLabelSize = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DeliverySpacing.md,
        vertical: DeliverySpacing.xs,
      ),
      decoration: BoxDecoration(
        color: palette.success,
        borderRadius: BorderRadius.circular(DeliveryRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: palette.onSuccess),
          const SizedBox(width: DeliverySpacing.xs),
          Text(
            label,
            style: useLabelSize
                ? DeliveryTypography.label(palette.onSuccess)
                : DeliveryTypography.caption(palette.onSuccess),
          ),
        ],
      ),
    );
  }
}

enum DeliveryButtonVariant { primary, secondary }

class DeliveryActionButton extends StatefulWidget {
  final DeliveryPalette palette;
  final DeliveryButtonVariant variant;
  final IconData? icon;
  final String label;
  final VoidCallback onTap;
  final bool isDisabled;
  final bool isLoading;

  const DeliveryActionButton({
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
  State<DeliveryActionButton> createState() => _DeliveryActionButtonState();
}

class _DeliveryActionButtonState extends State<DeliveryActionButton> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final bool effectiveDisabled = widget.isDisabled || widget.isLoading;
    final DeliveryPalette p = widget.palette;

    final Color bg = widget.variant == DeliveryButtonVariant.primary
        ? (effectiveDisabled
              ? p.primary.withValues(alpha: 0.5)
              : (_pressed
                    ? p.primary.withValues(alpha: 0.82)
                    : (_hovered
                          ? p.primary.withValues(alpha: 0.9)
                          : p.primary)))
        : (_hovered || _pressed ? p.subtle : p.surface);

    final Color fg = widget.variant == DeliveryButtonVariant.primary
        ? p.onPrimary
        : (effectiveDisabled ? p.onSurfaceSecondary : p.onSurface);

    final Color borderColor = widget.variant == DeliveryButtonVariant.primary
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
            duration: DeliveryMotion.stateChange,
            curve: DeliveryMotion.stateCurve,
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(
              horizontal: DeliverySpacing.xl,
              vertical: DeliverySpacing.sm,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(DeliveryRadii.control),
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
                  const SizedBox(width: DeliverySpacing.sm),
                ] else if (widget.icon != null) ...[
                  Icon(widget.icon, size: 18, color: fg),
                  const SizedBox(width: DeliverySpacing.sm),
                ],
                Text(widget.label, style: DeliveryTypography.label(fg)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DeliveryIconButton extends StatefulWidget {
  final DeliveryPalette palette;
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const DeliveryIconButton({
    super.key,
    required this.palette,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  State<DeliveryIconButton> createState() => _DeliveryIconButtonState();
}

class _DeliveryIconButtonState extends State<DeliveryIconButton> {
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
              duration: DeliveryMotion.stateChange,
              curve: DeliveryMotion.stateCurve,
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _hovered
                    ? widget.palette.subtle
                    : widget.palette.surface,
                borderRadius: BorderRadius.circular(DeliveryRadii.control),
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
