import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ============================================================================
// 1. DESIGN SYSTEM TOKENS (WCAG 2.2 AA — Light & Dark Modes)
//    Note: Per DESIGN.md, this system uses flat neutral surfaces and 1px
//    borders with zero decorative gradients.
// ============================================================================

class PaymentsPalette {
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

  const PaymentsPalette({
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

  static const PaymentsPalette light = PaymentsPalette(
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

  static const PaymentsPalette dark = PaymentsPalette(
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

class PaymentsSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class PaymentsRadii {
  static const double control = 6;
  static const double card = 6;
  static const double pill = 9999;
}

class PaymentsMotion {
  static const Duration stateChange = Duration(milliseconds: 100);
  static const Duration surfaceEnter = Duration(milliseconds: 180);
  static const Duration surfaceExit = Duration(milliseconds: 150);
  static const Curve stateCurve = Curves.easeOut;
}

class PaymentsTypography {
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

enum PaymentsLanguage { ar, en }

enum PaymentType { payment, advance }

enum PaymentsWorkspaceTab { recordPayment, allocateInvoices, issueRefund }

class PaymentsScopeModel {
  final String tenantId;
  final String companyId;
  final String userNameAr;
  final String userNameEn;
  final String userInitial;

  const PaymentsScopeModel({
    required this.tenantId,
    required this.companyId,
    required this.userNameAr,
    required this.userNameEn,
    required this.userInitial,
  });

  String userName(PaymentsLanguage lang) =>
      lang == PaymentsLanguage.ar ? userNameAr : userNameEn;
}

class PaymentsNavItemModel {
  final String id;
  final String section;
  final String titleAr;
  final String titleEn;
  final IconData icon;
  final bool isActive;
  final bool isDisabled;

  const PaymentsNavItemModel({
    required this.id,
    required this.section,
    required this.titleAr,
    required this.titleEn,
    required this.icon,
    this.isActive = false,
    this.isDisabled = false,
  });

  String title(PaymentsLanguage lang) =>
      lang == PaymentsLanguage.ar ? titleAr : titleEn;
}

class PaymentRecordModel {
  final String reference;
  final String customerNameAr;
  final String customerNameEn;
  final PaymentType type;
  final double amount;
  final double unallocatedBalance;
  final String currency;
  final String receivedDate;

  const PaymentRecordModel({
    required this.reference,
    required this.customerNameAr,
    required this.customerNameEn,
    required this.type,
    required this.amount,
    required this.unallocatedBalance,
    required this.currency,
    required this.receivedDate,
  });

  String customerName(PaymentsLanguage lang) =>
      lang == PaymentsLanguage.ar ? customerNameAr : customerNameEn;

  PaymentRecordModel copyWith({double? unallocatedBalance}) {
    return PaymentRecordModel(
      reference: reference,
      customerNameAr: customerNameAr,
      customerNameEn: customerNameEn,
      type: type,
      amount: amount,
      unallocatedBalance: unallocatedBalance ?? this.unallocatedBalance,
      currency: currency,
      receivedDate: receivedDate,
    );
  }
}

class OpenInvoiceAllocationModel {
  final String invoiceNumber;
  final double openBalance;
  final double allocatedAmount;
  final String currency;

  const OpenInvoiceAllocationModel({
    required this.invoiceNumber,
    required this.openBalance,
    required this.allocatedAmount,
    required this.currency,
  });

  bool get isValid => allocatedAmount >= 0 && allocatedAmount <= openBalance;

  OpenInvoiceAllocationModel copyWith({
    double? openBalance,
    double? allocatedAmount,
  }) {
    return OpenInvoiceAllocationModel(
      invoiceNumber: invoiceNumber,
      openBalance: openBalance ?? this.openBalance,
      allocatedAmount: allocatedAmount ?? this.allocatedAmount,
      currency: currency,
    );
  }
}

class PaymentsAllocationData {
  final PaymentsScopeModel scope;
  final List<PaymentsNavItemModel> navItems;
  final List<PaymentRecordModel> payments;
  final List<OpenInvoiceAllocationModel> openInvoices;
  final List<String> customerOptionsAr;
  final List<String> customerOptionsEn;

  const PaymentsAllocationData({
    required this.scope,
    required this.navItems,
    required this.payments,
    required this.openInvoices,
    required this.customerOptionsAr,
    required this.customerOptionsEn,
  });

  factory PaymentsAllocationData.sample() {
    return const PaymentsAllocationData(
      scope: PaymentsScopeModel(
        tenantId: 'tenant-01',
        companyId: 'comp-ye-01',
        userNameAr: 'مدير المبيعات',
        userNameEn: 'Sales Manager',
        userInitial: 'م',
      ),
      navItems: [
        PaymentsNavItemModel(
          id: 'reports',
          section: 'ready',
          titleAr: 'التقارير والعمليات',
          titleEn: 'Reports & Ops',
          icon: Icons.bar_chart_outlined,
        ),
        PaymentsNavItemModel(
          id: 'catalog',
          section: 'ready',
          titleAr: 'كتالوج المنتجات',
          titleEn: 'Product Catalog',
          icon: Icons.inventory_2_outlined,
        ),
        PaymentsNavItemModel(
          id: 'pricing',
          section: 'ready',
          titleAr: 'محاكي التسعير',
          titleEn: 'Pricing Simulator',
          icon: Icons.calculate_outlined,
        ),
        PaymentsNavItemModel(
          id: 'customers',
          section: 'commerce',
          titleAr: 'العملاء',
          titleEn: 'Customers',
          icon: Icons.group_outlined,
        ),
        PaymentsNavItemModel(
          id: 'quotations',
          section: 'commerce',
          titleAr: 'عروض الأسعار',
          titleEn: 'Quotations',
          icon: Icons.request_quote_outlined,
        ),
        PaymentsNavItemModel(
          id: 'orders',
          section: 'commerce',
          titleAr: 'أوامر البيع',
          titleEn: 'Sales Orders',
          icon: Icons.shopping_cart_outlined,
        ),
        PaymentsNavItemModel(
          id: 'deliveries',
          section: 'commerce',
          titleAr: 'التسليمات',
          titleEn: 'Deliveries',
          icon: Icons.local_shipping_outlined,
        ),
        PaymentsNavItemModel(
          id: 'invoices',
          section: 'commerce',
          titleAr: 'الفواتير',
          titleEn: 'Invoices',
          icon: Icons.receipt_long_outlined,
        ),
        PaymentsNavItemModel(
          id: 'payments',
          section: 'commerce',
          titleAr: 'المدفوعات',
          titleEn: 'Payments',
          icon: Icons.payments_outlined,
          isActive: true,
        ),
        PaymentsNavItemModel(
          id: 'returns',
          section: 'commerce',
          titleAr: 'المرتجعات',
          titleEn: 'Returns',
          icon: Icons.assignment_return_outlined,
          isDisabled: true,
        ),
      ],
      payments: [
        PaymentRecordModel(
          reference: 'PAY-2026-00521',
          customerNameAr: 'شركة النخبة للتجارة والمقاولات',
          customerNameEn: 'Al-Nukhba Trading & Contracting Co.',
          type: PaymentType.payment,
          amount: 100000.000,
          unallocatedBalance: 65000.000,
          currency: 'YER',
          receivedDate: '2026-12-10',
        ),
        PaymentRecordModel(
          reference: 'ADV-2026-00118',
          customerNameAr: 'مؤسسة الأفق للتوريدات الصناعية',
          customerNameEn: 'Al-Ufuq Industrial Supplies Est.',
          type: PaymentType.advance,
          amount: 25000.00,
          unallocatedBalance: 25000.00,
          currency: 'SAR',
          receivedDate: '2026-12-08',
        ),
      ],
      openInvoices: [
        OpenInvoiceAllocationModel(
          invoiceNumber: 'INV-2026-00304',
          openBalance: 45000.000,
          allocatedAmount: 45000.000,
          currency: 'YER',
        ),
        OpenInvoiceAllocationModel(
          invoiceNumber: 'INV-2026-00298',
          openBalance: 84000.000,
          allocatedAmount: 20000.000,
          currency: 'YER',
        ),
      ],
      customerOptionsAr: [
        'شركة النخبة للتجارة والمقاولات',
        'مؤسسة الأفق للتوريدات الصناعية',
      ],
      customerOptionsEn: [
        'Al-Nukhba Trading & Contracting Co.',
        'Al-Ufuq Industrial Supplies Est.',
      ],
    );
  }
}

// ============================================================================
// 3. FORMATTING HELPERS
// ============================================================================

String formatPaymentMoney(double value, String currency) {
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

class PaymentsAllocationScreen extends StatefulWidget {
  final PaymentsAllocationData data;
  final bool initialDarkMode;
  final PaymentsLanguage initialLanguage;
  final ValueChanged<double>? onAllocationConfirmed;
  final ValueChanged<PaymentRecordModel>? onPaymentRecorded;
  final ValueChanged<double>? onRefundIssued;
  final ValueChanged<String>? onNavigate;

  const PaymentsAllocationScreen({
    super.key,
    required this.data,
    this.initialDarkMode = false,
    this.initialLanguage = PaymentsLanguage.ar,
    this.onAllocationConfirmed,
    this.onPaymentRecorded,
    this.onRefundIssued,
    this.onNavigate,
  });

  @override
  State<PaymentsAllocationScreen> createState() =>
      _PaymentsAllocationScreenState();
}

class _PaymentsAllocationScreenState extends State<PaymentsAllocationScreen> {
  late bool _isDarkMode;
  late PaymentsLanguage _language;
  late bool _isSidebarOpen;
  late List<PaymentRecordModel> _payments;
  late List<OpenInvoiceAllocationModel> _openInvoices;
  late int _selectedPaymentIndex;
  PaymentsWorkspaceTab _activeTab = PaymentsWorkspaceTab.allocateInvoices;
  bool _isConfirmingAllocation = false;

  // Record payment form state
  int _selectedCustomerIdx = 0;
  PaymentType _recordType = PaymentType.payment;
  final TextEditingController _recordAmountController = TextEditingController(
    text: '50,000.000',
  );

  // Refund form state
  final TextEditingController _refundAmountController = TextEditingController(
    text: '10,000.000',
  );
  final TextEditingController _refundReasonController = TextEditingController(
    text: 'استرداد رصيد غير مخصّص بناءً على طلب العميل',
  );

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.initialDarkMode;
    _language = widget.initialLanguage;
    _isSidebarOpen = true;
    _payments = List<PaymentRecordModel>.from(widget.data.payments);
    _openInvoices = List<OpenInvoiceAllocationModel>.from(
      widget.data.openInvoices,
    );
    _selectedPaymentIndex = 0;
  }

  @override
  void dispose() {
    _recordAmountController.dispose();
    _refundAmountController.dispose();
    _refundReasonController.dispose();
    super.dispose();
  }

  PaymentsPalette get _palette =>
      _isDarkMode ? PaymentsPalette.dark : PaymentsPalette.light;

  PaymentRecordModel get _selectedPayment => _payments[_selectedPaymentIndex];

  bool get _isAr => _language == PaymentsLanguage.ar;

  double get _totalAllocatedNow => _openInvoices.fold<double>(
    0,
    (double sum, OpenInvoiceAllocationModel inv) => sum + inv.allocatedAmount,
  );

  bool get _isAllocationValid {
    final bool linesValid = _openInvoices.every((inv) => inv.isValid);
    final bool withinBalance =
        _totalAllocatedNow <= _selectedPayment.unallocatedBalance + 0.0001;
    return linesValid && withinBalance && _totalAllocatedNow > 0;
  }

  void _updateInvoiceAllocation(int index, double amount) {
    setState(() {
      _openInvoices[index] = _openInvoices[index].copyWith(
        allocatedAmount: amount,
      );
    });
  }

  Future<void> _confirmAllocation() async {
    if (!_isAllocationValid || _isConfirmingAllocation) return;
    setState(() => _isConfirmingAllocation = true);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    final double allocated = _totalAllocatedNow;
    final double newUnallocated =
        (_selectedPayment.unallocatedBalance - allocated).clamp(
          0,
          double.infinity,
        );

    setState(() {
      _payments[_selectedPaymentIndex] = _selectedPayment.copyWith(
        unallocatedBalance: newUnallocated,
      );
      _openInvoices = _openInvoices
          .map(
            (inv) => inv.copyWith(
              openBalance: (inv.openBalance - inv.allocatedAmount).clamp(
                0,
                double.infinity,
              ),
              allocatedAmount: 0,
            ),
          )
          .toList();
      _isConfirmingAllocation = false;
    });

    widget.onAllocationConfirmed?.call(allocated);
    _showSnackBar(
      _isAr
          ? 'تم تأكيد تخصيص ${formatPaymentMoney(allocated, _selectedPayment.currency)} ${_selectedPayment.currency} بنجاح.'
          : 'Successfully allocated ${formatPaymentMoney(allocated, _selectedPayment.currency)} ${_selectedPayment.currency}.',
    );
  }

  void _resetAllocations() {
    setState(() {
      _openInvoices = _openInvoices
          .map((inv) => inv.copyWith(allocatedAmount: 0))
          .toList();
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: _palette.onSurface,
        behavior: SnackBarBehavior.floating,
        content: Text(
          message,
          style: PaymentsTypography.body(_palette.surface),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final PaymentsPalette p = _palette;
    final bool isWide = MediaQuery.of(context).size.width >= 1024;

    return Directionality(
      textDirection: _isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: p.canvas,
        body: Column(
          children: [
            PaymentsTopUtilityBar(
              palette: p,
              language: _language,
              isDarkMode: _isDarkMode,
              isSidebarOpen: _isSidebarOpen,
              scope: widget.data.scope,
              onToggleSidebar: () {
                setState(() => _isSidebarOpen = !_isSidebarOpen);
              },
              onLanguageChanged: (PaymentsLanguage lang) {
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
                    PaymentsNavigationSidebar(
                      palette: p,
                      language: _language,
                      items: widget.data.navItems,
                      onItemTap: (PaymentsNavItemModel item) {
                        if (item.isDisabled) return;
                        widget.onNavigate?.call(item.id);
                      },
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(PaymentsSpacing.xl),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1440),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                _isAr
                                    ? 'المدفوعات والتخصيص والاسترداد'
                                    : 'Payments, Allocation & Refunds',
                                style: PaymentsTypography.display(p.onSurface),
                              ),
                              const SizedBox(height: PaymentsSpacing.lg),
                              PaymentsListTable(
                                palette: p,
                                language: _language,
                                payments: _payments,
                                selectedIndex: _selectedPaymentIndex,
                                onSelectPayment: (int index) {
                                  setState(() => _selectedPaymentIndex = index);
                                },
                              ),
                              const SizedBox(height: PaymentsSpacing.lg),
                              PaymentsWorkspaceTabBar(
                                palette: p,
                                language: _language,
                                activeTab: _activeTab,
                                onTabChanged: (PaymentsWorkspaceTab tab) {
                                  setState(() => _activeTab = tab);
                                },
                              ),
                              const SizedBox(height: PaymentsSpacing.lg),
                              if (_activeTab ==
                                  PaymentsWorkspaceTab.recordPayment)
                                RecordPaymentTabPanel(
                                  palette: p,
                                  language: _language,
                                  customers: _isAr
                                      ? widget.data.customerOptionsAr
                                      : widget.data.customerOptionsEn,
                                  selectedCustomerIndex: _selectedCustomerIdx,
                                  selectedType: _recordType,
                                  amountController: _recordAmountController,
                                  onCustomerChanged: (int idx) {
                                    setState(() => _selectedCustomerIdx = idx);
                                  },
                                  onTypeChanged: (PaymentType type) {
                                    setState(() => _recordType = type);
                                  },
                                  onSubmit: () {
                                    final double parsed =
                                        double.tryParse(
                                          _recordAmountController.text
                                              .replaceAll(',', ''),
                                        ) ??
                                        50000.0;
                                    final PaymentRecordModel
                                    created = PaymentRecordModel(
                                      reference:
                                          _recordType == PaymentType.payment
                                          ? 'PAY-2026-00522'
                                          : 'ADV-2026-00119',
                                      customerNameAr: widget
                                          .data
                                          .customerOptionsAr[_selectedCustomerIdx],
                                      customerNameEn: widget
                                          .data
                                          .customerOptionsEn[_selectedCustomerIdx],
                                      type: _recordType,
                                      amount: parsed,
                                      unallocatedBalance: parsed,
                                      currency: 'YER',
                                      receivedDate: '2026-12-10',
                                    );
                                    setState(() {
                                      _payments.insert(0, created);
                                      _selectedPaymentIndex = 0;
                                      _activeTab =
                                          PaymentsWorkspaceTab.allocateInvoices;
                                    });
                                    widget.onPaymentRecorded?.call(created);
                                    _showSnackBar(
                                      _isAr
                                          ? 'تم تسجيل ${created.reference} بنجاح.'
                                          : 'Recorded ${created.reference} successfully.',
                                    );
                                  },
                                )
                              else if (_activeTab ==
                                  PaymentsWorkspaceTab.allocateInvoices)
                                AllocateInvoicesTabPanel(
                                  palette: p,
                                  language: _language,
                                  payment: _selectedPayment,
                                  invoices: _openInvoices,
                                  totalAllocatedNow: _totalAllocatedNow,
                                  isAllocationValid: _isAllocationValid,
                                  isConfirming: _isConfirmingAllocation,
                                  onAmountChanged: _updateInvoiceAllocation,
                                  onCancel: _resetAllocations,
                                  onConfirm: _confirmAllocation,
                                )
                              else
                                IssueRefundTabPanel(
                                  palette: p,
                                  language: _language,
                                  maxRefund:
                                      _selectedPayment.unallocatedBalance,
                                  currency: _selectedPayment.currency,
                                  amountController: _refundAmountController,
                                  reasonController: _refundReasonController,
                                  onSubmit: () {
                                    final double parsed =
                                        double.tryParse(
                                          _refundAmountController.text
                                              .replaceAll(',', ''),
                                        ) ??
                                        0;
                                    if (parsed <= 0 ||
                                        parsed >
                                            _selectedPayment
                                                .unallocatedBalance) {
                                      _showSnackBar(
                                        _isAr
                                            ? 'يرجى إدخال مبلغ استرداد ضمن الرصيد المتاح.'
                                            : 'Enter a refund amount within available balance.',
                                      );
                                      return;
                                    }
                                    setState(() {
                                      _payments[_selectedPaymentIndex] =
                                          _selectedPayment.copyWith(
                                            unallocatedBalance:
                                                _selectedPayment
                                                    .unallocatedBalance -
                                                parsed,
                                          );
                                    });
                                    widget.onRefundIssued?.call(parsed);
                                    _showSnackBar(
                                      _isAr
                                          ? 'تم إصدار استرداد بمبلغ ${formatPaymentMoney(parsed, _selectedPayment.currency)} ${_selectedPayment.currency}.'
                                          : 'Refund issued for ${formatPaymentMoney(parsed, _selectedPayment.currency)} ${_selectedPayment.currency}.',
                                    );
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

class PaymentsTopUtilityBar extends StatelessWidget {
  final PaymentsPalette palette;
  final PaymentsLanguage language;
  final bool isDarkMode;
  final bool isSidebarOpen;
  final PaymentsScopeModel scope;
  final VoidCallback onToggleSidebar;
  final ValueChanged<PaymentsLanguage> onLanguageChanged;
  final VoidCallback onToggleTheme;

  const PaymentsTopUtilityBar({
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

  bool get _isAr => language == PaymentsLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final bool showUserName = MediaQuery.of(context).size.width >= 640;

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: PaymentsSpacing.lg),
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
                PaymentsIconButton(
                  palette: palette,
                  icon: Icons.menu,
                  tooltip: _isAr
                      ? 'طي أو توسيع القائمة الجانبية'
                      : 'Toggle navigation sidebar',
                  onTap: onToggleSidebar,
                ),
                const SizedBox(width: PaymentsSpacing.md),
                Flexible(
                  child: Text(
                    _isAr
                        ? 'نظام المبيعات والتدفق النقدي'
                        : 'Sales & Cashflow System',
                    style: PaymentsTypography.heading(palette.onSurface),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: PaymentsSpacing.md),
                if (MediaQuery.of(context).size.width >= 900)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: PaymentsSpacing.md,
                      vertical: PaymentsSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: palette.subtle,
                      borderRadius: BorderRadius.circular(PaymentsRadii.pill),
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
                        const SizedBox(width: PaymentsSpacing.xs),
                        Text(
                          _isAr ? 'المستأجر: ' : 'Tenant: ',
                          style: PaymentsTypography.caption(
                            palette.onSurfaceSecondary,
                          ),
                        ),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            scope.tenantId,
                            style: PaymentsTypography.numeric(
                              palette.onSurface,
                              fontSize: 12,
                              weight: FontWeight.w400,
                            ),
                          ),
                        ),
                        Text(
                          _isAr ? ' · الشركة: ' : ' · Company: ',
                          style: PaymentsTypography.caption(
                            palette.onSurfaceSecondary,
                          ),
                        ),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            scope.companyId,
                            style: PaymentsTypography.numeric(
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
              const SizedBox(width: PaymentsSpacing.md),
              PaymentsIconButton(
                palette: palette,
                icon: isDarkMode
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                tooltip: _isAr
                    ? 'تبديل المظهر الفاتح والداكن'
                    : 'Toggle Light/Dark theme',
                onTap: onToggleTheme,
              ),
              const SizedBox(width: PaymentsSpacing.md),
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
  final PaymentsPalette palette;
  final PaymentsLanguage language;
  final ValueChanged<PaymentsLanguage> onChanged;

  const _LanguageTogglePill({
    required this.palette,
    required this.language,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(PaymentsSpacing.xs),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(PaymentsRadii.pill),
        border: Border.all(color: palette.borderControl, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LanguageOption(
            palette: palette,
            label: 'العربية',
            isSelected: language == PaymentsLanguage.ar,
            onTap: () => onChanged(PaymentsLanguage.ar),
          ),
          _LanguageOption(
            palette: palette,
            label: 'English',
            isSelected: language == PaymentsLanguage.en,
            onTap: () => onChanged(PaymentsLanguage.en),
          ),
        ],
      ),
    );
  }
}

class _LanguageOption extends StatefulWidget {
  final PaymentsPalette palette;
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
          duration: PaymentsMotion.stateChange,
          curve: PaymentsMotion.stateCurve,
          padding: const EdgeInsets.symmetric(
            horizontal: PaymentsSpacing.md,
            vertical: PaymentsSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? widget.palette.surface
                : Colors.transparent,
            borderRadius: BorderRadius.circular(PaymentsRadii.pill),
            border: widget.isSelected
                ? Border.all(color: widget.palette.borderDefault, width: 1)
                : null,
          ),
          child: Text(
            widget.label,
            style: PaymentsTypography.label(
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
  final PaymentsPalette palette;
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
        duration: PaymentsMotion.stateChange,
        curve: PaymentsMotion.stateCurve,
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsets.symmetric(
          horizontal: PaymentsSpacing.sm,
          vertical: PaymentsSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: _hovered ? widget.palette.subtle : widget.palette.surface,
          borderRadius: BorderRadius.circular(PaymentsRadii.control),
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
                borderRadius: BorderRadius.circular(PaymentsRadii.pill),
              ),
              child: Text(
                widget.initial,
                style: PaymentsTypography.caption(
                  widget.palette.onInfo,
                  weight: FontWeight.w500,
                ),
              ),
            ),
            if (widget.showName) ...[
              const SizedBox(width: PaymentsSpacing.sm),
              Text(
                widget.name,
                style: PaymentsTypography.label(widget.palette.onSurface),
              ),
            ],
            const SizedBox(width: PaymentsSpacing.sm),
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

class PaymentsNavigationSidebar extends StatelessWidget {
  final PaymentsPalette palette;
  final PaymentsLanguage language;
  final List<PaymentsNavItemModel> items;
  final ValueChanged<PaymentsNavItemModel> onItemTap;

  const PaymentsNavigationSidebar({
    super.key,
    required this.palette,
    required this.language,
    required this.items,
    required this.onItemTap,
  });

  bool get _isAr => language == PaymentsLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final List<PaymentsNavItemModel> readyItems = items
        .where((i) => i.section == 'ready')
        .toList();
    final List<PaymentsNavItemModel> commerceItems = items
        .where((i) => i.section == 'commerce')
        .toList();

    return Container(
      width: 250,
      padding: const EdgeInsets.all(PaymentsSpacing.md),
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
              horizontal: PaymentsSpacing.md,
              vertical: PaymentsSpacing.xs,
            ),
            child: Text(
              _isAr ? 'النطاق التشغيلي الجاهز' : 'Operational Scope',
              style: PaymentsTypography.caption(palette.onSurfaceSecondary),
            ),
          ),
          const SizedBox(height: PaymentsSpacing.xs),
          ...readyItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: PaymentsSpacing.xs),
              child: _SidebarNavTile(
                palette: palette,
                language: language,
                item: item,
                onTap: () => onItemTap(item),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: PaymentsSpacing.md),
            child: Divider(
              height: 1,
              thickness: 1,
              color: palette.borderDefault,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: PaymentsSpacing.md,
              vertical: PaymentsSpacing.xs,
            ),
            child: Text(
              _isAr ? 'العمليات التجارية' : 'Commercial Operations',
              style: PaymentsTypography.caption(palette.onSurfaceSecondary),
            ),
          ),
          const SizedBox(height: PaymentsSpacing.xs),
          ...commerceItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: PaymentsSpacing.xs),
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
  final PaymentsPalette palette;
  final PaymentsLanguage language;
  final PaymentsNavItemModel item;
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
          duration: PaymentsMotion.stateChange,
          curve: PaymentsMotion.stateCurve,
          constraints: BoxConstraints(minHeight: isDisabled ? 32 : 36),
          padding: EdgeInsets.symmetric(
            horizontal: PaymentsSpacing.md,
            vertical: isDisabled ? PaymentsSpacing.xs : PaymentsSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(PaymentsRadii.control),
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
              const SizedBox(width: PaymentsSpacing.md),
              Expanded(
                child: Text(
                  widget.item.title(widget.language),
                  style: PaymentsTypography.label(textColor),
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
// 6. PAYMENTS LIST TABLE & WORKSPACE TAB BAR
// ============================================================================

class PaymentsListTable extends StatelessWidget {
  final PaymentsPalette palette;
  final PaymentsLanguage language;
  final List<PaymentRecordModel> payments;
  final int selectedIndex;
  final ValueChanged<int> onSelectPayment;

  const PaymentsListTable({
    super.key,
    required this.palette,
    required this.language,
    required this.payments,
    required this.selectedIndex,
    required this.onSelectPayment,
  });

  bool get _isAr => language == PaymentsLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(PaymentsRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 1020),
          child: Table(
            columnWidths: const {
              0: FlexColumnWidth(1.4),
              1: FlexColumnWidth(2.2),
              2: FlexColumnWidth(1.1),
              3: FlexColumnWidth(1.4),
              4: FlexColumnWidth(1.5),
              5: FlexColumnWidth(1.1),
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
                    label: _isAr ? 'مرجع الدفعة' : 'Payment Ref',
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'العميل' : 'Customer',
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'النوع' : 'Type',
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'المبلغ' : 'Amount',
                    alignEnd: true,
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'الرصيد غير المخصّص' : 'Unallocated',
                    alignEnd: true,
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'تاريخ الاستلام' : 'Received Date',
                  ),
                ],
              ),
              ...List<TableRow>.generate(payments.length, (int index) {
                final PaymentRecordModel pay = payments[index];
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
                      onTap: () => onSelectPayment(index),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          pay.reference,
                          style: PaymentsTypography.numeric(palette.onSurface),
                        ),
                      ),
                    ),
                    _ClickableCell(
                      onTap: () => onSelectPayment(index),
                      child: Text(
                        pay.customerName(language),
                        style: PaymentsTypography.body(palette.onSurface),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    _ClickableCell(
                      onTap: () => onSelectPayment(index),
                      child: PaymentTypeBadge(
                        palette: palette,
                        language: language,
                        type: pay.type,
                      ),
                    ),
                    _ClickableCell(
                      alignEnd: true,
                      onTap: () => onSelectPayment(index),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '${formatPaymentMoney(pay.amount, pay.currency)} ${pay.currency}',
                          style: PaymentsTypography.numeric(palette.onSurface),
                        ),
                      ),
                    ),
                    _ClickableCell(
                      alignEnd: true,
                      onTap: () => onSelectPayment(index),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '${formatPaymentMoney(pay.unallocatedBalance, pay.currency)} ${pay.currency}',
                          style: PaymentsTypography.numeric(palette.onSurface),
                        ),
                      ),
                    ),
                    _ClickableCell(
                      onTap: () => onSelectPayment(index),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          pay.receivedDate,
                          style: PaymentsTypography.numeric(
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
  final PaymentsPalette palette;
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
        horizontal: PaymentsSpacing.md,
        vertical: PaymentsSpacing.sm,
      ),
      child: Align(
        alignment: alignEnd
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: Text(label, style: PaymentsTypography.label(palette.onSurface)),
      ),
    );
  }
}

class _ClickableCell extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final bool alignEnd;

  const _ClickableCell({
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
          horizontal: PaymentsSpacing.md,
          vertical: PaymentsSpacing.xs,
        ),
        alignment: alignEnd
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: child,
      ),
    );
  }
}

class PaymentsWorkspaceTabBar extends StatelessWidget {
  final PaymentsPalette palette;
  final PaymentsLanguage language;
  final PaymentsWorkspaceTab activeTab;
  final ValueChanged<PaymentsWorkspaceTab> onTabChanged;

  const PaymentsWorkspaceTabBar({
    super.key,
    required this.palette,
    required this.language,
    required this.activeTab,
    required this.onTabChanged,
  });

  bool get _isAr => language == PaymentsLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: palette.borderDefault, width: 1),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _TabButton(
              palette: palette,
              label: _isAr ? 'تسجيل دفعة / مقدمة' : 'Record Payment / Advance',
              isSelected: activeTab == PaymentsWorkspaceTab.recordPayment,
              onTap: () => onTabChanged(PaymentsWorkspaceTab.recordPayment),
            ),
            const SizedBox(width: PaymentsSpacing.sm),
            _TabButton(
              palette: palette,
              label: _isAr ? 'تخصيص على الفواتير' : 'Allocate to Invoices',
              isSelected: activeTab == PaymentsWorkspaceTab.allocateInvoices,
              onTap: () => onTabChanged(PaymentsWorkspaceTab.allocateInvoices),
            ),
            const SizedBox(width: PaymentsSpacing.sm),
            _TabButton(
              palette: palette,
              label: _isAr ? 'إصدار استرداد' : 'Issue Refund',
              isSelected: activeTab == PaymentsWorkspaceTab.issueRefund,
              onTap: () => onTabChanged(PaymentsWorkspaceTab.issueRefund),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabButton extends StatefulWidget {
  final PaymentsPalette palette;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabButton({
    required this.palette,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_TabButton> createState() => _TabButtonState();
}

class _TabButtonState extends State<_TabButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final Color textColor = widget.isSelected
        ? widget.palette.onInfo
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
          duration: PaymentsMotion.stateChange,
          curve: PaymentsMotion.stateCurve,
          padding: const EdgeInsets.symmetric(
            horizontal: PaymentsSpacing.lg,
            vertical: PaymentsSpacing.sm,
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
          child: Text(widget.label, style: PaymentsTypography.label(textColor)),
        ),
      ),
    );
  }
}

// ============================================================================
// 7. THREE WORKSPACE TAB PANELS
// ============================================================================

class RecordPaymentTabPanel extends StatelessWidget {
  final PaymentsPalette palette;
  final PaymentsLanguage language;
  final List<String> customers;
  final int selectedCustomerIndex;
  final PaymentType selectedType;
  final TextEditingController amountController;
  final ValueChanged<int> onCustomerChanged;
  final ValueChanged<PaymentType> onTypeChanged;
  final VoidCallback onSubmit;

  const RecordPaymentTabPanel({
    super.key,
    required this.palette,
    required this.language,
    required this.customers,
    required this.selectedCustomerIndex,
    required this.selectedType,
    required this.amountController,
    required this.onCustomerChanged,
    required this.onTypeChanged,
    required this.onSubmit,
  });

  bool get _isAr => language == PaymentsLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final bool isWide = MediaQuery.of(context).size.width >= 768;

    final Widget customerField = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _isAr ? 'العميل' : 'Customer',
          style: PaymentsTypography.label(palette.onSurface),
        ),
        const SizedBox(height: PaymentsSpacing.xs),
        DropdownButtonFormField<int>(
          value: selectedCustomerIndex,
          dropdownColor: palette.surface,
          style: PaymentsTypography.body(palette.onSurface),
          decoration: _inputDecoration(palette),
          items: List<DropdownMenuItem<int>>.generate(
            customers.length,
            (int idx) =>
                DropdownMenuItem<int>(value: idx, child: Text(customers[idx])),
          ),
          onChanged: (int? v) {
            if (v != null) onCustomerChanged(v);
          },
        ),
      ],
    );

    final Widget typeField = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _isAr ? 'نوع العملية' : 'Operation Type',
          style: PaymentsTypography.label(palette.onSurface),
        ),
        const SizedBox(height: PaymentsSpacing.xs),
        DropdownButtonFormField<PaymentType>(
          value: selectedType,
          dropdownColor: palette.surface,
          style: PaymentsTypography.body(palette.onSurface),
          decoration: _inputDecoration(palette),
          items: [
            DropdownMenuItem<PaymentType>(
              value: PaymentType.payment,
              child: Text(_isAr ? 'دفعة (PAYMENT)' : 'Payment (PAYMENT)'),
            ),
            DropdownMenuItem<PaymentType>(
              value: PaymentType.advance,
              child: Text(_isAr ? 'دفعة مقدمة (ADVANCE)' : 'Advance (ADVANCE)'),
            ),
          ],
          onChanged: (PaymentType? v) {
            if (v != null) onTypeChanged(v);
          },
        ),
      ],
    );

    final Widget amountField = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _isAr ? 'المبلغ' : 'Amount',
          style: PaymentsTypography.label(palette.onSurface),
        ),
        const SizedBox(height: PaymentsSpacing.xs),
        Directionality(
          textDirection: TextDirection.ltr,
          child: TextField(
            controller: amountController,
            style: PaymentsTypography.numeric(palette.onSurface),
            decoration: _inputDecoration(palette),
          ),
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(PaymentsSpacing.xl),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(PaymentsRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: customerField),
                const SizedBox(width: PaymentsSpacing.lg),
                Expanded(child: typeField),
                const SizedBox(width: PaymentsSpacing.lg),
                Expanded(child: amountField),
              ],
            )
          else
            Column(
              children: [
                customerField,
                const SizedBox(height: PaymentsSpacing.lg),
                typeField,
                const SizedBox(height: PaymentsSpacing.lg),
                amountField,
              ],
            ),
          const SizedBox(height: PaymentsSpacing.lg),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: PaymentsActionButton(
              palette: palette,
              variant: PaymentsButtonVariant.primary,
              icon: Icons.add_card_outlined,
              label: _isAr ? 'تسجيل الدفعة' : 'Record Payment',
              onTap: onSubmit,
            ),
          ),
        ],
      ),
    );
  }
}

class AllocateInvoicesTabPanel extends StatelessWidget {
  final PaymentsPalette palette;
  final PaymentsLanguage language;
  final PaymentRecordModel payment;
  final List<OpenInvoiceAllocationModel> invoices;
  final double totalAllocatedNow;
  final bool isAllocationValid;
  final bool isConfirming;
  final void Function(int index, double amount) onAmountChanged;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  const AllocateInvoicesTabPanel({
    super.key,
    required this.palette,
    required this.language,
    required this.payment,
    required this.invoices,
    required this.totalAllocatedNow,
    required this.isAllocationValid,
    required this.isConfirming,
    required this.onAmountChanged,
    required this.onCancel,
    required this.onConfirm,
  });

  bool get _isAr => language == PaymentsLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final bool exceedsAvailable =
        totalAllocatedNow > payment.unallocatedBalance + 0.0001;

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(PaymentsRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PaymentSummaryHeader(
            palette: palette,
            language: language,
            payment: payment,
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 880),
              child: Table(
                columnWidths: const {
                  0: FlexColumnWidth(1.4),
                  1: FlexColumnWidth(1.3),
                  2: FlexColumnWidth(1.4),
                  3: FlexColumnWidth(1.5),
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
                        label: _isAr ? 'رقم الفاتورة' : 'Invoice #',
                      ),
                      _HeaderCell(
                        palette: palette,
                        label: _isAr ? 'الحالة' : 'Status',
                      ),
                      _HeaderCell(
                        palette: palette,
                        label: _isAr ? 'الرصيد المفتوح' : 'Open Balance',
                        alignEnd: true,
                      ),
                      _HeaderCell(
                        palette: palette,
                        label: _isAr ? 'مبلغ التخصيص' : 'Allocation Amount',
                        alignEnd: true,
                      ),
                    ],
                  ),
                  ...List<TableRow>.generate(invoices.length, (int index) {
                    final OpenInvoiceAllocationModel inv = invoices[index];
                    return TableRow(
                      decoration: BoxDecoration(
                        color: index.isOdd
                            ? palette.subtle.withValues(alpha: 0.4)
                            : palette.surface,
                      ),
                      children: [
                        _StaticCell(
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              inv.invoiceNumber,
                              style: PaymentsTypography.numeric(
                                palette.onSurface,
                              ),
                            ),
                          ),
                        ),
                        _StaticCell(
                          child: InvoicePostedBadge(
                            palette: palette,
                            language: language,
                          ),
                        ),
                        _StaticCell(
                          alignEnd: true,
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              '${formatPaymentMoney(inv.openBalance, inv.currency)} ${inv.currency}',
                              style: PaymentsTypography.numeric(
                                palette.onSurface,
                              ),
                            ),
                          ),
                        ),
                        _StaticCell(
                          alignEnd: true,
                          child: AllocationAmountInput(
                            palette: palette,
                            initialValue: inv.allocatedAmount,
                            currency: inv.currency,
                            isValid: inv.isValid && !exceedsAvailable,
                            onChanged: (double val) =>
                                onAmountChanged(index, val),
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
            padding: const EdgeInsets.all(PaymentsSpacing.lg),
            decoration: BoxDecoration(
              color: palette.subtle,
              border: Border(
                top: BorderSide(color: palette.borderDefault, width: 1),
              ),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: PaymentsSpacing.md,
              runSpacing: PaymentsSpacing.md,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: PaymentsSpacing.lg,
                  runSpacing: PaymentsSpacing.xs,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _isAr
                              ? 'إجمالي المخصّص الآن: '
                              : 'Total Allocated Now: ',
                          style: PaymentsTypography.body(
                            exceedsAvailable
                                ? palette.onDanger
                                : palette.onSurface,
                          ),
                        ),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '${formatPaymentMoney(totalAllocatedNow, payment.currency)} ${payment.currency}',
                            style: PaymentsTypography.numeric(
                              exceedsAvailable
                                  ? palette.onDanger
                                  : palette.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _isAr
                              ? '(يجب ألا يتجاوز مجموع التخصيص الرصيد المتاح '
                              : '(Allocation total must not exceed available balance ',
                          style: PaymentsTypography.caption(
                            exceedsAvailable
                                ? palette.onDanger
                                : palette.onSurfaceSecondary,
                          ),
                        ),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '${formatPaymentMoney(payment.unallocatedBalance, payment.currency)} ${payment.currency}',
                            style: PaymentsTypography.numeric(
                              exceedsAvailable
                                  ? palette.onDanger
                                  : palette.onSurfaceSecondary,
                              fontSize: 12,
                              weight: FontWeight.w400,
                            ),
                          ),
                        ),
                        Text(
                          ')',
                          style: PaymentsTypography.caption(
                            exceedsAvailable
                                ? palette.onDanger
                                : palette.onSurfaceSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PaymentsActionButton(
                      palette: palette,
                      variant: PaymentsButtonVariant.secondary,
                      label: _isAr ? 'إلغاء' : 'Cancel',
                      onTap: onCancel,
                    ),
                    const SizedBox(width: PaymentsSpacing.sm),
                    PaymentsActionButton(
                      palette: palette,
                      variant: PaymentsButtonVariant.primary,
                      icon: Icons.check_circle_outline,
                      label: _isAr ? 'تأكيد التخصيص' : 'Confirm Allocation',
                      isLoading: isConfirming,
                      isDisabled: !isAllocationValid,
                      onTap: onConfirm,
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

class _PaymentSummaryHeader extends StatelessWidget {
  final PaymentsPalette palette;
  final PaymentsLanguage language;
  final PaymentRecordModel payment;

  const _PaymentSummaryHeader({
    required this.palette,
    required this.language,
    required this.payment,
  });

  bool get _isAr => language == PaymentsLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final int cols = width >= 1024 ? 4 : (width >= 640 ? 2 : 1);

    final List<Widget> cells = [
      _SummaryCell(
        palette: palette,
        label: _isAr ? 'مرجع الدفعة' : 'Payment Reference',
        value: payment.reference,
      ),
      _SummaryCell(
        palette: palette,
        label: _isAr ? 'المبلغ الكلي' : 'Total Amount',
        value:
            '${formatPaymentMoney(payment.amount, payment.currency)} ${payment.currency}',
      ),
      _SummaryCell(
        palette: palette,
        label: _isAr ? 'العملة' : 'Currency',
        value: payment.currency,
      ),
      _SummaryCell(
        palette: palette,
        label: _isAr ? 'الرصيد المتاح للتخصيص' : 'Available to Allocate',
        value:
            '${formatPaymentMoney(payment.unallocatedBalance, payment.currency)} ${payment.currency}',
        highlightPrimary: true,
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(PaymentsSpacing.lg),
      decoration: BoxDecoration(
        color: palette.subtle,
        border: Border(
          bottom: BorderSide(color: palette.borderDefault, width: 1),
        ),
      ),
      child: cols == 4
          ? Row(
              children: [
                Expanded(child: cells[0]),
                const SizedBox(width: PaymentsSpacing.lg),
                Expanded(child: cells[1]),
                const SizedBox(width: PaymentsSpacing.lg),
                Expanded(child: cells[2]),
                const SizedBox(width: PaymentsSpacing.lg),
                Expanded(child: cells[3]),
              ],
            )
          : cols == 2
          ? Column(
              children: [
                Row(
                  children: [
                    Expanded(child: cells[0]),
                    const SizedBox(width: PaymentsSpacing.lg),
                    Expanded(child: cells[1]),
                  ],
                ),
                const SizedBox(height: PaymentsSpacing.lg),
                Row(
                  children: [
                    Expanded(child: cells[2]),
                    const SizedBox(width: PaymentsSpacing.lg),
                    Expanded(child: cells[3]),
                  ],
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                cells[0],
                const SizedBox(height: PaymentsSpacing.md),
                cells[1],
                const SizedBox(height: PaymentsSpacing.md),
                cells[2],
                const SizedBox(height: PaymentsSpacing.md),
                cells[3],
              ],
            ),
    );
  }
}

class _SummaryCell extends StatelessWidget {
  final PaymentsPalette palette;
  final String label;
  final String value;
  final bool highlightPrimary;

  const _SummaryCell({
    required this.palette,
    required this.label,
    required this.value,
    this.highlightPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: PaymentsTypography.caption(palette.onSurfaceSecondary),
        ),
        const SizedBox(height: PaymentsSpacing.xs),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            value,
            style: highlightPrimary
                ? PaymentsTypography.heading(palette.primary, numeric: true)
                : PaymentsTypography.numeric(palette.onSurface),
          ),
        ),
      ],
    );
  }
}

class _StaticCell extends StatelessWidget {
  final Widget child;
  final bool alignEnd;

  const _StaticCell({required this.child, this.alignEnd = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(
        horizontal: PaymentsSpacing.md,
        vertical: PaymentsSpacing.xs,
      ),
      alignment: alignEnd
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: child,
    );
  }
}

class AllocationAmountInput extends StatefulWidget {
  final PaymentsPalette palette;
  final double initialValue;
  final String currency;
  final bool isValid;
  final ValueChanged<double> onChanged;

  const AllocationAmountInput({
    super.key,
    required this.palette,
    required this.initialValue,
    required this.currency,
    required this.isValid,
    required this.onChanged,
  });

  @override
  State<AllocationAmountInput> createState() => _AllocationAmountInputState();
}

class _AllocationAmountInputState extends State<AllocationAmountInput> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final int decimals = widget.currency == 'YER' ? 3 : 2;
    _controller = TextEditingController(
      text: widget.initialValue.toStringAsFixed(decimals),
    );
  }

  @override
  void didUpdateWidget(covariant AllocationAmountInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    final int decimals = widget.currency == 'YER' ? 3 : 2;
    final double current = double.tryParse(_controller.text) ?? -1;
    if ((current - widget.initialValue).abs() > 0.0005 &&
        oldWidget.initialValue != widget.initialValue) {
      _controller.text = widget.initialValue.toStringAsFixed(decimals);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PaymentsPalette p = widget.palette;
    final bool hasError = !widget.isValid;

    return SizedBox(
      width: 150,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: TextField(
          controller: _controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          textAlign: TextAlign.end,
          onChanged: (String text) {
            final double parsed = double.tryParse(text) ?? 0;
            widget.onChanged(parsed);
          },
          style: PaymentsTypography.numeric(
            hasError ? p.onDanger : p.onSurface,
          ),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: PaymentsSpacing.sm,
              vertical: PaymentsSpacing.xs,
            ),
            filled: true,
            fillColor: hasError ? p.danger : p.surface,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(PaymentsRadii.control),
              borderSide: BorderSide(
                color: hasError ? p.onDanger : p.borderControl,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(PaymentsRadii.control),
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

class IssueRefundTabPanel extends StatelessWidget {
  final PaymentsPalette palette;
  final PaymentsLanguage language;
  final double maxRefund;
  final String currency;
  final TextEditingController amountController;
  final TextEditingController reasonController;
  final VoidCallback onSubmit;

  const IssueRefundTabPanel({
    super.key,
    required this.palette,
    required this.language,
    required this.maxRefund,
    required this.currency,
    required this.amountController,
    required this.reasonController,
    required this.onSubmit,
  });

  bool get _isAr => language == PaymentsLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final bool isWide = MediaQuery.of(context).size.width >= 768;

    final Widget amountField = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _isAr
              ? 'مبلغ الاسترداد (الحد الأقصى ${formatPaymentMoney(maxRefund, currency)} $currency)'
              : 'Refund Amount (Max ${formatPaymentMoney(maxRefund, currency)} $currency)',
          style: PaymentsTypography.label(palette.onSurface),
        ),
        const SizedBox(height: PaymentsSpacing.xs),
        Directionality(
          textDirection: TextDirection.ltr,
          child: TextField(
            controller: amountController,
            style: PaymentsTypography.numeric(palette.onSurface),
            decoration: _inputDecoration(palette),
          ),
        ),
      ],
    );

    final Widget reasonField = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _isAr ? 'سبب الاسترداد' : 'Refund Reason',
          style: PaymentsTypography.label(palette.onSurface),
        ),
        const SizedBox(height: PaymentsSpacing.xs),
        TextField(
          controller: reasonController,
          style: PaymentsTypography.body(palette.onSurface),
          decoration: _inputDecoration(palette),
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(PaymentsSpacing.xl),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(PaymentsRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: amountField),
                const SizedBox(width: PaymentsSpacing.lg),
                Expanded(child: reasonField),
              ],
            )
          else
            Column(
              children: [
                amountField,
                const SizedBox(height: PaymentsSpacing.lg),
                reasonField,
              ],
            ),
          const SizedBox(height: PaymentsSpacing.lg),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: PaymentsActionButton(
              palette: palette,
              variant: PaymentsButtonVariant.primary,
              icon: Icons.currency_exchange,
              label: _isAr ? 'تأكيد الاسترداد' : 'Confirm Refund',
              onTap: onSubmit,
            ),
          ),
        ],
      ),
    );
  }
}

InputDecoration _inputDecoration(PaymentsPalette palette) {
  return InputDecoration(
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: PaymentsSpacing.md,
      vertical: PaymentsSpacing.sm,
    ),
    filled: true,
    fillColor: palette.surface,
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(PaymentsRadii.control),
      borderSide: BorderSide(color: palette.borderControl, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(PaymentsRadii.control),
      borderSide: BorderSide(color: palette.focusRing, width: 2),
    ),
  );
}

// ============================================================================
// 8. BADGES & REUSABLE STATEFUL BUTTONS
// ============================================================================

class PaymentTypeBadge extends StatelessWidget {
  final PaymentsPalette palette;
  final PaymentsLanguage language;
  final PaymentType type;

  const PaymentTypeBadge({
    super.key,
    required this.palette,
    required this.language,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    final bool isAr = language == PaymentsLanguage.ar;
    final bool isPayment = type == PaymentType.payment;
    final Color bg = isPayment ? palette.info : palette.warning;
    final Color fg = isPayment ? palette.onInfo : palette.onWarning;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: PaymentsSpacing.md,
        vertical: PaymentsSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(PaymentsRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPayment
                ? Icons.payments_outlined
                : Icons.account_balance_wallet_outlined,
            size: 14,
            color: fg,
          ),
          const SizedBox(width: PaymentsSpacing.xs),
          Text(
            isPayment
                ? (isAr ? 'دفعة' : 'Payment')
                : (isAr ? 'دفعة مقدمة' : 'Advance'),
            style: PaymentsTypography.caption(fg),
          ),
        ],
      ),
    );
  }
}

class InvoicePostedBadge extends StatelessWidget {
  final PaymentsPalette palette;
  final PaymentsLanguage language;

  const InvoicePostedBadge({
    super.key,
    required this.palette,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    final bool isAr = language == PaymentsLanguage.ar;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: PaymentsSpacing.md,
        vertical: PaymentsSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: palette.success,
        borderRadius: BorderRadius.circular(PaymentsRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_outline, size: 14, color: palette.onSuccess),
          const SizedBox(width: PaymentsSpacing.xs),
          Text(
            isAr ? 'مُرحّل تجاريًا' : 'Commercially Posted',
            style: PaymentsTypography.caption(palette.onSuccess),
          ),
        ],
      ),
    );
  }
}

enum PaymentsButtonVariant { primary, secondary }

class PaymentsActionButton extends StatefulWidget {
  final PaymentsPalette palette;
  final PaymentsButtonVariant variant;
  final IconData? icon;
  final String label;
  final VoidCallback onTap;
  final bool isDisabled;
  final bool isLoading;

  const PaymentsActionButton({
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
  State<PaymentsActionButton> createState() => _PaymentsActionButtonState();
}

class _PaymentsActionButtonState extends State<PaymentsActionButton> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final bool effectiveDisabled = widget.isDisabled || widget.isLoading;
    final PaymentsPalette p = widget.palette;

    final Color bg = widget.variant == PaymentsButtonVariant.primary
        ? (effectiveDisabled
              ? p.primary.withValues(alpha: 0.5)
              : (_pressed
                    ? p.primary.withValues(alpha: 0.82)
                    : (_hovered
                          ? p.primary.withValues(alpha: 0.9)
                          : p.primary)))
        : (_hovered || _pressed ? p.subtle : p.surface);

    final Color fg = widget.variant == PaymentsButtonVariant.primary
        ? p.onPrimary
        : (effectiveDisabled ? p.onSurfaceSecondary : p.onSurface);

    final Color borderColor = widget.variant == PaymentsButtonVariant.primary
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
            duration: PaymentsMotion.stateChange,
            curve: PaymentsMotion.stateCurve,
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(
              horizontal: PaymentsSpacing.lg,
              vertical: PaymentsSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(PaymentsRadii.control),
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
                  const SizedBox(width: PaymentsSpacing.sm),
                ] else if (widget.icon != null) ...[
                  Icon(widget.icon, size: 18, color: fg),
                  const SizedBox(width: PaymentsSpacing.sm),
                ],
                Text(widget.label, style: PaymentsTypography.label(fg)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PaymentsIconButton extends StatefulWidget {
  final PaymentsPalette palette;
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const PaymentsIconButton({
    super.key,
    required this.palette,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  State<PaymentsIconButton> createState() => _PaymentsIconButtonState();
}

class _PaymentsIconButtonState extends State<PaymentsIconButton> {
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
              duration: PaymentsMotion.stateChange,
              curve: PaymentsMotion.stateCurve,
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _hovered
                    ? widget.palette.subtle
                    : widget.palette.surface,
                borderRadius: BorderRadius.circular(PaymentsRadii.control),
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
