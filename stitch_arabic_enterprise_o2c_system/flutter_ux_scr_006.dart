import 'dart:async';
import 'package:flutter/material.dart';

// ============================================================================
// 1. DESIGN SYSTEM TOKENS (WCAG 2.2 AA — Light & Dark Modes)
//    Note: Per DESIGN.md, this system uses flat neutral surfaces and 1px
//    borders with zero decorative gradients.
// ============================================================================

class SalesOrdersPalette {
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

  const SalesOrdersPalette({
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

  static const SalesOrdersPalette light = SalesOrdersPalette(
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

  static const SalesOrdersPalette dark = SalesOrdersPalette(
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

class SalesOrdersSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class SalesOrdersRadii {
  static const double control = 6;
  static const double card = 6;
  static const double pill = 9999;
}

class SalesOrdersMotion {
  static const Duration stateChange = Duration(milliseconds: 100);
  static const Duration surfaceEnter = Duration(milliseconds: 180);
  static const Duration surfaceExit = Duration(milliseconds: 150);
  static const Curve stateCurve = Curves.easeOut;
}

class SalesOrdersTypography {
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

enum SalesOrdersLanguage { ar, en }

enum OrderStatus { pendingApproval, confirmed, cancelled }

enum DeliveryStatus { notStarted, partial, completed }

enum InvoicingStatus { unbilled, partial, invoiced }

enum PaymentStatus { unpaid, partial, paid }

enum ApprovalType { discount, credit }

enum ApprovalStatus { pending, blockedBySoD, approved }

class SalesOrdersScopeModel {
  final String tenantId;
  final String companyId;
  final String userNameAr;
  final String userNameEn;
  final String userInitial;

  const SalesOrdersScopeModel({
    required this.tenantId,
    required this.companyId,
    required this.userNameAr,
    required this.userNameEn,
    required this.userInitial,
  });

  String userName(SalesOrdersLanguage lang) =>
      lang == SalesOrdersLanguage.ar ? userNameAr : userNameEn;
}

class SalesOrdersNavItemModel {
  final String id;
  final String section;
  final String titleAr;
  final String titleEn;
  final IconData icon;
  final bool isActive;
  final bool isDisabled;

  const SalesOrdersNavItemModel({
    required this.id,
    required this.section,
    required this.titleAr,
    required this.titleEn,
    required this.icon,
    this.isActive = false,
    this.isDisabled = false,
  });

  String title(SalesOrdersLanguage lang) =>
      lang == SalesOrdersLanguage.ar ? titleAr : titleEn;
}

class SalesOrderLineModel {
  final String sku;
  final String nameAr;
  final String nameEn;
  final int quantity;
  final double unitPrice;
  final double taxAmount;
  final double lineTotal;
  final String currency;

  const SalesOrderLineModel({
    required this.sku,
    required this.nameAr,
    required this.nameEn,
    required this.quantity,
    required this.unitPrice,
    required this.taxAmount,
    required this.lineTotal,
    required this.currency,
  });

  String name(SalesOrdersLanguage lang) =>
      lang == SalesOrdersLanguage.ar ? nameAr : nameEn;
}

class SalesOrderApprovalModel {
  final String id;
  final ApprovalType type;
  final String titleAr;
  final String titleEn;
  final String requesterAr;
  final String requesterEn;
  final String requestedDate;
  final ApprovalStatus status;
  final bool isCurrentUserRequester;

  const SalesOrderApprovalModel({
    required this.id,
    required this.type,
    required this.titleAr,
    required this.titleEn,
    required this.requesterAr,
    required this.requesterEn,
    required this.requestedDate,
    required this.status,
    this.isCurrentUserRequester = false,
  });

  String title(SalesOrdersLanguage lang) =>
      lang == SalesOrdersLanguage.ar ? titleAr : titleEn;

  String requester(SalesOrdersLanguage lang) =>
      lang == SalesOrdersLanguage.ar ? requesterAr : requesterEn;

  SalesOrderApprovalModel copyWith({ApprovalStatus? status}) {
    return SalesOrderApprovalModel(
      id: id,
      type: type,
      titleAr: titleAr,
      titleEn: titleEn,
      requesterAr: requesterAr,
      requesterEn: requesterEn,
      requestedDate: requestedDate,
      status: status ?? this.status,
      isCurrentUserRequester: isCurrentUserRequester,
    );
  }
}

class SalesOrderModel {
  final String orderNumber;
  final String customerNameAr;
  final String customerNameEn;
  final String billingPolicyAr;
  final String billingPolicyEn;
  final String version;
  final OrderStatus orderStatus;
  final DeliveryStatus deliveryStatus;
  final InvoicingStatus invoicingStatus;
  final PaymentStatus paymentStatus;
  final double subtotal;
  final double taxTotal;
  final double grandTotal;
  final String currency;
  final String createdAt;
  final bool isCreditBlocked;
  final List<SalesOrderLineModel> lines;
  final List<SalesOrderApprovalModel> approvals;

  const SalesOrderModel({
    required this.orderNumber,
    required this.customerNameAr,
    required this.customerNameEn,
    required this.billingPolicyAr,
    required this.billingPolicyEn,
    required this.version,
    required this.orderStatus,
    required this.deliveryStatus,
    required this.invoicingStatus,
    required this.paymentStatus,
    required this.subtotal,
    required this.taxTotal,
    required this.grandTotal,
    required this.currency,
    required this.createdAt,
    required this.isCreditBlocked,
    required this.lines,
    required this.approvals,
  });

  String customerName(SalesOrdersLanguage lang) =>
      lang == SalesOrdersLanguage.ar ? customerNameAr : customerNameEn;

  String billingPolicy(SalesOrdersLanguage lang) =>
      lang == SalesOrdersLanguage.ar ? billingPolicyAr : billingPolicyEn;

  bool get hasSoDBlock => approvals.any((a) => a.isCurrentUserRequester);

  bool get canConfirm => orderStatus == OrderStatus.pendingApproval;

  bool get canCancel => orderStatus != OrderStatus.cancelled;

  SalesOrderModel copyWith({
    OrderStatus? orderStatus,
    String? version,
    List<SalesOrderApprovalModel>? approvals,
  }) {
    return SalesOrderModel(
      orderNumber: orderNumber,
      customerNameAr: customerNameAr,
      customerNameEn: customerNameEn,
      billingPolicyAr: billingPolicyAr,
      billingPolicyEn: billingPolicyEn,
      version: version ?? this.version,
      orderStatus: orderStatus ?? this.orderStatus,
      deliveryStatus: deliveryStatus,
      invoicingStatus: invoicingStatus,
      paymentStatus: paymentStatus,
      subtotal: subtotal,
      taxTotal: taxTotal,
      grandTotal: grandTotal,
      currency: currency,
      createdAt: createdAt,
      isCreditBlocked: isCreditBlocked,
      lines: lines,
      approvals: approvals ?? this.approvals,
    );
  }
}

class SalesOrdersWorkspaceData {
  final SalesOrdersScopeModel scope;
  final List<SalesOrdersNavItemModel> navItems;
  final List<SalesOrderModel> orders;
  final int totalCount;
  final int pageSize;
  final int currentPage;
  final int totalPages;

  const SalesOrdersWorkspaceData({
    required this.scope,
    required this.navItems,
    required this.orders,
    required this.totalCount,
    required this.pageSize,
    required this.currentPage,
    required this.totalPages,
  });

  factory SalesOrdersWorkspaceData.sample() {
    return const SalesOrdersWorkspaceData(
      scope: SalesOrdersScopeModel(
        tenantId: 'tenant-01',
        companyId: 'comp-ye-01',
        userNameAr: 'مدير المبيعات',
        userNameEn: 'Sales Manager',
        userInitial: 'م',
      ),
      navItems: [
        SalesOrdersNavItemModel(
          id: 'reports',
          section: 'ready',
          titleAr: 'التقارير والعمليات',
          titleEn: 'Reports & Ops',
          icon: Icons.bar_chart_outlined,
        ),
        SalesOrdersNavItemModel(
          id: 'catalog',
          section: 'ready',
          titleAr: 'كتالوج المنتجات',
          titleEn: 'Product Catalog',
          icon: Icons.inventory_2_outlined,
        ),
        SalesOrdersNavItemModel(
          id: 'pricing',
          section: 'ready',
          titleAr: 'محاكي التسعير',
          titleEn: 'Pricing Simulator',
          icon: Icons.calculate_outlined,
        ),
        SalesOrdersNavItemModel(
          id: 'customers',
          section: 'commerce',
          titleAr: 'العملاء',
          titleEn: 'Customers',
          icon: Icons.group_outlined,
        ),
        SalesOrdersNavItemModel(
          id: 'quotations',
          section: 'commerce',
          titleAr: 'عروض الأسعار',
          titleEn: 'Quotations',
          icon: Icons.request_quote_outlined,
        ),
        SalesOrdersNavItemModel(
          id: 'orders',
          section: 'commerce',
          titleAr: 'أوامر البيع',
          titleEn: 'Sales Orders',
          icon: Icons.shopping_cart_outlined,
          isActive: true,
        ),
        SalesOrdersNavItemModel(
          id: 'deliveries',
          section: 'commerce',
          titleAr: 'التسليمات',
          titleEn: 'Deliveries',
          icon: Icons.local_shipping_outlined,
          isDisabled: true,
        ),
        SalesOrdersNavItemModel(
          id: 'invoices',
          section: 'commerce',
          titleAr: 'الفواتير',
          titleEn: 'Invoices',
          icon: Icons.receipt_long_outlined,
          isDisabled: true,
        ),
        SalesOrdersNavItemModel(
          id: 'payments',
          section: 'commerce',
          titleAr: 'المدفوعات',
          titleEn: 'Payments',
          icon: Icons.payments_outlined,
          isDisabled: true,
        ),
        SalesOrdersNavItemModel(
          id: 'returns',
          section: 'commerce',
          titleAr: 'المرتجعات',
          titleEn: 'Returns',
          icon: Icons.assignment_return_outlined,
          isDisabled: true,
        ),
      ],
      totalCount: 28,
      pageSize: 20,
      currentPage: 1,
      totalPages: 2,
      orders: [
        SalesOrderModel(
          orderNumber: 'SO-2026-00184',
          customerNameAr: 'شركة النخبة للتجارة والمقاولات',
          customerNameEn: 'Al-Nukhba Trading & Contracting Co.',
          billingPolicyAr: 'عند التسليم',
          billingPolicyEn: 'On Delivery',
          version: 'v3',
          orderStatus: OrderStatus.pendingApproval,
          deliveryStatus: DeliveryStatus.notStarted,
          invoicingStatus: InvoicingStatus.unbilled,
          paymentStatus: PaymentStatus.unpaid,
          subtotal: 115000.000,
          taxTotal: 5550.000,
          grandTotal: 120550.000,
          currency: 'YER',
          createdAt: '2026-12-10',
          isCreditBlocked: true,
          lines: [
            SalesOrderLineModel(
              sku: 'SKU-1042',
              nameAr: 'وحدة تحكم صناعية قياسية',
              nameEn: 'Standard Industrial Controller',
              quantity: 2,
              unitPrice: 45000.000,
              taxAmount: 4500.000,
              lineTotal: 94500.000,
              currency: 'YER',
            ),
            SalesOrderLineModel(
              sku: 'SRV-2010',
              nameAr: 'خدمة التركيب والمعايرة',
              nameEn: 'Installation & Calibration Service',
              quantity: 2,
              unitPrice: 12500.000,
              taxAmount: 1050.000,
              lineTotal: 26050.000,
              currency: 'YER',
            ),
          ],
          approvals: [
            SalesOrderApprovalModel(
              id: 'APR-001',
              type: ApprovalType.discount,
              titleAr: 'خصم يتجاوز الحد المسموح (12%)',
              titleEn: 'Discount exceeds allowed limit (12%)',
              requesterAr: 'أحمد الصلاحي',
              requesterEn: 'Ahmed Al-Salahi',
              requestedDate: '2026-12-10',
              status: ApprovalStatus.pending,
              isCurrentUserRequester: false,
            ),
            SalesOrderApprovalModel(
              id: 'APR-002',
              type: ApprovalType.credit,
              titleAr: 'مراجعة السقف الائتماني للعميل',
              titleEn: 'Customer Credit Limit Review',
              requesterAr: 'مدير المبيعات (المستخدم الحالي)',
              requesterEn: 'Sales Manager (Current User)',
              requestedDate: '2026-12-10',
              status: ApprovalStatus.blockedBySoD,
              isCurrentUserRequester: true,
            ),
          ],
        ),
        SalesOrderModel(
          orderNumber: 'SO-2026-00181',
          customerNameAr: 'مؤسسة الأفق للتوريدات الصناعية',
          customerNameEn: 'Al-Ufuq Industrial Supplies Est.',
          billingPolicyAr: 'عند التسليم',
          billingPolicyEn: 'On Delivery',
          version: 'v2',
          orderStatus: OrderStatus.confirmed,
          deliveryStatus: DeliveryStatus.partial,
          invoicingStatus: InvoicingStatus.partial,
          paymentStatus: PaymentStatus.partial,
          subtotal: 42000.00,
          taxTotal: 6200.00,
          grandTotal: 48200.00,
          currency: 'SAR',
          createdAt: '2026-12-08',
          isCreditBlocked: false,
          lines: [
            SalesOrderLineModel(
              sku: 'SKU-3080',
              nameAr: 'محول طاقة ثلاثي الطور',
              nameEn: 'Three-Phase Power Transformer',
              quantity: 4,
              unitPrice: 10500.00,
              taxAmount: 6200.00,
              lineTotal: 48200.00,
              currency: 'SAR',
            ),
          ],
          approvals: [
            SalesOrderApprovalModel(
              id: 'APR-003',
              type: ApprovalType.discount,
              titleAr: 'اعتماد خصم الكمية (5%)',
              titleEn: 'Volume Discount Approval (5%)',
              requesterAr: 'سارة المنصور',
              requesterEn: 'Sara Al-Mansoor',
              requestedDate: '2026-12-08',
              status: ApprovalStatus.approved,
              isCurrentUserRequester: false,
            ),
          ],
        ),
        SalesOrderModel(
          orderNumber: 'SO-2026-00176',
          customerNameAr: 'شركة رواد الطاقة والخدمات',
          customerNameEn: 'Rowad Energy & Services Co.',
          billingPolicyAr: 'مسبق الدفع',
          billingPolicyEn: 'Prepaid',
          version: 'v1',
          orderStatus: OrderStatus.cancelled,
          deliveryStatus: DeliveryStatus.notStarted,
          invoicingStatus: InvoicingStatus.unbilled,
          paymentStatus: PaymentStatus.unpaid,
          subtotal: 90476.190,
          taxTotal: 4523.810,
          grandTotal: 95000.000,
          currency: 'YER',
          createdAt: '2026-12-03',
          isCreditBlocked: false,
          lines: [
            SalesOrderLineModel(
              sku: 'SKU-5012',
              nameAr: 'لوحة توزيع كهربائية رئيسية',
              nameEn: 'Main Electrical Distribution Panel',
              quantity: 1,
              unitPrice: 90476.190,
              taxAmount: 4523.810,
              lineTotal: 95000.000,
              currency: 'YER',
            ),
          ],
          approvals: const [],
        ),
      ],
    );
  }
}

// ============================================================================
// 3. FORMATTING HELPERS
// ============================================================================

String formatOrderAmount(double value, String currency) {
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

class SalesOrdersWorkspaceScreen extends StatefulWidget {
  final SalesOrdersWorkspaceData data;
  final bool initialDarkMode;
  final SalesOrdersLanguage initialLanguage;
  final ValueChanged<SalesOrderModel>? onOrderConfirmed;
  final ValueChanged<SalesOrderModel>? onOrderCancelled;
  final VoidCallback? onNewOrderTap;
  final ValueChanged<String>? onNavigate;

  const SalesOrdersWorkspaceScreen({
    super.key,
    required this.data,
    this.initialDarkMode = false,
    this.initialLanguage = SalesOrdersLanguage.ar,
    this.onOrderConfirmed,
    this.onOrderCancelled,
    this.onNewOrderTap,
    this.onNavigate,
  });

  @override
  State<SalesOrdersWorkspaceScreen> createState() =>
      _SalesOrdersWorkspaceScreenState();
}

class _SalesOrdersWorkspaceScreenState
    extends State<SalesOrdersWorkspaceScreen> {
  late bool _isDarkMode;
  late SalesOrdersLanguage _language;
  late bool _isSidebarOpen;
  late List<SalesOrderModel> _orders;
  late int _selectedIndex;
  late int _currentPage;
  bool _isConfirming = false;
  bool _isCancelling = false;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.initialDarkMode;
    _language = widget.initialLanguage;
    _isSidebarOpen = true;
    _orders = List<SalesOrderModel>.from(widget.data.orders);
    _selectedIndex = 0;
    _currentPage = widget.data.currentPage;
  }

  SalesOrdersPalette get _palette =>
      _isDarkMode ? SalesOrdersPalette.dark : SalesOrdersPalette.light;

  SalesOrderModel get _selectedOrder => _orders[_selectedIndex];

  bool get _isAr => _language == SalesOrdersLanguage.ar;

  Future<void> _handleConfirmOrder() async {
    if (_isConfirming || !_selectedOrder.canConfirm) return;
    setState(() => _isConfirming = true);

    await Future<void>.delayed(const Duration(milliseconds: 550));
    if (!mounted) return;

    final SalesOrderModel updated = _selectedOrder.copyWith(
      orderStatus: OrderStatus.confirmed,
    );

    setState(() {
      _orders[_selectedIndex] = updated;
      _isConfirming = false;
    });

    widget.onOrderConfirmed?.call(updated);
    _showFeedbackSnackBar(
      _isAr
          ? 'تم تأكيد أمر البيع ${updated.orderNumber} وتثبيت لقطة الأسعار.'
          : 'Order ${updated.orderNumber} confirmed and snapshot locked.',
    );
  }

  Future<void> _openCancelConfirmationModal() async {
    if (!_selectedOrder.canCancel || _isCancelling) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      barrierColor: _isDarkMode
          ? const Color(0xCC0D1117)
          : const Color(0x801F2328),
      builder: (BuildContext dialogContext) {
        return Directionality(
          textDirection: _isAr ? TextDirection.rtl : TextDirection.ltr,
          child: CancelOrderConfirmationDialog(
            palette: _palette,
            language: _language,
            orderNumber: _selectedOrder.orderNumber,
          ),
        );
      },
    );

    if (confirmed == true && mounted) {
      setState(() => _isCancelling = true);
      await Future<void>.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;

      final SalesOrderModel updated = _selectedOrder.copyWith(
        orderStatus: OrderStatus.cancelled,
      );
      setState(() {
        _orders[_selectedIndex] = updated;
        _isCancelling = false;
      });
      widget.onOrderCancelled?.call(updated);
      _showFeedbackSnackBar(
        _isAr
            ? 'تم إلغاء أمر البيع ${updated.orderNumber} نهائيًا.'
            : 'Order ${updated.orderNumber} permanently cancelled.',
      );
    }
  }

  void _showFeedbackSnackBar(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: _palette.onSurface,
        behavior: SnackBarBehavior.floating,
        content: Text(
          message,
          style: SalesOrdersTypography.body(_palette.surface),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SalesOrdersPalette p = _palette;
    final bool isWide = MediaQuery.of(context).size.width >= 1024;
    final bool isDesktop = MediaQuery.of(context).size.width >= 1024;

    return Directionality(
      textDirection: _isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: p.canvas,
        body: Column(
          children: [
            SalesOrdersTopUtilityBar(
              palette: p,
              language: _language,
              isDarkMode: _isDarkMode,
              isSidebarOpen: _isSidebarOpen,
              scope: widget.data.scope,
              onToggleSidebar: () {
                setState(() => _isSidebarOpen = !_isSidebarOpen);
              },
              onLanguageChanged: (SalesOrdersLanguage lang) {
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
                    SalesOrdersNavigationSidebar(
                      palette: p,
                      language: _language,
                      items: widget.data.navItems,
                      onItemTap: (SalesOrdersNavItemModel item) {
                        if (item.isDisabled) return;
                        widget.onNavigate?.call(item.id);
                      },
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(SalesOrdersSpacing.xl),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1440),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SalesOrdersPageHeader(
                                palette: p,
                                language: _language,
                                onNewOrderTap: () {
                                  if (widget.onNewOrderTap != null) {
                                    widget.onNewOrderTap!();
                                  } else {
                                    _showFeedbackSnackBar(
                                      _isAr
                                          ? 'فتح نموذج إنشاء أمر بيع جديد.'
                                          : 'Opening new sales order form.',
                                    );
                                  }
                                },
                              ),
                              const SizedBox(height: SalesOrdersSpacing.lg),
                              SalesOrdersListTable(
                                palette: p,
                                language: _language,
                                orders: _orders,
                                selectedIndex: _selectedIndex,
                                currentPage: _currentPage,
                                totalPages: widget.data.totalPages,
                                totalCount: widget.data.totalCount,
                                pageSize: widget.data.pageSize,
                                onSelectOrder: (int index) {
                                  setState(() => _selectedIndex = index);
                                },
                                onPageChanged: (int newPage) {
                                  setState(() => _currentPage = newPage);
                                },
                              ),
                              const SizedBox(height: SalesOrdersSpacing.lg),
                              OrderFourDimensionStatusStrip(
                                palette: p,
                                language: _language,
                                order: _selectedOrder,
                              ),
                              if (_selectedOrder.isCreditBlocked) ...[
                                const SizedBox(height: SalesOrdersSpacing.lg),
                                CreditBlockedAlertBanner(
                                  palette: p,
                                  language: _language,
                                ),
                              ],
                              const SizedBox(height: SalesOrdersSpacing.lg),
                              if (isDesktop)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 8,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          OrderLinesTable(
                                            palette: p,
                                            language: _language,
                                            lines: _selectedOrder.lines,
                                          ),
                                          const SizedBox(
                                            height: SalesOrdersSpacing.lg,
                                          ),
                                          OrderApprovalsPanel(
                                            palette: p,
                                            language: _language,
                                            approvals: _selectedOrder.approvals,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(
                                      width: SalesOrdersSpacing.lg,
                                    ),
                                    Expanded(
                                      flex: 4,
                                      child: OrderStickySummaryCard(
                                        palette: p,
                                        language: _language,
                                        order: _selectedOrder,
                                        isConfirming: _isConfirming,
                                        isCancelling: _isCancelling,
                                        onConfirmTap: _handleConfirmOrder,
                                        onCancelTap:
                                            _openCancelConfirmationModal,
                                      ),
                                    ),
                                  ],
                                )
                              else
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    OrderLinesTable(
                                      palette: p,
                                      language: _language,
                                      lines: _selectedOrder.lines,
                                    ),
                                    const SizedBox(
                                      height: SalesOrdersSpacing.lg,
                                    ),
                                    OrderApprovalsPanel(
                                      palette: p,
                                      language: _language,
                                      approvals: _selectedOrder.approvals,
                                    ),
                                    const SizedBox(
                                      height: SalesOrdersSpacing.lg,
                                    ),
                                    OrderStickySummaryCard(
                                      palette: p,
                                      language: _language,
                                      order: _selectedOrder,
                                      isConfirming: _isConfirming,
                                      isCancelling: _isCancelling,
                                      onConfirmTap: _handleConfirmOrder,
                                      onCancelTap: _openCancelConfirmationModal,
                                    ),
                                  ],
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
// 5. REUSABLE SHELL WIDGETS (Top Bar & Sidebar)
// ============================================================================

class SalesOrdersTopUtilityBar extends StatelessWidget {
  final SalesOrdersPalette palette;
  final SalesOrdersLanguage language;
  final bool isDarkMode;
  final bool isSidebarOpen;
  final SalesOrdersScopeModel scope;
  final VoidCallback onToggleSidebar;
  final ValueChanged<SalesOrdersLanguage> onLanguageChanged;
  final VoidCallback onToggleTheme;

  const SalesOrdersTopUtilityBar({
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

  bool get _isAr => language == SalesOrdersLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final bool showUserName = MediaQuery.of(context).size.width >= 640;

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: SalesOrdersSpacing.lg),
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
                SalesOrdersIconButton(
                  palette: palette,
                  icon: Icons.menu,
                  tooltip: _isAr
                      ? 'طي أو توسيع القائمة الجانبية'
                      : 'Toggle navigation sidebar',
                  onTap: onToggleSidebar,
                ),
                const SizedBox(width: SalesOrdersSpacing.md),
                Flexible(
                  child: Text(
                    _isAr
                        ? 'نظام المبيعات والتدفق النقدي'
                        : 'Sales & Cashflow System',
                    style: SalesOrdersTypography.heading(palette.onSurface),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: SalesOrdersSpacing.md),
                if (MediaQuery.of(context).size.width >= 900)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SalesOrdersSpacing.md,
                      vertical: SalesOrdersSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: palette.subtle,
                      borderRadius: BorderRadius.circular(
                        SalesOrdersRadii.pill,
                      ),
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
                        const SizedBox(width: SalesOrdersSpacing.xs),
                        Text(
                          _isAr ? 'المستأجر: ' : 'Tenant: ',
                          style: SalesOrdersTypography.caption(
                            palette.onSurfaceSecondary,
                          ),
                        ),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            scope.tenantId,
                            style: SalesOrdersTypography.numeric(
                              palette.onSurface,
                              fontSize: 12,
                              weight: FontWeight.w400,
                            ),
                          ),
                        ),
                        Text(
                          _isAr ? ' · الشركة: ' : ' · Company: ',
                          style: SalesOrdersTypography.caption(
                            palette.onSurfaceSecondary,
                          ),
                        ),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            scope.companyId,
                            style: SalesOrdersTypography.numeric(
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
              const SizedBox(width: SalesOrdersSpacing.md),
              SalesOrdersIconButton(
                palette: palette,
                icon: isDarkMode
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                tooltip: _isAr
                    ? 'تبديل المظهر الفاتح والداكن'
                    : 'Toggle Light/Dark theme',
                onTap: onToggleTheme,
              ),
              const SizedBox(width: SalesOrdersSpacing.md),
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
  final SalesOrdersPalette palette;
  final SalesOrdersLanguage language;
  final ValueChanged<SalesOrdersLanguage> onChanged;

  const _LanguageTogglePill({
    required this.palette,
    required this.language,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SalesOrdersSpacing.xs),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(SalesOrdersRadii.pill),
        border: Border.all(color: palette.borderControl, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LanguageOption(
            palette: palette,
            label: 'العربية',
            isSelected: language == SalesOrdersLanguage.ar,
            onTap: () => onChanged(SalesOrdersLanguage.ar),
          ),
          _LanguageOption(
            palette: palette,
            label: 'English',
            isSelected: language == SalesOrdersLanguage.en,
            onTap: () => onChanged(SalesOrdersLanguage.en),
          ),
        ],
      ),
    );
  }
}

class _LanguageOption extends StatefulWidget {
  final SalesOrdersPalette palette;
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
          duration: SalesOrdersMotion.stateChange,
          curve: SalesOrdersMotion.stateCurve,
          padding: const EdgeInsets.symmetric(
            horizontal: SalesOrdersSpacing.md,
            vertical: SalesOrdersSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? widget.palette.surface
                : Colors.transparent,
            borderRadius: BorderRadius.circular(SalesOrdersRadii.pill),
            border: widget.isSelected
                ? Border.all(color: widget.palette.borderDefault, width: 1)
                : null,
          ),
          child: Text(
            widget.label,
            style: SalesOrdersTypography.label(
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
  final SalesOrdersPalette palette;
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
        duration: SalesOrdersMotion.stateChange,
        curve: SalesOrdersMotion.stateCurve,
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsets.symmetric(
          horizontal: SalesOrdersSpacing.sm,
          vertical: SalesOrdersSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: _hovered ? widget.palette.subtle : widget.palette.surface,
          borderRadius: BorderRadius.circular(SalesOrdersRadii.control),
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
                borderRadius: BorderRadius.circular(SalesOrdersRadii.pill),
              ),
              child: Text(
                widget.initial,
                style: SalesOrdersTypography.caption(
                  widget.palette.onInfo,
                  weight: FontWeight.w500,
                ),
              ),
            ),
            if (widget.showName) ...[
              const SizedBox(width: SalesOrdersSpacing.sm),
              Text(
                widget.name,
                style: SalesOrdersTypography.label(widget.palette.onSurface),
              ),
            ],
            const SizedBox(width: SalesOrdersSpacing.sm),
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

class SalesOrdersNavigationSidebar extends StatelessWidget {
  final SalesOrdersPalette palette;
  final SalesOrdersLanguage language;
  final List<SalesOrdersNavItemModel> items;
  final ValueChanged<SalesOrdersNavItemModel> onItemTap;

  const SalesOrdersNavigationSidebar({
    super.key,
    required this.palette,
    required this.language,
    required this.items,
    required this.onItemTap,
  });

  bool get _isAr => language == SalesOrdersLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final List<SalesOrdersNavItemModel> readyItems = items
        .where((i) => i.section == 'ready')
        .toList();
    final List<SalesOrdersNavItemModel> commerceItems = items
        .where((i) => i.section == 'commerce')
        .toList();

    return Container(
      width: 250,
      padding: const EdgeInsets.all(SalesOrdersSpacing.md),
      decoration: BoxDecoration(
        color: palette.surface,
        border: BorderDirectional(
          end: BorderSide(color: palette.borderDefault, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SidebarSectionHeader(
            palette: palette,
            title: _isAr ? 'النطاق التشغيلي الجاهز' : 'Operational Scope',
          ),
          const SizedBox(height: SalesOrdersSpacing.xs),
          ...readyItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: SalesOrdersSpacing.xs),
              child: _SidebarNavTile(
                palette: palette,
                language: language,
                item: item,
                onTap: () => onItemTap(item),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: SalesOrdersSpacing.md,
            ),
            child: Divider(
              height: 1,
              thickness: 1,
              color: palette.borderDefault,
            ),
          ),
          _SidebarSectionHeader(
            palette: palette,
            title: _isAr ? 'العمليات التجارية' : 'Commercial Operations',
          ),
          const SizedBox(height: SalesOrdersSpacing.xs),
          ...commerceItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: SalesOrdersSpacing.xs),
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

class _SidebarSectionHeader extends StatelessWidget {
  final SalesOrdersPalette palette;
  final String title;

  const _SidebarSectionHeader({required this.palette, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SalesOrdersSpacing.md,
        vertical: SalesOrdersSpacing.xs,
      ),
      child: Text(
        title,
        style: SalesOrdersTypography.caption(palette.onSurfaceSecondary),
      ),
    );
  }
}

class _SidebarNavTile extends StatefulWidget {
  final SalesOrdersPalette palette;
  final SalesOrdersLanguage language;
  final SalesOrdersNavItemModel item;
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
          duration: SalesOrdersMotion.stateChange,
          curve: SalesOrdersMotion.stateCurve,
          constraints: BoxConstraints(minHeight: isDisabled ? 32 : 36),
          padding: EdgeInsets.symmetric(
            horizontal: SalesOrdersSpacing.md,
            vertical: isDisabled
                ? SalesOrdersSpacing.xs
                : SalesOrdersSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(SalesOrdersRadii.control),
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
              const SizedBox(width: SalesOrdersSpacing.md),
              Expanded(
                child: Text(
                  widget.item.title(widget.language),
                  style: SalesOrdersTypography.label(textColor),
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
// 6. PAGE HEADER & ORDERS LIST TABLE
// ============================================================================

class SalesOrdersPageHeader extends StatelessWidget {
  final SalesOrdersPalette palette;
  final SalesOrdersLanguage language;
  final VoidCallback onNewOrderTap;

  const SalesOrdersPageHeader({
    super.key,
    required this.palette,
    required this.language,
    required this.onNewOrderTap,
  });

  bool get _isAr => language == SalesOrdersLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: SalesOrdersSpacing.md,
      runSpacing: SalesOrdersSpacing.md,
      children: [
        Text(
          _isAr ? 'أوامر البيع والاعتمادات' : 'Sales Orders & Approvals',
          style: SalesOrdersTypography.display(palette.onSurface),
        ),
        SalesOrdersActionButton(
          palette: palette,
          variant: SalesOrdersButtonVariant.primary,
          icon: Icons.add,
          label: _isAr ? 'أمر بيع جديد' : 'New Sales Order',
          onTap: onNewOrderTap,
        ),
      ],
    );
  }
}

class SalesOrdersListTable extends StatelessWidget {
  final SalesOrdersPalette palette;
  final SalesOrdersLanguage language;
  final List<SalesOrderModel> orders;
  final int selectedIndex;
  final int currentPage;
  final int totalPages;
  final int totalCount;
  final int pageSize;
  final ValueChanged<int> onSelectOrder;
  final ValueChanged<int> onPageChanged;

  const SalesOrdersListTable({
    super.key,
    required this.palette,
    required this.language,
    required this.orders,
    required this.selectedIndex,
    required this.currentPage,
    required this.totalPages,
    required this.totalCount,
    required this.pageSize,
    required this.onSelectOrder,
    required this.onPageChanged,
  });

  bool get _isAr => language == SalesOrdersLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(SalesOrdersRadii.card),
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
                  0: FlexColumnWidth(1.3),
                  1: FlexColumnWidth(2.2),
                  2: FlexColumnWidth(1.4),
                  3: FlexColumnWidth(1.1),
                  4: FlexColumnWidth(1.2),
                  5: FlexColumnWidth(1.1),
                  6: FlexColumnWidth(1.4),
                  7: FlexColumnWidth(1.1),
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
                      _TableHeaderCell(
                        palette: palette,
                        label: _isAr ? 'رقم الأمر' : 'Order #',
                      ),
                      _TableHeaderCell(
                        palette: palette,
                        label: _isAr ? 'العميل' : 'Customer',
                      ),
                      _TableHeaderCell(
                        palette: palette,
                        label: _isAr ? 'حالة الأمر' : 'Order Status',
                      ),
                      _TableHeaderCell(
                        palette: palette,
                        label: _isAr ? 'حالة التسليم' : 'Delivery',
                      ),
                      _TableHeaderCell(
                        palette: palette,
                        label: _isAr ? 'حالة الفوترة' : 'Invoicing',
                      ),
                      _TableHeaderCell(
                        palette: palette,
                        label: _isAr ? 'حالة الدفع' : 'Payment',
                      ),
                      _TableHeaderCell(
                        palette: palette,
                        label: _isAr ? 'الإجمالي' : 'Total',
                        alignEnd: true,
                      ),
                      _TableHeaderCell(
                        palette: palette,
                        label: _isAr ? 'تاريخ الإنشاء' : 'Created',
                      ),
                    ],
                  ),
                  ...List<TableRow>.generate(orders.length, (int index) {
                    final SalesOrderModel order = orders[index];
                    final bool isSelected = index == selectedIndex;
                    final bool isZebra = index.isOdd;

                    final Color rowBg = isSelected
                        ? palette.info.withValues(alpha: 0.6)
                        : (isZebra
                              ? palette.subtle.withValues(alpha: 0.4)
                              : palette.surface);

                    return TableRow(
                      decoration: BoxDecoration(color: rowBg),
                      children: [
                        _ClickableOrderCell(
                          onTap: () => onSelectOrder(index),
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              order.orderNumber,
                              style: SalesOrdersTypography.numeric(
                                palette.onSurface,
                              ),
                            ),
                          ),
                        ),
                        _ClickableOrderCell(
                          onTap: () => onSelectOrder(index),
                          child: Text(
                            order.customerName(language),
                            style: SalesOrdersTypography.body(
                              palette.onSurface,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        _ClickableOrderCell(
                          onTap: () => onSelectOrder(index),
                          child: OrderStatusBadge.fromOrderStatus(
                            palette: palette,
                            language: language,
                            status: order.orderStatus,
                          ),
                        ),
                        _ClickableOrderCell(
                          onTap: () => onSelectOrder(index),
                          child: OrderStatusBadge.fromDeliveryStatus(
                            palette: palette,
                            language: language,
                            status: order.deliveryStatus,
                          ),
                        ),
                        _ClickableOrderCell(
                          onTap: () => onSelectOrder(index),
                          child: OrderStatusBadge.fromInvoicingStatus(
                            palette: palette,
                            language: language,
                            status: order.invoicingStatus,
                          ),
                        ),
                        _ClickableOrderCell(
                          onTap: () => onSelectOrder(index),
                          child: OrderStatusBadge.fromPaymentStatus(
                            palette: palette,
                            language: language,
                            status: order.paymentStatus,
                          ),
                        ),
                        _ClickableOrderCell(
                          alignEnd: true,
                          onTap: () => onSelectOrder(index),
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              '${formatOrderAmount(order.grandTotal, order.currency)} ${order.currency}',
                              style: SalesOrdersTypography.numeric(
                                palette.onSurface,
                              ),
                            ),
                          ),
                        ),
                        _ClickableOrderCell(
                          onTap: () => onSelectOrder(index),
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              order.createdAt,
                              style: SalesOrdersTypography.numeric(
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
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: SalesOrdersSpacing.lg,
              vertical: SalesOrdersSpacing.sm,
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
              spacing: SalesOrdersSpacing.md,
              runSpacing: SalesOrdersSpacing.sm,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _isAr ? 'عرض ' : 'Showing ',
                      style: SalesOrdersTypography.caption(
                        palette.onSurfaceSecondary,
                      ),
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        '1–${orders.length}',
                        style: SalesOrdersTypography.numeric(
                          palette.onSurfaceSecondary,
                          fontSize: 12,
                          weight: FontWeight.w400,
                        ),
                      ),
                    ),
                    Text(
                      _isAr ? ' من أصل ' : ' of ',
                      style: SalesOrdersTypography.caption(
                        palette.onSurfaceSecondary,
                      ),
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        '$totalCount',
                        style: SalesOrdersTypography.numeric(
                          palette.onSurfaceSecondary,
                          fontSize: 12,
                          weight: FontWeight.w400,
                        ),
                      ),
                    ),
                    Text(
                      _isAr
                          ? ' أمر بيع · حجم الصفحة '
                          : ' sales orders · Page size ',
                      style: SalesOrdersTypography.caption(
                        palette.onSurfaceSecondary,
                      ),
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        '$pageSize',
                        style: SalesOrdersTypography.numeric(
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
                    SalesOrdersActionButton(
                      palette: palette,
                      variant: SalesOrdersButtonVariant.secondary,
                      label: _isAr ? 'السابق' : 'Previous',
                      compact: true,
                      isDisabled: currentPage <= 1,
                      onTap: () => onPageChanged(currentPage - 1),
                    ),
                    const SizedBox(width: SalesOrdersSpacing.sm),
                    Text(
                      _isAr ? 'صفحة ' : 'Page ',
                      style: SalesOrdersTypography.caption(palette.onSurface),
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        '$currentPage / $totalPages',
                        style: SalesOrdersTypography.numeric(
                          palette.onSurface,
                          fontSize: 12,
                          weight: FontWeight.w400,
                        ),
                      ),
                    ),
                    const SizedBox(width: SalesOrdersSpacing.sm),
                    SalesOrdersActionButton(
                      palette: palette,
                      variant: SalesOrdersButtonVariant.secondary,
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

class _TableHeaderCell extends StatelessWidget {
  final SalesOrdersPalette palette;
  final String label;
  final bool alignEnd;

  const _TableHeaderCell({
    required this.palette,
    required this.label,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SalesOrdersSpacing.md,
        vertical: SalesOrdersSpacing.sm,
      ),
      child: Align(
        alignment: alignEnd
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: Text(
          label,
          style: SalesOrdersTypography.label(palette.onSurface),
        ),
      ),
    );
  }
}

class _ClickableOrderCell extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final bool alignEnd;

  const _ClickableOrderCell({
    required this.child,
    required this.onTap,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(
          horizontal: SalesOrdersSpacing.md,
          vertical: SalesOrdersSpacing.xs,
        ),
        alignment: alignEnd
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: child,
      ),
    );
  }
}

// ============================================================================
// 7. STATUS BADGE WIDGET (Semantic Pill Variants)
// ============================================================================

enum StatusBadgeTone { info, success, warning, danger, subtle, surface }

class OrderStatusBadge extends StatelessWidget {
  final SalesOrdersPalette palette;
  final StatusBadgeTone tone;
  final IconData? icon;
  final String label;
  final bool useLabelSize;

  const OrderStatusBadge({
    super.key,
    required this.palette,
    required this.tone,
    this.icon,
    required this.label,
    this.useLabelSize = false,
  });

  factory OrderStatusBadge.fromOrderStatus({
    required SalesOrdersPalette palette,
    required SalesOrdersLanguage language,
    required OrderStatus status,
    bool useLabelSize = false,
  }) {
    final bool isAr = language == SalesOrdersLanguage.ar;
    switch (status) {
      case OrderStatus.pendingApproval:
        return OrderStatusBadge(
          palette: palette,
          tone: StatusBadgeTone.warning,
          icon: Icons.hourglass_top,
          label: isAr ? 'بانتظار الاعتماد' : 'Pending Approval',
          useLabelSize: useLabelSize,
        );
      case OrderStatus.confirmed:
        return OrderStatusBadge(
          palette: palette,
          tone: StatusBadgeTone.success,
          icon: Icons.check_circle_outline,
          label: isAr ? 'مؤكد' : 'Confirmed',
          useLabelSize: useLabelSize,
        );
      case OrderStatus.cancelled:
        return OrderStatusBadge(
          palette: palette,
          tone: StatusBadgeTone.danger,
          icon: Icons.cancel_outlined,
          label: isAr ? 'ملغي' : 'Cancelled',
          useLabelSize: useLabelSize,
        );
    }
  }

  factory OrderStatusBadge.fromDeliveryStatus({
    required SalesOrdersPalette palette,
    required SalesOrdersLanguage language,
    required DeliveryStatus status,
    bool useLabelSize = false,
    bool neutralOnSurface = false,
  }) {
    final bool isAr = language == SalesOrdersLanguage.ar;
    switch (status) {
      case DeliveryStatus.notStarted:
        return OrderStatusBadge(
          palette: palette,
          tone: neutralOnSurface
              ? StatusBadgeTone.surface
              : StatusBadgeTone.subtle,
          icon: Icons.schedule,
          label: isAr ? 'لم يبدأ' : 'Not Started',
          useLabelSize: useLabelSize,
        );
      case DeliveryStatus.partial:
        return OrderStatusBadge(
          palette: palette,
          tone: StatusBadgeTone.info,
          icon: Icons.local_shipping_outlined,
          label: isAr ? 'جزئي' : 'Partial',
          useLabelSize: useLabelSize,
        );
      case DeliveryStatus.completed:
        return OrderStatusBadge(
          palette: palette,
          tone: StatusBadgeTone.success,
          icon: Icons.check_circle_outline,
          label: isAr ? 'مكتمل' : 'Completed',
          useLabelSize: useLabelSize,
        );
    }
  }

  factory OrderStatusBadge.fromInvoicingStatus({
    required SalesOrdersPalette palette,
    required SalesOrdersLanguage language,
    required InvoicingStatus status,
    bool useLabelSize = false,
    bool neutralOnSurface = false,
  }) {
    final bool isAr = language == SalesOrdersLanguage.ar;
    switch (status) {
      case InvoicingStatus.unbilled:
        return OrderStatusBadge(
          palette: palette,
          tone: neutralOnSurface
              ? StatusBadgeTone.surface
              : StatusBadgeTone.subtle,
          icon: Icons.receipt_long_outlined,
          label: isAr ? 'غير مفوتر' : 'Unbilled',
          useLabelSize: useLabelSize,
        );
      case InvoicingStatus.partial:
        return OrderStatusBadge(
          palette: palette,
          tone: StatusBadgeTone.info,
          icon: Icons.receipt_long_outlined,
          label: isAr ? 'جزئي' : 'Partial',
          useLabelSize: useLabelSize,
        );
      case InvoicingStatus.invoiced:
        return OrderStatusBadge(
          palette: palette,
          tone: StatusBadgeTone.success,
          icon: Icons.receipt_long_outlined,
          label: isAr ? 'مفوتر بالكامل' : 'Fully Invoiced',
          useLabelSize: useLabelSize,
        );
    }
  }

  factory OrderStatusBadge.fromPaymentStatus({
    required SalesOrdersPalette palette,
    required SalesOrdersLanguage language,
    required PaymentStatus status,
    bool useLabelSize = false,
    bool neutralOnSurface = false,
  }) {
    final bool isAr = language == SalesOrdersLanguage.ar;
    switch (status) {
      case PaymentStatus.unpaid:
        return OrderStatusBadge(
          palette: palette,
          tone: neutralOnSurface
              ? StatusBadgeTone.surface
              : StatusBadgeTone.subtle,
          icon: Icons.payments_outlined,
          label: isAr ? 'غير مدفوع' : 'Unpaid',
          useLabelSize: useLabelSize,
        );
      case PaymentStatus.partial:
        return OrderStatusBadge(
          palette: palette,
          tone: StatusBadgeTone.warning,
          icon: Icons.payments_outlined,
          label: isAr ? 'جزئي' : 'Partial',
          useLabelSize: useLabelSize,
        );
      case PaymentStatus.paid:
        return OrderStatusBadge(
          palette: palette,
          tone: StatusBadgeTone.success,
          icon: Icons.payments_outlined,
          label: isAr ? 'مدفوع بالكامل' : 'Paid',
          useLabelSize: useLabelSize,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    Border? border;

    switch (tone) {
      case StatusBadgeTone.info:
        bg = palette.info;
        fg = palette.onInfo;
        break;
      case StatusBadgeTone.success:
        bg = palette.success;
        fg = palette.onSuccess;
        break;
      case StatusBadgeTone.warning:
        bg = palette.warning;
        fg = palette.onWarning;
        break;
      case StatusBadgeTone.danger:
        bg = palette.danger;
        fg = palette.onDanger;
        break;
      case StatusBadgeTone.subtle:
        bg = palette.subtle;
        fg = palette.onSubtle;
        border = Border.all(color: palette.borderDefault, width: 1);
        break;
      case StatusBadgeTone.surface:
        bg = palette.surface;
        fg = palette.onSurface;
        border = Border.all(color: palette.borderDefault, width: 1);
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: useLabelSize
            ? SalesOrdersSpacing.md
            : SalesOrdersSpacing.sm,
        vertical: SalesOrdersSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(SalesOrdersRadii.pill),
        border: border,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: SalesOrdersSpacing.xs),
          ],
          Text(
            label,
            style: useLabelSize
                ? SalesOrdersTypography.label(fg)
                : SalesOrdersTypography.caption(fg, weight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 8. ORDER WORKSPACE DETAIL WIDGETS
// ============================================================================

class OrderFourDimensionStatusStrip extends StatelessWidget {
  final SalesOrdersPalette palette;
  final SalesOrdersLanguage language;
  final SalesOrderModel order;

  const OrderFourDimensionStatusStrip({
    super.key,
    required this.palette,
    required this.language,
    required this.order,
  });

  bool get _isAr => language == SalesOrdersLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final int crossAxisCount = width >= 1024 ? 4 : (width >= 640 ? 2 : 1);

    final List<Widget> cells = [
      _DimensionStatusCell(
        palette: palette,
        label: _isAr ? 'حالة الأمر' : 'Order Status',
        badge: OrderStatusBadge.fromOrderStatus(
          palette: palette,
          language: language,
          status: order.orderStatus,
          useLabelSize: true,
        ),
      ),
      _DimensionStatusCell(
        palette: palette,
        label: _isAr ? 'حالة التسليم' : 'Delivery Status',
        badge: OrderStatusBadge.fromDeliveryStatus(
          palette: palette,
          language: language,
          status: order.deliveryStatus,
          useLabelSize: true,
          neutralOnSurface: true,
        ),
      ),
      _DimensionStatusCell(
        palette: palette,
        label: _isAr ? 'حالة الفوترة' : 'Invoicing Status',
        badge: OrderStatusBadge.fromInvoicingStatus(
          palette: palette,
          language: language,
          status: order.invoicingStatus,
          useLabelSize: true,
          neutralOnSurface: true,
        ),
      ),
      _DimensionStatusCell(
        palette: palette,
        label: _isAr ? 'حالة الدفع' : 'Payment Status',
        badge: OrderStatusBadge.fromPaymentStatus(
          palette: palette,
          language: language,
          status: order.paymentStatus,
          useLabelSize: true,
          neutralOnSurface: true,
        ),
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(SalesOrdersSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(SalesOrdersRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: SalesOrdersSpacing.md,
            runSpacing: SalesOrdersSpacing.sm,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: SalesOrdersSpacing.md,
                runSpacing: SalesOrdersSpacing.xs,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _isAr ? 'أمر البيع ' : 'Sales Order ',
                        style: SalesOrdersTypography.heading(palette.onSurface),
                      ),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          order.orderNumber,
                          style: SalesOrdersTypography.heading(
                            palette.onSurface,
                            numeric: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    _isAr
                        ? 'العميل: ${order.customerName(language)} · سياسة الفوترة: ${order.billingPolicy(language)}'
                        : 'Customer: ${order.customerName(language)} · Billing Policy: ${order.billingPolicy(language)}',
                    style: SalesOrdersTypography.caption(
                      palette.onSurfaceSecondary,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _isAr ? 'النسخة: ' : 'Version: ',
                    style: SalesOrdersTypography.caption(
                      palette.onSurfaceSecondary,
                    ),
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      order.version,
                      style: SalesOrdersTypography.numeric(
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
          const SizedBox(height: SalesOrdersSpacing.md),
          if (crossAxisCount == 4)
            Row(
              children: [
                Expanded(child: cells[0]),
                const SizedBox(width: SalesOrdersSpacing.md),
                Expanded(child: cells[1]),
                const SizedBox(width: SalesOrdersSpacing.md),
                Expanded(child: cells[2]),
                const SizedBox(width: SalesOrdersSpacing.md),
                Expanded(child: cells[3]),
              ],
            )
          else if (crossAxisCount == 2)
            Column(
              children: [
                Row(
                  children: [
                    Expanded(child: cells[0]),
                    const SizedBox(width: SalesOrdersSpacing.md),
                    Expanded(child: cells[1]),
                  ],
                ),
                const SizedBox(height: SalesOrdersSpacing.md),
                Row(
                  children: [
                    Expanded(child: cells[2]),
                    const SizedBox(width: SalesOrdersSpacing.md),
                    Expanded(child: cells[3]),
                  ],
                ),
              ],
            )
          else
            Column(
              children: [
                cells[0],
                const SizedBox(height: SalesOrdersSpacing.md),
                cells[1],
                const SizedBox(height: SalesOrdersSpacing.md),
                cells[2],
                const SizedBox(height: SalesOrdersSpacing.md),
                cells[3],
              ],
            ),
        ],
      ),
    );
  }
}

class _DimensionStatusCell extends StatelessWidget {
  final SalesOrdersPalette palette;
  final String label;
  final Widget badge;

  const _DimensionStatusCell({
    required this.palette,
    required this.label,
    required this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SalesOrdersSpacing.sm),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(SalesOrdersRadii.control),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: SalesOrdersTypography.caption(palette.onSurfaceSecondary),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: SalesOrdersSpacing.sm),
          badge,
        ],
      ),
    );
  }
}

class CreditBlockedAlertBanner extends StatelessWidget {
  final SalesOrdersPalette palette;
  final SalesOrdersLanguage language;

  const CreditBlockedAlertBanner({
    super.key,
    required this.palette,
    required this.language,
  });

  bool get _isAr => language == SalesOrdersLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SalesOrdersSpacing.md),
      decoration: BoxDecoration(
        color: palette.danger,
        borderRadius: BorderRadius.circular(SalesOrdersRadii.card),
        border: Border.all(
          color: palette.onDanger.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.gpp_maybe_outlined, size: 20, color: palette.onDanger),
          const SizedBox(width: SalesOrdersSpacing.md),
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  _isAr
                      ? 'تعذر المتابعة: العميل محظور ائتمانيًا أو تجاوز الحد الائتماني المسموح ('
                      : 'Cannot proceed: Customer is credit blocked or exceeded allowed credit limit (',
                  style: SalesOrdersTypography.body(palette.onDanger),
                ),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '409 credit_blocked',
                    style: SalesOrdersTypography.numeric(palette.onDanger),
                  ),
                ),
                Text(').', style: SalesOrdersTypography.body(palette.onDanger)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OrderLinesTable extends StatelessWidget {
  final SalesOrdersPalette palette;
  final SalesOrdersLanguage language;
  final List<SalesOrderLineModel> lines;

  const OrderLinesTable({
    super.key,
    required this.palette,
    required this.language,
    required this.lines,
  });

  bool get _isAr => language == SalesOrdersLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final String lineCountText = _isAr
        ? (lines.length == 2 ? 'سطران' : '${lines.length} أسطر')
        : '${lines.length} lines';

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(SalesOrdersRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: SalesOrdersSpacing.lg,
              vertical: SalesOrdersSpacing.md,
            ),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: palette.borderDefault, width: 1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _isAr ? 'بنود أمر البيع' : 'Sales Order Lines',
                  style: SalesOrdersTypography.heading(palette.onSurface),
                ),
                Text(
                  lineCountText,
                  style: SalesOrdersTypography.caption(
                    palette.onSurfaceSecondary,
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 680),
              child: Table(
                columnWidths: const {
                  0: FlexColumnWidth(2.4),
                  1: FlexColumnWidth(0.8),
                  2: FlexColumnWidth(1.2),
                  3: FlexColumnWidth(1.1),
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
                        bottom: BorderSide(
                          color: palette.borderDefault,
                          width: 1,
                        ),
                      ),
                    ),
                    children: [
                      _TableHeaderCell(
                        palette: palette,
                        label: _isAr ? 'الصنف' : 'Item',
                      ),
                      _TableHeaderCell(
                        palette: palette,
                        label: _isAr ? 'الكمية' : 'Qty',
                        alignEnd: true,
                      ),
                      _TableHeaderCell(
                        palette: palette,
                        label: _isAr ? 'سعر الوحدة' : 'Unit Price',
                        alignEnd: true,
                      ),
                      _TableHeaderCell(
                        palette: palette,
                        label: _isAr ? 'الضريبة' : 'Tax',
                        alignEnd: true,
                      ),
                      _TableHeaderCell(
                        palette: palette,
                        label: _isAr ? 'إجمالي السطر' : 'Line Total',
                        alignEnd: true,
                      ),
                    ],
                  ),
                  ...List<TableRow>.generate(lines.length, (int index) {
                    final SalesOrderLineModel line = lines[index];
                    return TableRow(
                      decoration: BoxDecoration(
                        color: index.isOdd
                            ? palette.subtle.withValues(alpha: 0.4)
                            : palette.surface,
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: SalesOrdersSpacing.md,
                            vertical: SalesOrdersSpacing.sm,
                          ),
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                '${line.name(language)} (',
                                style: SalesOrdersTypography.body(
                                  palette.onSurface,
                                ),
                              ),
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  line.sku,
                                  style: SalesOrdersTypography.numeric(
                                    palette.onSurface,
                                  ),
                                ),
                              ),
                              Text(
                                ')',
                                style: SalesOrdersTypography.body(
                                  palette.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _NumericLineCell(
                          palette: palette,
                          text: '${line.quantity}',
                        ),
                        _NumericLineCell(
                          palette: palette,
                          text: formatOrderAmount(
                            line.unitPrice,
                            line.currency,
                          ),
                        ),
                        _NumericLineCell(
                          palette: palette,
                          text: formatOrderAmount(
                            line.taxAmount,
                            line.currency,
                          ),
                        ),
                        _NumericLineCell(
                          palette: palette,
                          text: formatOrderAmount(
                            line.lineTotal,
                            line.currency,
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NumericLineCell extends StatelessWidget {
  final SalesOrdersPalette palette;
  final String text;

  const _NumericLineCell({required this.palette, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SalesOrdersSpacing.md,
        vertical: SalesOrdersSpacing.sm,
      ),
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            text,
            style: SalesOrdersTypography.numeric(palette.onSurface),
          ),
        ),
      ),
    );
  }
}

class OrderApprovalsPanel extends StatelessWidget {
  final SalesOrdersPalette palette;
  final SalesOrdersLanguage language;
  final List<SalesOrderApprovalModel> approvals;

  const OrderApprovalsPanel({
    super.key,
    required this.palette,
    required this.language,
    required this.approvals,
  });

  bool get _isAr => language == SalesOrdersLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SalesOrdersSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(SalesOrdersRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: SalesOrdersSpacing.md,
            children: [
              Text(
                _isAr ? 'سجل الاعتمادات المطلوبة' : 'Required Approvals Log',
                style: SalesOrdersTypography.heading(palette.onSurface),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _isAr ? 'سياسة فصل المهام (' : 'Segregation of Duties (',
                    style: SalesOrdersTypography.caption(
                      palette.onSurfaceSecondary,
                    ),
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      'SoD',
                      style: SalesOrdersTypography.numeric(
                        palette.onSurfaceSecondary,
                        fontSize: 12,
                        weight: FontWeight.w400,
                      ),
                    ),
                  ),
                  Text(
                    ')',
                    style: SalesOrdersTypography.caption(
                      palette.onSurfaceSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: SalesOrdersSpacing.md),
          if (approvals.isEmpty)
            Text(
              _isAr
                  ? 'لا توجد اعتمادات مطلوبة لهذا الأمر.'
                  : 'No approvals required for this order.',
              style: SalesOrdersTypography.body(palette.onSurfaceSecondary),
            )
          else
            Column(
              children: List<Widget>.generate(approvals.length, (int idx) {
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: idx < approvals.length - 1
                        ? SalesOrdersSpacing.sm
                        : 0,
                  ),
                  child: _ApprovalItemCard(
                    palette: palette,
                    language: language,
                    approval: approvals[idx],
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }
}

class _ApprovalItemCard extends StatelessWidget {
  final SalesOrdersPalette palette;
  final SalesOrdersLanguage language;
  final SalesOrderApprovalModel approval;

  const _ApprovalItemCard({
    required this.palette,
    required this.language,
    required this.approval,
  });

  bool get _isAr => language == SalesOrdersLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final bool isDiscount = approval.type == ApprovalType.discount;

    final Color typeBg = isDiscount ? palette.info : palette.danger;
    final Color typeFg = isDiscount ? palette.onInfo : palette.onDanger;
    final String typeCode = isDiscount ? 'DISCOUNT' : 'CREDIT';

    OrderStatusBadge statusBadge;
    switch (approval.status) {
      case ApprovalStatus.pending:
        statusBadge = OrderStatusBadge(
          palette: palette,
          tone: StatusBadgeTone.warning,
          icon: Icons.hourglass_top,
          label: _isAr ? 'بانتظار الاعتماد' : 'Pending Approval',
        );
        break;
      case ApprovalStatus.blockedBySoD:
        statusBadge = OrderStatusBadge(
          palette: palette,
          tone: StatusBadgeTone.warning,
          icon: Icons.lock_outline,
          label: _isAr ? 'محظور بفصل المهام' : 'Blocked by SoD',
        );
        break;
      case ApprovalStatus.approved:
        statusBadge = OrderStatusBadge(
          palette: palette,
          tone: StatusBadgeTone.success,
          icon: Icons.check_circle_outline,
          label: _isAr ? 'معتمد' : 'Approved',
        );
        break;
    }

    return Container(
      padding: const EdgeInsets.all(SalesOrdersSpacing.md),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(SalesOrdersRadii.control),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: SalesOrdersSpacing.md,
        runSpacing: SalesOrdersSpacing.sm,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: SalesOrdersSpacing.sm,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SalesOrdersSpacing.sm,
                      vertical: SalesOrdersSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: typeBg,
                      borderRadius: BorderRadius.circular(
                        SalesOrdersRadii.pill,
                      ),
                    ),
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        typeCode,
                        style: SalesOrdersTypography.numeric(
                          typeFg,
                          fontSize: 12,
                          weight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    approval.title(language),
                    style: SalesOrdersTypography.label(palette.onSurface),
                  ),
                ],
              ),
              const SizedBox(height: SalesOrdersSpacing.xs),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _isAr
                        ? 'طالب الاعتماد: ${approval.requester(language)} · '
                        : 'Requested by: ${approval.requester(language)} · ',
                    style: SalesOrdersTypography.caption(
                      palette.onSurfaceSecondary,
                    ),
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      approval.requestedDate,
                      style: SalesOrdersTypography.numeric(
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
          statusBadge,
        ],
      ),
    );
  }
}

// ============================================================================
// 9. STICKY SUMMARY & ACTION BAR + IRREVERSIBLE CANCEL MODAL
// ============================================================================

class OrderStickySummaryCard extends StatelessWidget {
  final SalesOrdersPalette palette;
  final SalesOrdersLanguage language;
  final SalesOrderModel order;
  final bool isConfirming;
  final bool isCancelling;
  final VoidCallback onConfirmTap;
  final VoidCallback onCancelTap;

  const OrderStickySummaryCard({
    super.key,
    required this.palette,
    required this.language,
    required this.order,
    required this.isConfirming,
    required this.isCancelling,
    required this.onConfirmTap,
    required this.onCancelTap,
  });

  bool get _isAr => language == SalesOrdersLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final String sodMessage = _isAr
        ? 'لا يمكن اعتماد هذا المستند لأنك منشئه/طالبه (قاعدة فصل المهام).'
        : 'You cannot approve this document because you created or requested it (Segregation of Duties).';

    return Container(
      padding: const EdgeInsets.all(SalesOrdersSpacing.xl),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(SalesOrdersRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _isAr ? 'ملخص وإجراءات الأمر' : 'Order Summary & Actions',
            style: SalesOrdersTypography.heading(palette.onSurface),
          ),
          const SizedBox(height: SalesOrdersSpacing.lg),
          _SummaryMetricRow(
            palette: palette,
            label: _isAr ? 'المجموع الفرعي' : 'Subtotal',
            value:
                '${formatOrderAmount(order.subtotal, order.currency)} ${order.currency}',
          ),
          const SizedBox(height: SalesOrdersSpacing.md),
          _SummaryMetricRow(
            palette: palette,
            label: _isAr ? 'إجمالي الضريبة' : 'Total Tax',
            value:
                '${formatOrderAmount(order.taxTotal, order.currency)} ${order.currency}',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: SalesOrdersSpacing.md,
            ),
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
                _isAr ? 'الإجمالي النهائي' : 'Grand Total',
                style: SalesOrdersTypography.heading(palette.onSurface),
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: formatOrderAmount(
                          order.grandTotal,
                          order.currency,
                        ),
                        style: SalesOrdersTypography.heading(
                          palette.onSurface,
                          numeric: true,
                        ),
                      ),
                      TextSpan(
                        text: ' ${order.currency}',
                        style: SalesOrdersTypography.numeric(
                          palette.onSurfaceSecondary,
                          fontSize: 12,
                          weight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: SalesOrdersSpacing.lg),
          SalesOrdersActionButton(
            palette: palette,
            variant: SalesOrdersButtonVariant.primary,
            icon: Icons.verified_outlined,
            label: _isAr ? 'تأكيد الأمر' : 'Confirm Order',
            fullWidth: true,
            isLoading: isConfirming,
            isDisabled: !order.canConfirm,
            onTap: onConfirmTap,
          ),
          const SizedBox(height: SalesOrdersSpacing.sm),
          Tooltip(
            message: sodMessage,
            child: SalesOrdersActionButton(
              palette: palette,
              variant: SalesOrdersButtonVariant.disabledLocked,
              icon: Icons.lock_outline,
              label: _isAr ? 'اعتماد الأمر' : 'Approve Order',
              fullWidth: true,
              isDisabled: true,
              onTap: () {},
            ),
          ),
          if (order.hasSoDBlock) ...[
            const SizedBox(height: SalesOrdersSpacing.sm),
            Container(
              padding: const EdgeInsets.all(SalesOrdersSpacing.sm),
              decoration: BoxDecoration(
                color: palette.warning,
                borderRadius: BorderRadius.circular(SalesOrdersRadii.control),
              ),
              child: Text(
                sodMessage,
                style: SalesOrdersTypography.caption(palette.onWarning),
              ),
            ),
          ],
          const SizedBox(height: SalesOrdersSpacing.sm),
          SalesOrdersActionButton(
            palette: palette,
            variant: SalesOrdersButtonVariant.dangerOutlined,
            icon: Icons.cancel_outlined,
            label: _isAr ? 'إلغاء الأمر' : 'Cancel Order',
            fullWidth: true,
            isLoading: isCancelling,
            isDisabled: !order.canCancel,
            onTap: onCancelTap,
          ),
        ],
      ),
    );
  }
}

class _SummaryMetricRow extends StatelessWidget {
  final SalesOrdersPalette palette;
  final String label;
  final String value;

  const _SummaryMetricRow({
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
          style: SalesOrdersTypography.body(palette.onSurfaceSecondary),
        ),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            value,
            style: SalesOrdersTypography.numeric(palette.onSurface),
          ),
        ),
      ],
    );
  }
}

class CancelOrderConfirmationDialog extends StatelessWidget {
  final SalesOrdersPalette palette;
  final SalesOrdersLanguage language;
  final String orderNumber;

  const CancelOrderConfirmationDialog({
    super.key,
    required this.palette,
    required this.language,
    required this.orderNumber,
  });

  bool get _isAr => language == SalesOrdersLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SalesOrdersRadii.card),
        side: BorderSide(color: palette.borderDefault, width: 1),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(SalesOrdersSpacing.xl),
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
                      color: palette.danger,
                      borderRadius: BorderRadius.circular(
                        SalesOrdersRadii.pill,
                      ),
                    ),
                    child: Icon(
                      Icons.warning_amber_rounded,
                      size: 20,
                      color: palette.onDanger,
                    ),
                  ),
                  const SizedBox(width: SalesOrdersSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isAr
                              ? 'تأكيد إلغاء أمر البيع'
                              : 'Confirm Sales Order Cancellation',
                          style: SalesOrdersTypography.heading(
                            palette.onSurface,
                          ),
                        ),
                        const SizedBox(height: SalesOrdersSpacing.xs),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              _isAr ? 'إلغاء أمر البيع ' : 'Cancelling order ',
                              style: SalesOrdersTypography.body(
                                palette.onSurfaceSecondary,
                              ),
                            ),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                orderNumber,
                                style: SalesOrdersTypography.numeric(
                                  palette.onSurface,
                                ),
                              ),
                            ),
                            Text(
                              _isAr
                                  ? ' إجراء نهائي لا يمكن التراجع عنه. هل تريد المتابعة؟'
                                  : ' is a permanent action that cannot be undone. Continue?',
                              style: SalesOrdersTypography.body(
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
              const SizedBox(height: SalesOrdersSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SalesOrdersActionButton(
                    palette: palette,
                    variant: SalesOrdersButtonVariant.secondary,
                    label: _isAr ? 'تراجع' : 'Go Back',
                    onTap: () => Navigator.of(context).pop(false),
                  ),
                  const SizedBox(width: SalesOrdersSpacing.sm),
                  SalesOrdersActionButton(
                    palette: palette,
                    variant: SalesOrdersButtonVariant.dangerSolid,
                    label: _isAr
                        ? 'تأكيد الإلغاء النهائي'
                        : 'Confirm Permanent Cancellation',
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

// ============================================================================
// 10. REUSABLE STATEFUL BUTTONS (Hover / Press / Disabled / Loading)
// ============================================================================

enum SalesOrdersButtonVariant {
  primary,
  secondary,
  dangerOutlined,
  dangerSolid,
  disabledLocked,
}

class SalesOrdersActionButton extends StatefulWidget {
  final SalesOrdersPalette palette;
  final SalesOrdersButtonVariant variant;
  final IconData? icon;
  final String label;
  final VoidCallback onTap;
  final bool fullWidth;
  final bool compact;
  final bool isDisabled;
  final bool isLoading;

  const SalesOrdersActionButton({
    super.key,
    required this.palette,
    required this.variant,
    this.icon,
    required this.label,
    required this.onTap,
    this.fullWidth = false,
    this.compact = false,
    this.isDisabled = false,
    this.isLoading = false,
  });

  @override
  State<SalesOrdersActionButton> createState() =>
      _SalesOrdersActionButtonState();
}

class _SalesOrdersActionButtonState extends State<SalesOrdersActionButton> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final bool effectiveDisabled = widget.isDisabled || widget.isLoading;
    final SalesOrdersPalette p = widget.palette;

    Color bg;
    Color fg;
    Color borderColor;

    switch (widget.variant) {
      case SalesOrdersButtonVariant.primary:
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
      case SalesOrdersButtonVariant.secondary:
        bg = effectiveDisabled
            ? p.surface
            : (_hovered || _pressed ? p.subtle : p.surface);
        fg = effectiveDisabled ? p.onSurfaceSecondary : p.onSurface;
        borderColor = effectiveDisabled ? p.borderDefault : p.borderControl;
        break;
      case SalesOrdersButtonVariant.dangerOutlined:
        bg = effectiveDisabled
            ? p.surface
            : (_hovered || _pressed ? p.danger : p.surface);
        fg = effectiveDisabled ? p.onSurfaceSecondary : p.onDanger;
        borderColor = effectiveDisabled ? p.borderDefault : p.onDanger;
        break;
      case SalesOrdersButtonVariant.dangerSolid:
        bg = effectiveDisabled
            ? p.onDanger.withValues(alpha: 0.5)
            : (_hovered || _pressed
                  ? p.onDanger.withValues(alpha: 0.9)
                  : p.onDanger);
        fg = p.onPrimary;
        borderColor = p.onDanger;
        break;
      case SalesOrdersButtonVariant.disabledLocked:
        bg = p.subtle;
        fg = p.onSurfaceSecondary;
        borderColor = p.borderDefault;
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
            duration: SalesOrdersMotion.stateChange,
            curve: SalesOrdersMotion.stateCurve,
            width: widget.fullWidth ? double.infinity : null,
            constraints: BoxConstraints(minHeight: widget.compact ? 32 : 36),
            padding: EdgeInsets.symmetric(
              horizontal: widget.compact
                  ? SalesOrdersSpacing.md
                  : SalesOrdersSpacing.lg,
              vertical: widget.compact
                  ? SalesOrdersSpacing.xs
                  : SalesOrdersSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(SalesOrdersRadii.control),
              border: Border.all(
                color: _focused ? p.focusRing : borderColor,
                width: _focused ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: widget.fullWidth
                  ? MainAxisSize.max
                  : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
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
                  const SizedBox(width: SalesOrdersSpacing.sm),
                ] else if (widget.icon != null) ...[
                  Icon(widget.icon, size: 18, color: fg),
                  const SizedBox(width: SalesOrdersSpacing.sm),
                ],
                Text(
                  widget.label,
                  style: widget.compact
                      ? SalesOrdersTypography.caption(
                          fg,
                          weight: FontWeight.w500,
                        )
                      : SalesOrdersTypography.label(fg),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SalesOrdersIconButton extends StatefulWidget {
  final SalesOrdersPalette palette;
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const SalesOrdersIconButton({
    super.key,
    required this.palette,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  State<SalesOrdersIconButton> createState() => _SalesOrdersIconButtonState();
}

class _SalesOrdersIconButtonState extends State<SalesOrdersIconButton> {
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
              duration: SalesOrdersMotion.stateChange,
              curve: SalesOrdersMotion.stateCurve,
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _hovered
                    ? widget.palette.subtle
                    : widget.palette.surface,
                borderRadius: BorderRadius.circular(SalesOrdersRadii.control),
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
