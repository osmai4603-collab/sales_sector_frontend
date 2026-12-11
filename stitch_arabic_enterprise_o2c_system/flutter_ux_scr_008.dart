import 'dart:async';
import 'package:flutter/material.dart';

// ============================================================================
// 1. DESIGN SYSTEM TOKENS (WCAG 2.2 AA — Light & Dark Modes)
//    Note: Per DESIGN.md, this system uses flat neutral surfaces and 1px
//    borders with zero decorative gradients.
// ============================================================================

class InvoicingPalette {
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

  const InvoicingPalette({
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

  static const InvoicingPalette light = InvoicingPalette(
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

  static const InvoicingPalette dark = InvoicingPalette(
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

class InvoicingSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class InvoicingRadii {
  static const double control = 6;
  static const double card = 6;
  static const double pill = 9999;
}

class InvoicingMotion {
  static const Duration stateChange = Duration(milliseconds: 100);
  static const Duration surfaceEnter = Duration(milliseconds: 180);
  static const Duration surfaceExit = Duration(milliseconds: 150);
  static const Curve stateCurve = Curves.easeOut;
}

class InvoicingTypography {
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

enum InvoicingLanguage { ar, en }

enum InvoiceCommercialStatus { commerciallyPosted, draft }

enum InvoiceAccountingStatus {
  accountingPostingInProgress,
  pending,
  requiresReconciliation,
}

enum AdjustmentNoteType { creditNote, debitNote }

enum InvoicingTab { details, notes }

class InvoicingScopeModel {
  final String tenantId;
  final String companyId;
  final String userNameAr;
  final String userNameEn;
  final String userInitial;

  const InvoicingScopeModel({
    required this.tenantId,
    required this.companyId,
    required this.userNameAr,
    required this.userNameEn,
    required this.userInitial,
  });

  String userName(InvoicingLanguage lang) =>
      lang == InvoicingLanguage.ar ? userNameAr : userNameEn;
}

class InvoicingNavItemModel {
  final String id;
  final String section;
  final String titleAr;
  final String titleEn;
  final IconData icon;
  final bool isActive;
  final bool isDisabled;

  const InvoicingNavItemModel({
    required this.id,
    required this.section,
    required this.titleAr,
    required this.titleEn,
    required this.icon,
    this.isActive = false,
    this.isDisabled = false,
  });

  String title(InvoicingLanguage lang) =>
      lang == InvoicingLanguage.ar ? titleAr : titleEn;
}

class InvoiceLineModel {
  final String sku;
  final String nameAr;
  final String nameEn;
  final int quantity;
  final double unitPrice;
  final double taxAmount;
  final double lineTotal;
  final String currency;

  const InvoiceLineModel({
    required this.sku,
    required this.nameAr,
    required this.nameEn,
    required this.quantity,
    required this.unitPrice,
    required this.taxAmount,
    required this.lineTotal,
    required this.currency,
  });

  String name(InvoicingLanguage lang) =>
      lang == InvoicingLanguage.ar ? nameAr : nameEn;
}

class AdjustmentNoteModel {
  final String noteNumber;
  final AdjustmentNoteType type;
  final double amount;
  final String currency;
  final String reasonAr;
  final String reasonEn;

  const AdjustmentNoteModel({
    required this.noteNumber,
    required this.type,
    required this.amount,
    required this.currency,
    required this.reasonAr,
    required this.reasonEn,
  });

  String reason(InvoicingLanguage lang) =>
      lang == InvoicingLanguage.ar ? reasonAr : reasonEn;
}

class InvoiceModel {
  final String invoiceNumber;
  final String orderNumber;
  final String customerNameAr;
  final String customerNameEn;
  final InvoiceCommercialStatus commercialStatus;
  final InvoiceAccountingStatus accountingStatus;
  final double subtotal;
  final double taxTotal;
  final double grandTotal;
  final String currency;
  final String issueDate;
  final bool isCreatorCurrentUser;
  final List<InvoiceLineModel> lines;
  final List<AdjustmentNoteModel> notes;

  const InvoiceModel({
    required this.invoiceNumber,
    required this.orderNumber,
    required this.customerNameAr,
    required this.customerNameEn,
    required this.commercialStatus,
    required this.accountingStatus,
    required this.subtotal,
    required this.taxTotal,
    required this.grandTotal,
    required this.currency,
    required this.issueDate,
    required this.isCreatorCurrentUser,
    required this.lines,
    required this.notes,
  });

  String customerName(InvoicingLanguage lang) =>
      lang == InvoicingLanguage.ar ? customerNameAr : customerNameEn;

  bool get canApproveAndPost =>
      !isCreatorCurrentUser &&
      commercialStatus == InvoiceCommercialStatus.draft;

  InvoiceModel copyWith({
    InvoiceCommercialStatus? commercialStatus,
    InvoiceAccountingStatus? accountingStatus,
    List<AdjustmentNoteModel>? notes,
  }) {
    return InvoiceModel(
      invoiceNumber: invoiceNumber,
      orderNumber: orderNumber,
      customerNameAr: customerNameAr,
      customerNameEn: customerNameEn,
      commercialStatus: commercialStatus ?? this.commercialStatus,
      accountingStatus: accountingStatus ?? this.accountingStatus,
      subtotal: subtotal,
      taxTotal: taxTotal,
      grandTotal: grandTotal,
      currency: currency,
      issueDate: issueDate,
      isCreatorCurrentUser: isCreatorCurrentUser,
      lines: lines,
      notes: notes ?? this.notes,
    );
  }
}

class InvoicingNotesData {
  final InvoicingScopeModel scope;
  final List<InvoicingNavItemModel> navItems;
  final List<InvoiceModel> invoices;

  const InvoicingNotesData({
    required this.scope,
    required this.navItems,
    required this.invoices,
  });

  factory InvoicingNotesData.sample() {
    return const InvoicingNotesData(
      scope: InvoicingScopeModel(
        tenantId: 'tenant-01',
        companyId: 'comp-ye-01',
        userNameAr: 'مدير المبيعات',
        userNameEn: 'Sales Manager',
        userInitial: 'م',
      ),
      navItems: [
        InvoicingNavItemModel(
          id: 'reports',
          section: 'ready',
          titleAr: 'التقارير والعمليات',
          titleEn: 'Reports & Ops',
          icon: Icons.bar_chart_outlined,
        ),
        InvoicingNavItemModel(
          id: 'catalog',
          section: 'ready',
          titleAr: 'كتالوج المنتجات',
          titleEn: 'Product Catalog',
          icon: Icons.inventory_2_outlined,
        ),
        InvoicingNavItemModel(
          id: 'pricing',
          section: 'ready',
          titleAr: 'محاكي التسعير',
          titleEn: 'Pricing Simulator',
          icon: Icons.calculate_outlined,
        ),
        InvoicingNavItemModel(
          id: 'customers',
          section: 'commerce',
          titleAr: 'العملاء',
          titleEn: 'Customers',
          icon: Icons.group_outlined,
        ),
        InvoicingNavItemModel(
          id: 'quotations',
          section: 'commerce',
          titleAr: 'عروض الأسعار',
          titleEn: 'Quotations',
          icon: Icons.request_quote_outlined,
        ),
        InvoicingNavItemModel(
          id: 'orders',
          section: 'commerce',
          titleAr: 'أوامر البيع',
          titleEn: 'Sales Orders',
          icon: Icons.shopping_cart_outlined,
        ),
        InvoicingNavItemModel(
          id: 'deliveries',
          section: 'commerce',
          titleAr: 'التسليمات',
          titleEn: 'Deliveries',
          icon: Icons.local_shipping_outlined,
        ),
        InvoicingNavItemModel(
          id: 'invoices',
          section: 'commerce',
          titleAr: 'الفواتير',
          titleEn: 'Invoices',
          icon: Icons.receipt_long_outlined,
          isActive: true,
        ),
        InvoicingNavItemModel(
          id: 'payments',
          section: 'commerce',
          titleAr: 'المدفوعات',
          titleEn: 'Payments',
          icon: Icons.payments_outlined,
          isDisabled: true,
        ),
        InvoicingNavItemModel(
          id: 'returns',
          section: 'commerce',
          titleAr: 'المرتجعات',
          titleEn: 'Returns',
          icon: Icons.assignment_return_outlined,
          isDisabled: true,
        ),
      ],
      invoices: [
        InvoiceModel(
          invoiceNumber: 'INV-2026-00312',
          orderNumber: 'SO-2026-00181',
          customerNameAr: 'مؤسسة الأفق للتوريدات الصناعية',
          customerNameEn: 'Al-Ufuq Industrial Supplies Est.',
          commercialStatus: InvoiceCommercialStatus.commerciallyPosted,
          accountingStatus: InvoiceAccountingStatus.accountingPostingInProgress,
          subtotal: 42000.00,
          taxTotal: 6200.00,
          grandTotal: 48200.00,
          currency: 'SAR',
          issueDate: '2026-12-09',
          isCreatorCurrentUser: true,
          lines: [
            InvoiceLineModel(
              sku: 'SKU-1042',
              nameAr: 'وحدة تحكم صناعية قياسية',
              nameEn: 'Standard Industrial Controller',
              quantity: 6,
              unitPrice: 5000.00,
              taxAmount: 4500.00,
              lineTotal: 34500.00,
              currency: 'SAR',
            ),
            InvoiceLineModel(
              sku: 'SKU-3018',
              nameAr: 'قاطع كهربائي ثلاثي الطور',
              nameEn: 'Three-Phase Circuit Breaker',
              quantity: 12,
              unitPrice: 1000.00,
              taxAmount: 1700.00,
              lineTotal: 13700.00,
              currency: 'SAR',
            ),
          ],
          notes: [
            AdjustmentNoteModel(
              noteNumber: 'CN-2026-00041',
              type: AdjustmentNoteType.creditNote,
              amount: 2400.00,
              currency: 'SAR',
              reasonAr: 'تسوية فرق كمية مستلمة',
              reasonEn: 'Received quantity variance adjustment',
            ),
          ],
        ),
        InvoiceModel(
          invoiceNumber: 'INV-2026-00315',
          orderNumber: 'SO-2026-00184',
          customerNameAr: 'شركة النخبة للتجارة والمقاولات',
          customerNameEn: 'Al-Nukhba Trading & Contracting Co.',
          commercialStatus: InvoiceCommercialStatus.draft,
          accountingStatus: InvoiceAccountingStatus.pending,
          subtotal: 115000.000,
          taxTotal: 5550.000,
          grandTotal: 120550.000,
          currency: 'YER',
          issueDate: '2026-12-10',
          isCreatorCurrentUser: false,
          lines: [
            InvoiceLineModel(
              sku: 'SKU-1042',
              nameAr: 'وحدة تحكم صناعية قياسية',
              nameEn: 'Standard Industrial Controller',
              quantity: 2,
              unitPrice: 45000.000,
              taxAmount: 4500.000,
              lineTotal: 94500.000,
              currency: 'YER',
            ),
          ],
          notes: const [],
        ),
        InvoiceModel(
          invoiceNumber: 'INV-2026-00298',
          orderNumber: 'SO-2026-00168',
          customerNameAr: 'شركة رواد الطاقة والخدمات',
          customerNameEn: 'Rowad Energy & Services Co.',
          commercialStatus: InvoiceCommercialStatus.commerciallyPosted,
          accountingStatus: InvoiceAccountingStatus.requiresReconciliation,
          subtotal: 80000.000,
          taxTotal: 4000.000,
          grandTotal: 84000.000,
          currency: 'YER',
          issueDate: '2026-12-04',
          isCreatorCurrentUser: false,
          lines: [
            InvoiceLineModel(
              sku: 'SKU-5012',
              nameAr: 'لوحة توزيع كهربائية رئيسية',
              nameEn: 'Main Electrical Distribution Panel',
              quantity: 1,
              unitPrice: 80000.000,
              taxAmount: 4000.000,
              lineTotal: 84000.000,
              currency: 'YER',
            ),
          ],
          notes: const [],
        ),
      ],
    );
  }
}

// ============================================================================
// 3. FORMATTING HELPERS
// ============================================================================

String formatInvoiceMoney(double value, String currency) {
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

class InvoicingNotesScreen extends StatefulWidget {
  final InvoicingNotesData data;
  final bool initialDarkMode;
  final InvoicingLanguage initialLanguage;
  final VoidCallback? onNewDraftTap;
  final ValueChanged<InvoiceModel>? onApproveAndPost;
  final ValueChanged<AdjustmentNoteModel>? onNoteIssued;
  final ValueChanged<String>? onNavigate;

  const InvoicingNotesScreen({
    super.key,
    required this.data,
    this.initialDarkMode = false,
    this.initialLanguage = InvoicingLanguage.ar,
    this.onNewDraftTap,
    this.onApproveAndPost,
    this.onNoteIssued,
    this.onNavigate,
  });

  @override
  State<InvoicingNotesScreen> createState() => _InvoicingNotesScreenState();
}

class _InvoicingNotesScreenState extends State<InvoicingNotesScreen> {
  late bool _isDarkMode;
  late InvoicingLanguage _language;
  late bool _isSidebarOpen;
  late List<InvoiceModel> _invoices;
  late int _selectedIndex;
  InvoicingTab _activeTab = InvoicingTab.details;
  bool _isPosting = false;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.initialDarkMode;
    _language = widget.initialLanguage;
    _isSidebarOpen = true;
    _invoices = List<InvoiceModel>.from(widget.data.invoices);
    _selectedIndex = 0;
  }

  InvoicingPalette get _palette =>
      _isDarkMode ? InvoicingPalette.dark : InvoicingPalette.light;

  InvoiceModel get _selectedInvoice => _invoices[_selectedIndex];

  bool get _isAr => _language == InvoicingLanguage.ar;

  Future<void> _handleApproveAndPost() async {
    if (_isPosting || !_selectedInvoice.canApproveAndPost) return;
    setState(() => _isPosting = true);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    final InvoiceModel updated = _selectedInvoice.copyWith(
      commercialStatus: InvoiceCommercialStatus.commerciallyPosted,
      accountingStatus: InvoiceAccountingStatus.accountingPostingInProgress,
    );
    setState(() {
      _invoices[_selectedIndex] = updated;
      _isPosting = false;
    });
    widget.onApproveAndPost?.call(updated);
    _showSnackBar(
      _isAr
          ? 'تم اعتماد وترحيل الفاتورة ${updated.invoiceNumber} تجاريًا.'
          : 'Invoice ${updated.invoiceNumber} approved and commercially posted.',
    );
  }

  void _issueAdjustmentNote(AdjustmentNoteType type) {
    final bool isCredit = type == AdjustmentNoteType.creditNote;
    final int nextSeq = 42 + _selectedInvoice.notes.length;
    final AdjustmentNoteModel newNote = AdjustmentNoteModel(
      noteNumber: '${isCredit ? "CN" : "DN"}-2026-000$nextSeq',
      type: type,
      amount: isCredit ? 1200.00 : 850.00,
      currency: _selectedInvoice.currency,
      reasonAr: isCredit ? 'تسوية خصم إضافي معتمد' : 'رسوم شحن ومناولة إضافية',
      reasonEn: isCredit
          ? 'Approved additional discount adjustment'
          : 'Additional shipping & handling fee',
    );

    final List<AdjustmentNoteModel> updatedNotes = [
      ..._selectedInvoice.notes,
      newNote,
    ];
    setState(() {
      _invoices[_selectedIndex] = _selectedInvoice.copyWith(
        notes: updatedNotes,
      );
      _activeTab = InvoicingTab.notes;
    });
    widget.onNoteIssued?.call(newNote);
    _showSnackBar(
      _isAr
          ? 'تم إصدار ${isCredit ? "إشعار دائن" : "إشعار مدين"} (${newNote.noteNumber}).'
          : '${isCredit ? "Credit Note" : "Debit Note"} (${newNote.noteNumber}) issued.',
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: _palette.onSurface,
        behavior: SnackBarBehavior.floating,
        content: Text(
          message,
          style: InvoicingTypography.body(_palette.surface),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final InvoicingPalette p = _palette;
    final bool isWide = MediaQuery.of(context).size.width >= 1024;

    return Directionality(
      textDirection: _isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: p.canvas,
        body: Column(
          children: [
            InvoicingTopUtilityBar(
              palette: p,
              language: _language,
              isDarkMode: _isDarkMode,
              isSidebarOpen: _isSidebarOpen,
              scope: widget.data.scope,
              onToggleSidebar: () {
                setState(() => _isSidebarOpen = !_isSidebarOpen);
              },
              onLanguageChanged: (InvoicingLanguage lang) {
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
                    InvoicingNavigationSidebar(
                      palette: p,
                      language: _language,
                      items: widget.data.navItems,
                      onItemTap: (InvoicingNavItemModel item) {
                        if (item.isDisabled) return;
                        widget.onNavigate?.call(item.id);
                      },
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(InvoicingSpacing.xl),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1440),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              InvoicingPageHeader(
                                palette: p,
                                language: _language,
                                onNewDraftTap: () {
                                  if (widget.onNewDraftTap != null) {
                                    widget.onNewDraftTap!();
                                  } else {
                                    _showSnackBar(
                                      _isAr
                                          ? 'فتح نموذج إنشاء مسودة فاتورة جديدة.'
                                          : 'Opening new invoice draft form.',
                                    );
                                  }
                                },
                              ),
                              const SizedBox(height: InvoicingSpacing.lg),
                              InvoicesListTable(
                                palette: p,
                                language: _language,
                                invoices: _invoices,
                                selectedIndex: _selectedIndex,
                                onSelectInvoice: (int index) {
                                  setState(() => _selectedIndex = index);
                                },
                              ),
                              const SizedBox(height: InvoicingSpacing.lg),
                              InvoiceDualStatusHeader(
                                palette: p,
                                language: _language,
                                invoice: _selectedInvoice,
                              ),
                              const SizedBox(height: InvoicingSpacing.lg),
                              InvoicingTabBar(
                                palette: p,
                                language: _language,
                                activeTab: _activeTab,
                                onTabChanged: (InvoicingTab tab) {
                                  setState(() => _activeTab = tab);
                                },
                              ),
                              const SizedBox(height: InvoicingSpacing.lg),
                              if (isWide)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 8,
                                      child: _activeTab == InvoicingTab.details
                                          ? InvoiceLinesTable(
                                              palette: p,
                                              language: _language,
                                              lines: _selectedInvoice.lines,
                                            )
                                          : AdjustmentNotesTable(
                                              palette: p,
                                              language: _language,
                                              notes: _selectedInvoice.notes,
                                            ),
                                    ),
                                    const SizedBox(width: InvoicingSpacing.lg),
                                    Expanded(
                                      flex: 4,
                                      child: InvoiceStickySummaryCard(
                                        palette: p,
                                        language: _language,
                                        invoice: _selectedInvoice,
                                        isPosting: _isPosting,
                                        onApproveAndPost: _handleApproveAndPost,
                                        onIssueCreditNote: () =>
                                            _issueAdjustmentNote(
                                              AdjustmentNoteType.creditNote,
                                            ),
                                        onIssueDebitNote: () =>
                                            _issueAdjustmentNote(
                                              AdjustmentNoteType.debitNote,
                                            ),
                                      ),
                                    ),
                                  ],
                                )
                              else
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _activeTab == InvoicingTab.details
                                        ? InvoiceLinesTable(
                                            palette: p,
                                            language: _language,
                                            lines: _selectedInvoice.lines,
                                          )
                                        : AdjustmentNotesTable(
                                            palette: p,
                                            language: _language,
                                            notes: _selectedInvoice.notes,
                                          ),
                                    const SizedBox(height: InvoicingSpacing.lg),
                                    InvoiceStickySummaryCard(
                                      palette: p,
                                      language: _language,
                                      invoice: _selectedInvoice,
                                      isPosting: _isPosting,
                                      onApproveAndPost: _handleApproveAndPost,
                                      onIssueCreditNote: () =>
                                          _issueAdjustmentNote(
                                            AdjustmentNoteType.creditNote,
                                          ),
                                      onIssueDebitNote: () =>
                                          _issueAdjustmentNote(
                                            AdjustmentNoteType.debitNote,
                                          ),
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
// 5. REUSABLE SHELL WIDGETS
// ============================================================================

class InvoicingTopUtilityBar extends StatelessWidget {
  final InvoicingPalette palette;
  final InvoicingLanguage language;
  final bool isDarkMode;
  final bool isSidebarOpen;
  final InvoicingScopeModel scope;
  final VoidCallback onToggleSidebar;
  final ValueChanged<InvoicingLanguage> onLanguageChanged;
  final VoidCallback onToggleTheme;

  const InvoicingTopUtilityBar({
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

  bool get _isAr => language == InvoicingLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final bool showUserName = MediaQuery.of(context).size.width >= 640;

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: InvoicingSpacing.lg),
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
                InvoicingIconButton(
                  palette: palette,
                  icon: Icons.menu,
                  tooltip: _isAr
                      ? 'طي أو توسيع القائمة الجانبية'
                      : 'Toggle navigation sidebar',
                  onTap: onToggleSidebar,
                ),
                const SizedBox(width: InvoicingSpacing.md),
                Flexible(
                  child: Text(
                    _isAr
                        ? 'نظام المبيعات والتدفق النقدي'
                        : 'Sales & Cashflow System',
                    style: InvoicingTypography.heading(palette.onSurface),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: InvoicingSpacing.md),
                if (MediaQuery.of(context).size.width >= 900)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: InvoicingSpacing.md,
                      vertical: InvoicingSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: palette.subtle,
                      borderRadius: BorderRadius.circular(InvoicingRadii.pill),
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
                        const SizedBox(width: InvoicingSpacing.xs),
                        Text(
                          _isAr ? 'المستأجر: ' : 'Tenant: ',
                          style: InvoicingTypography.caption(
                            palette.onSurfaceSecondary,
                          ),
                        ),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            scope.tenantId,
                            style: InvoicingTypography.numeric(
                              palette.onSurface,
                              fontSize: 12,
                              weight: FontWeight.w400,
                            ),
                          ),
                        ),
                        Text(
                          _isAr ? ' · الشركة: ' : ' · Company: ',
                          style: InvoicingTypography.caption(
                            palette.onSurfaceSecondary,
                          ),
                        ),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            scope.companyId,
                            style: InvoicingTypography.numeric(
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
              const SizedBox(width: InvoicingSpacing.md),
              InvoicingIconButton(
                palette: palette,
                icon: isDarkMode
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                tooltip: _isAr
                    ? 'تبديل المظهر الفاتح والداكن'
                    : 'Toggle Light/Dark theme',
                onTap: onToggleTheme,
              ),
              const SizedBox(width: InvoicingSpacing.md),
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
  final InvoicingPalette palette;
  final InvoicingLanguage language;
  final ValueChanged<InvoicingLanguage> onChanged;

  const _LanguageTogglePill({
    required this.palette,
    required this.language,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(InvoicingSpacing.xs),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(InvoicingRadii.pill),
        border: Border.all(color: palette.borderControl, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LanguageOption(
            palette: palette,
            label: 'العربية',
            isSelected: language == InvoicingLanguage.ar,
            onTap: () => onChanged(InvoicingLanguage.ar),
          ),
          _LanguageOption(
            palette: palette,
            label: 'English',
            isSelected: language == InvoicingLanguage.en,
            onTap: () => onChanged(InvoicingLanguage.en),
          ),
        ],
      ),
    );
  }
}

class _LanguageOption extends StatefulWidget {
  final InvoicingPalette palette;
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
          duration: InvoicingMotion.stateChange,
          curve: InvoicingMotion.stateCurve,
          padding: const EdgeInsets.symmetric(
            horizontal: InvoicingSpacing.md,
            vertical: InvoicingSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? widget.palette.surface
                : Colors.transparent,
            borderRadius: BorderRadius.circular(InvoicingRadii.pill),
            border: widget.isSelected
                ? Border.all(color: widget.palette.borderDefault, width: 1)
                : null,
          ),
          child: Text(
            widget.label,
            style: InvoicingTypography.label(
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
  final InvoicingPalette palette;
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
        duration: InvoicingMotion.stateChange,
        curve: InvoicingMotion.stateCurve,
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsets.symmetric(
          horizontal: InvoicingSpacing.sm,
          vertical: InvoicingSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: _hovered ? widget.palette.subtle : widget.palette.surface,
          borderRadius: BorderRadius.circular(InvoicingRadii.control),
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
                borderRadius: BorderRadius.circular(InvoicingRadii.pill),
              ),
              child: Text(
                widget.initial,
                style: InvoicingTypography.caption(
                  widget.palette.onInfo,
                  weight: FontWeight.w500,
                ),
              ),
            ),
            if (widget.showName) ...[
              const SizedBox(width: InvoicingSpacing.sm),
              Text(
                widget.name,
                style: InvoicingTypography.label(widget.palette.onSurface),
              ),
            ],
            const SizedBox(width: InvoicingSpacing.sm),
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

class InvoicingNavigationSidebar extends StatelessWidget {
  final InvoicingPalette palette;
  final InvoicingLanguage language;
  final List<InvoicingNavItemModel> items;
  final ValueChanged<InvoicingNavItemModel> onItemTap;

  const InvoicingNavigationSidebar({
    super.key,
    required this.palette,
    required this.language,
    required this.items,
    required this.onItemTap,
  });

  bool get _isAr => language == InvoicingLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final List<InvoicingNavItemModel> readyItems = items
        .where((i) => i.section == 'ready')
        .toList();
    final List<InvoicingNavItemModel> commerceItems = items
        .where((i) => i.section == 'commerce')
        .toList();

    return Container(
      width: 250,
      padding: const EdgeInsets.all(InvoicingSpacing.md),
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
              horizontal: InvoicingSpacing.md,
              vertical: InvoicingSpacing.xs,
            ),
            child: Text(
              _isAr ? 'النطاق التشغيلي الجاهز' : 'Operational Scope',
              style: InvoicingTypography.caption(palette.onSurfaceSecondary),
            ),
          ),
          const SizedBox(height: InvoicingSpacing.xs),
          ...readyItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: InvoicingSpacing.xs),
              child: _SidebarNavTile(
                palette: palette,
                language: language,
                item: item,
                onTap: () => onItemTap(item),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: InvoicingSpacing.md),
            child: Divider(
              height: 1,
              thickness: 1,
              color: palette.borderDefault,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: InvoicingSpacing.md,
              vertical: InvoicingSpacing.xs,
            ),
            child: Text(
              _isAr ? 'العمليات التجارية' : 'Commercial Operations',
              style: InvoicingTypography.caption(palette.onSurfaceSecondary),
            ),
          ),
          const SizedBox(height: InvoicingSpacing.xs),
          ...commerceItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: InvoicingSpacing.xs),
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
  final InvoicingPalette palette;
  final InvoicingLanguage language;
  final InvoicingNavItemModel item;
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
          duration: InvoicingMotion.stateChange,
          curve: InvoicingMotion.stateCurve,
          constraints: BoxConstraints(minHeight: isDisabled ? 32 : 36),
          padding: EdgeInsets.symmetric(
            horizontal: InvoicingSpacing.md,
            vertical: isDisabled ? InvoicingSpacing.xs : InvoicingSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(InvoicingRadii.control),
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
              const SizedBox(width: InvoicingSpacing.md),
              Expanded(
                child: Text(
                  widget.item.title(widget.language),
                  style: InvoicingTypography.label(textColor),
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
// 6. PAGE HEADER & INVOICES LIST TABLE
// ============================================================================

class InvoicingPageHeader extends StatelessWidget {
  final InvoicingPalette palette;
  final InvoicingLanguage language;
  final VoidCallback onNewDraftTap;

  const InvoicingPageHeader({
    super.key,
    required this.palette,
    required this.language,
    required this.onNewDraftTap,
  });

  bool get _isAr => language == InvoicingLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: InvoicingSpacing.md,
      runSpacing: InvoicingSpacing.md,
      children: [
        Text(
          _isAr ? 'الفواتير وإشعارات التسوية' : 'Invoices & Adjustment Notes',
          style: InvoicingTypography.display(palette.onSurface),
        ),
        InvoicingActionButton(
          palette: palette,
          variant: InvoicingButtonVariant.primary,
          icon: Icons.add,
          label: _isAr ? 'مسودة فاتورة جديدة' : 'New Invoice Draft',
          onTap: onNewDraftTap,
        ),
      ],
    );
  }
}

class InvoicesListTable extends StatelessWidget {
  final InvoicingPalette palette;
  final InvoicingLanguage language;
  final List<InvoiceModel> invoices;
  final int selectedIndex;
  final ValueChanged<int> onSelectInvoice;

  const InvoicesListTable({
    super.key,
    required this.palette,
    required this.language,
    required this.invoices,
    required this.selectedIndex,
    required this.onSelectInvoice,
  });

  bool get _isAr => language == InvoicingLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(InvoicingRadii.card),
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
              1: FlexColumnWidth(1.3),
              2: FlexColumnWidth(1.4),
              3: FlexColumnWidth(1.6),
              4: FlexColumnWidth(1.4),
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
                    label: _isAr ? 'رقم الفاتورة' : 'Invoice #',
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'رقم الأمر' : 'Order #',
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'الحالة التجارية' : 'Commercial Status',
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'الحالة المحاسبية' : 'Accounting Status',
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'الإجمالي' : 'Total',
                    alignEnd: true,
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'تاريخ الإصدار' : 'Issue Date',
                  ),
                ],
              ),
              ...List<TableRow>.generate(invoices.length, (int index) {
                final InvoiceModel inv = invoices[index];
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
                      onTap: () => onSelectInvoice(index),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          inv.invoiceNumber,
                          style: InvoicingTypography.numeric(palette.onSurface),
                        ),
                      ),
                    ),
                    _ClickableCell(
                      onTap: () => onSelectInvoice(index),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          inv.orderNumber,
                          style: InvoicingTypography.numeric(palette.onSurface),
                        ),
                      ),
                    ),
                    _ClickableCell(
                      onTap: () => onSelectInvoice(index),
                      child: InvoicingStatusBadge.commercial(
                        palette: palette,
                        language: language,
                        status: inv.commercialStatus,
                      ),
                    ),
                    _ClickableCell(
                      onTap: () => onSelectInvoice(index),
                      child: InvoicingStatusBadge.accounting(
                        palette: palette,
                        language: language,
                        status: inv.accountingStatus,
                      ),
                    ),
                    _ClickableCell(
                      alignEnd: true,
                      onTap: () => onSelectInvoice(index),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '${formatInvoiceMoney(inv.grandTotal, inv.currency)} ${inv.currency}',
                          style: InvoicingTypography.numeric(palette.onSurface),
                        ),
                      ),
                    ),
                    _ClickableCell(
                      onTap: () => onSelectInvoice(index),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          inv.issueDate,
                          style: InvoicingTypography.numeric(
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
  final InvoicingPalette palette;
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
        horizontal: InvoicingSpacing.md,
        vertical: InvoicingSpacing.sm,
      ),
      child: Align(
        alignment: alignEnd
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: Text(label, style: InvoicingTypography.label(palette.onSurface)),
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
          horizontal: InvoicingSpacing.md,
          vertical: InvoicingSpacing.xs,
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
// 7. DUAL STATUS HEADER, TABS, LINES & NOTES TABLES
// ============================================================================

class InvoiceDualStatusHeader extends StatelessWidget {
  final InvoicingPalette palette;
  final InvoicingLanguage language;
  final InvoiceModel invoice;

  const InvoiceDualStatusHeader({
    super.key,
    required this.palette,
    required this.language,
    required this.invoice,
  });

  bool get _isAr => language == InvoicingLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(InvoicingSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(InvoicingRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: InvoicingSpacing.lg,
        runSpacing: InvoicingSpacing.md,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: InvoicingSpacing.md,
            runSpacing: InvoicingSpacing.xs,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _isAr ? 'فاتورة ' : 'Invoice ',
                    style: InvoicingTypography.heading(palette.onSurface),
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      invoice.invoiceNumber,
                      style: InvoicingTypography.heading(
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
                    _isAr ? 'مرتبطة بأمر البيع ' : 'Linked to Order ',
                    style: InvoicingTypography.caption(
                      palette.onSurfaceSecondary,
                    ),
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      invoice.orderNumber,
                      style: InvoicingTypography.numeric(
                        palette.onSurfaceSecondary,
                        fontSize: 12,
                        weight: FontWeight.w400,
                      ),
                    ),
                  ),
                  Text(
                    ' · ${invoice.customerName(language)}',
                    style: InvoicingTypography.caption(
                      palette.onSurfaceSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Wrap(
            spacing: InvoicingSpacing.lg,
            runSpacing: InvoicingSpacing.sm,
            children: [
              _DualStatusChip(
                palette: palette,
                label: _isAr ? 'الحالة التجارية:' : 'Commercial Status:',
                badge: InvoicingStatusBadge.commercial(
                  palette: palette,
                  language: language,
                  status: invoice.commercialStatus,
                  useLabelSize: true,
                ),
              ),
              _DualStatusChip(
                palette: palette,
                label: _isAr ? 'الحالة المحاسبية:' : 'Accounting Status:',
                badge: InvoicingStatusBadge.accounting(
                  palette: palette,
                  language: language,
                  status: invoice.accountingStatus,
                  useLabelSize: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DualStatusChip extends StatelessWidget {
  final InvoicingPalette palette;
  final String label;
  final Widget badge;

  const _DualStatusChip({
    required this.palette,
    required this.label,
    required this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: InvoicingSpacing.md,
        vertical: InvoicingSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(InvoicingRadii.control),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: InvoicingTypography.caption(palette.onSurfaceSecondary),
          ),
          const SizedBox(width: InvoicingSpacing.sm),
          badge,
        ],
      ),
    );
  }
}

class InvoicingTabBar extends StatelessWidget {
  final InvoicingPalette palette;
  final InvoicingLanguage language;
  final InvoicingTab activeTab;
  final ValueChanged<InvoicingTab> onTabChanged;

  const InvoicingTabBar({
    super.key,
    required this.palette,
    required this.language,
    required this.activeTab,
    required this.onTabChanged,
  });

  bool get _isAr => language == InvoicingLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: palette.borderDefault, width: 1),
        ),
      ),
      child: Row(
        children: [
          _TabItemButton(
            palette: palette,
            label: _isAr ? 'تفاصيل الفاتورة' : 'Invoice Details',
            isSelected: activeTab == InvoicingTab.details,
            onTap: () => onTabChanged(InvoicingTab.details),
          ),
          const SizedBox(width: InvoicingSpacing.sm),
          _TabItemButton(
            palette: palette,
            label: _isAr
                ? 'الإشعارات الدائنة والمدينة'
                : 'Credit & Debit Notes',
            isSelected: activeTab == InvoicingTab.notes,
            onTap: () => onTabChanged(InvoicingTab.notes),
          ),
        ],
      ),
    );
  }
}

class _TabItemButton extends StatefulWidget {
  final InvoicingPalette palette;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabItemButton({
    required this.palette,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_TabItemButton> createState() => _TabItemButtonState();
}

class _TabItemButtonState extends State<_TabItemButton> {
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
          duration: InvoicingMotion.stateChange,
          curve: InvoicingMotion.stateCurve,
          padding: const EdgeInsets.symmetric(
            horizontal: InvoicingSpacing.lg,
            vertical: InvoicingSpacing.sm,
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
          child: Text(
            widget.label,
            style: InvoicingTypography.label(textColor),
          ),
        ),
      ),
    );
  }
}

class InvoiceLinesTable extends StatelessWidget {
  final InvoicingPalette palette;
  final InvoicingLanguage language;
  final List<InvoiceLineModel> lines;

  const InvoiceLinesTable({
    super.key,
    required this.palette,
    required this.language,
    required this.lines,
  });

  bool get _isAr => language == InvoicingLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(InvoicingRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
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
                    label: _isAr ? 'الكمية' : 'Qty',
                    alignEnd: true,
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'سعر الوحدة' : 'Unit Price',
                    alignEnd: true,
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'الضريبة' : 'Tax',
                    alignEnd: true,
                  ),
                  _HeaderCell(
                    palette: palette,
                    label: _isAr ? 'إجمالي السطر' : 'Line Total',
                    alignEnd: true,
                  ),
                ],
              ),
              ...List<TableRow>.generate(lines.length, (int index) {
                final InvoiceLineModel line = lines[index];
                return TableRow(
                  decoration: BoxDecoration(
                    color: index.isOdd
                        ? palette.subtle.withValues(alpha: 0.4)
                        : palette.surface,
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: InvoicingSpacing.md,
                        vertical: InvoicingSpacing.sm,
                      ),
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '${line.name(language)} (',
                            style: InvoicingTypography.body(palette.onSurface),
                          ),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              line.sku,
                              style: InvoicingTypography.numeric(
                                palette.onSurface,
                              ),
                            ),
                          ),
                          Text(
                            ')',
                            style: InvoicingTypography.body(palette.onSurface),
                          ),
                        ],
                      ),
                    ),
                    _NumericCell(palette: palette, text: '${line.quantity}'),
                    _NumericCell(
                      palette: palette,
                      text: formatInvoiceMoney(line.unitPrice, line.currency),
                    ),
                    _NumericCell(
                      palette: palette,
                      text: formatInvoiceMoney(line.taxAmount, line.currency),
                    ),
                    _NumericCell(
                      palette: palette,
                      text: formatInvoiceMoney(line.lineTotal, line.currency),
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

class AdjustmentNotesTable extends StatelessWidget {
  final InvoicingPalette palette;
  final InvoicingLanguage language;
  final List<AdjustmentNoteModel> notes;

  const AdjustmentNotesTable({
    super.key,
    required this.palette,
    required this.language,
    required this.notes,
  });

  bool get _isAr => language == InvoicingLanguage.ar;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(InvoicingRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: notes.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(InvoicingSpacing.xl),
              child: Text(
                _isAr
                    ? 'لا توجد إشعارات دائنة أو مدينة مسجلة لهذه الفاتورة.'
                    : 'No credit or debit notes recorded for this invoice.',
                style: InvoicingTypography.body(palette.onSurfaceSecondary),
              ),
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 680),
                child: Table(
                  columnWidths: const {
                    0: FlexColumnWidth(1.4),
                    1: FlexColumnWidth(1.1),
                    2: FlexColumnWidth(1.3),
                    3: FlexColumnWidth(2.2),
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
                          label: _isAr ? 'رقم الإشعار' : 'Note #',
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
                          label: _isAr ? 'السبب' : 'Reason',
                        ),
                      ],
                    ),
                    ...List<TableRow>.generate(notes.length, (int index) {
                      final AdjustmentNoteModel note = notes[index];
                      final bool isCredit =
                          note.type == AdjustmentNoteType.creditNote;
                      return TableRow(
                        decoration: BoxDecoration(
                          color: index.isOdd
                              ? palette.subtle.withValues(alpha: 0.4)
                              : palette.surface,
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: InvoicingSpacing.md,
                              vertical: InvoicingSpacing.sm,
                            ),
                            child: Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                note.noteNumber,
                                style: InvoicingTypography.numeric(
                                  palette.onSurface,
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: InvoicingSpacing.md,
                              vertical: InvoicingSpacing.xs,
                            ),
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: InvoicingStatusBadge(
                                palette: palette,
                                tone: isCredit
                                    ? InvoicingBadgeTone.info
                                    : InvoicingBadgeTone.warning,
                                label: isCredit
                                    ? (_isAr ? 'إشعار دائن' : 'Credit Note')
                                    : (_isAr ? 'إشعار مدين' : 'Debit Note'),
                              ),
                            ),
                          ),
                          _NumericCell(
                            palette: palette,
                            text:
                                '${formatInvoiceMoney(note.amount, note.currency)} ${note.currency}',
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: InvoicingSpacing.md,
                              vertical: InvoicingSpacing.sm,
                            ),
                            child: Text(
                              note.reason(language),
                              style: InvoicingTypography.body(
                                palette.onSurface,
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

class _NumericCell extends StatelessWidget {
  final InvoicingPalette palette;
  final String text;

  const _NumericCell({required this.palette, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: InvoicingSpacing.md,
        vertical: InvoicingSpacing.sm,
      ),
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            text,
            style: InvoicingTypography.numeric(palette.onSurface),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 8. STICKY SUMMARY & ACTIONS CARD
// ============================================================================

class InvoiceStickySummaryCard extends StatelessWidget {
  final InvoicingPalette palette;
  final InvoicingLanguage language;
  final InvoiceModel invoice;
  final bool isPosting;
  final VoidCallback onApproveAndPost;
  final VoidCallback onIssueCreditNote;
  final VoidCallback onIssueDebitNote;

  const InvoiceStickySummaryCard({
    super.key,
    required this.palette,
    required this.language,
    required this.invoice,
    required this.isPosting,
    required this.onApproveAndPost,
    required this.onIssueCreditNote,
    required this.onIssueDebitNote,
  });

  bool get _isAr => language == InvoicingLanguage.ar;

  @override
  Widget build(BuildContext context) {
    final String sodNote = _isAr
        ? 'لا يمكن اعتماد وترحيل هذه الفاتورة لأنك منشئها (قاعدة فصل المهام).'
        : 'You cannot approve and post this invoice because you created it (Segregation of Duties).';

    return Container(
      padding: const EdgeInsets.all(InvoicingSpacing.xl),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(InvoicingRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _isAr ? 'ملخص وإجراءات الفاتورة' : 'Invoice Summary & Actions',
            style: InvoicingTypography.heading(palette.onSurface),
          ),
          const SizedBox(height: InvoicingSpacing.lg),
          _SummaryMetricRow(
            palette: palette,
            label: _isAr ? 'المجموع الفرعي' : 'Subtotal',
            value:
                '${formatInvoiceMoney(invoice.subtotal, invoice.currency)} ${invoice.currency}',
          ),
          const SizedBox(height: InvoicingSpacing.md),
          _SummaryMetricRow(
            palette: palette,
            label: _isAr ? 'إجمالي الضريبة' : 'Total Tax',
            value:
                '${formatInvoiceMoney(invoice.taxTotal, invoice.currency)} ${invoice.currency}',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: InvoicingSpacing.md),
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
                style: InvoicingTypography.heading(palette.onSurface),
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: formatInvoiceMoney(
                          invoice.grandTotal,
                          invoice.currency,
                        ),
                        style: InvoicingTypography.heading(
                          palette.onSurface,
                          numeric: true,
                        ),
                      ),
                      TextSpan(
                        text: ' ${invoice.currency}',
                        style: InvoicingTypography.numeric(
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
          const SizedBox(height: InvoicingSpacing.lg),
          InvoicingActionButton(
            palette: palette,
            variant: invoice.isCreatorCurrentUser
                ? InvoicingButtonVariant.disabledLocked
                : InvoicingButtonVariant.primary,
            icon: invoice.isCreatorCurrentUser
                ? Icons.lock_outline
                : Icons.verified_outlined,
            label: _isAr ? 'اعتماد وترحيل تجاري' : 'Approve & Post',
            fullWidth: true,
            isLoading: isPosting,
            isDisabled: !invoice.canApproveAndPost,
            onTap: onApproveAndPost,
          ),
          if (invoice.isCreatorCurrentUser) ...[
            const SizedBox(height: InvoicingSpacing.sm),
            Container(
              padding: const EdgeInsets.all(InvoicingSpacing.sm),
              decoration: BoxDecoration(
                color: palette.warning,
                borderRadius: BorderRadius.circular(InvoicingRadii.control),
              ),
              child: Text(
                sodNote,
                style: InvoicingTypography.caption(palette.onWarning),
              ),
            ),
          ],
          const SizedBox(height: InvoicingSpacing.sm),
          InvoicingActionButton(
            palette: palette,
            variant: InvoicingButtonVariant.secondary,
            icon: Icons.remove_circle_outline,
            label: _isAr ? 'إصدار إشعار دائن' : 'Issue Credit Note',
            fullWidth: true,
            onTap: onIssueCreditNote,
          ),
          const SizedBox(height: InvoicingSpacing.sm),
          InvoicingActionButton(
            palette: palette,
            variant: InvoicingButtonVariant.secondary,
            icon: Icons.add_circle_outline,
            label: _isAr ? 'إصدار إشعار مدين' : 'Issue Debit Note',
            fullWidth: true,
            onTap: onIssueDebitNote,
          ),
        ],
      ),
    );
  }
}

class _SummaryMetricRow extends StatelessWidget {
  final InvoicingPalette palette;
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
          style: InvoicingTypography.body(palette.onSurfaceSecondary),
        ),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            value,
            style: InvoicingTypography.numeric(palette.onSurface),
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// 9. STATUS BADGES & REUSABLE STATEFUL BUTTONS
// ============================================================================

enum InvoicingBadgeTone { info, success, warning, danger, subtle }

class InvoicingStatusBadge extends StatelessWidget {
  final InvoicingPalette palette;
  final InvoicingBadgeTone tone;
  final IconData? icon;
  final String label;
  final bool useLabelSize;

  const InvoicingStatusBadge({
    super.key,
    required this.palette,
    required this.tone,
    this.icon,
    required this.label,
    this.useLabelSize = false,
  });

  factory InvoicingStatusBadge.commercial({
    required InvoicingPalette palette,
    required InvoicingLanguage language,
    required InvoiceCommercialStatus status,
    bool useLabelSize = false,
  }) {
    final bool isAr = language == InvoicingLanguage.ar;
    switch (status) {
      case InvoiceCommercialStatus.commerciallyPosted:
        return InvoicingStatusBadge(
          palette: palette,
          tone: InvoicingBadgeTone.success,
          icon: Icons.check_circle_outline,
          label: isAr ? 'مُرحّل تجاريًا' : 'Commercially Posted',
          useLabelSize: useLabelSize,
        );
      case InvoiceCommercialStatus.draft:
        return InvoicingStatusBadge(
          palette: palette,
          tone: InvoicingBadgeTone.warning,
          icon: Icons.edit_document,
          label: isAr ? 'مسودة' : 'Draft',
          useLabelSize: useLabelSize,
        );
    }
  }

  factory InvoicingStatusBadge.accounting({
    required InvoicingPalette palette,
    required InvoicingLanguage language,
    required InvoiceAccountingStatus status,
    bool useLabelSize = false,
  }) {
    final bool isAr = language == InvoicingLanguage.ar;
    switch (status) {
      case InvoiceAccountingStatus.accountingPostingInProgress:
        return InvoicingStatusBadge(
          palette: palette,
          tone: InvoicingBadgeTone.info,
          icon: Icons.sync,
          label: isAr ? 'قيد الترحيل المحاسبي' : 'Accounting Sync',
          useLabelSize: useLabelSize,
        );
      case InvoiceAccountingStatus.pending:
        return InvoicingStatusBadge(
          palette: palette,
          tone: InvoicingBadgeTone.subtle,
          icon: Icons.schedule,
          label: isAr ? 'قيد الانتظار' : 'Pending',
          useLabelSize: useLabelSize,
        );
      case InvoiceAccountingStatus.requiresReconciliation:
        return InvoicingStatusBadge(
          palette: palette,
          tone: InvoicingBadgeTone.danger,
          icon: Icons.error_outline,
          label: isAr ? 'يتطلب تسوية' : 'Needs Reconciliation',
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
      case InvoicingBadgeTone.info:
        bg = palette.info;
        fg = palette.onInfo;
        break;
      case InvoicingBadgeTone.success:
        bg = palette.success;
        fg = palette.onSuccess;
        break;
      case InvoicingBadgeTone.warning:
        bg = palette.warning;
        fg = palette.onWarning;
        break;
      case InvoicingBadgeTone.danger:
        bg = palette.danger;
        fg = palette.onDanger;
        break;
      case InvoicingBadgeTone.subtle:
        bg = palette.subtle;
        fg = palette.onSubtle;
        border = Border.all(color: palette.borderDefault, width: 1);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: InvoicingSpacing.md,
        vertical: InvoicingSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(InvoicingRadii.pill),
        border: border,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: InvoicingSpacing.xs),
          ],
          Text(
            label,
            style: useLabelSize
                ? InvoicingTypography.label(fg)
                : InvoicingTypography.caption(fg),
          ),
        ],
      ),
    );
  }
}

enum InvoicingButtonVariant { primary, secondary, disabledLocked }

class InvoicingActionButton extends StatefulWidget {
  final InvoicingPalette palette;
  final InvoicingButtonVariant variant;
  final IconData? icon;
  final String label;
  final VoidCallback onTap;
  final bool fullWidth;
  final bool isDisabled;
  final bool isLoading;

  const InvoicingActionButton({
    super.key,
    required this.palette,
    required this.variant,
    this.icon,
    required this.label,
    required this.onTap,
    this.fullWidth = false,
    this.isDisabled = false,
    this.isLoading = false,
  });

  @override
  State<InvoicingActionButton> createState() => _InvoicingActionButtonState();
}

class _InvoicingActionButtonState extends State<InvoicingActionButton> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final bool effectiveDisabled = widget.isDisabled || widget.isLoading;
    final InvoicingPalette p = widget.palette;

    Color bg;
    Color fg;
    Color borderColor;

    switch (widget.variant) {
      case InvoicingButtonVariant.primary:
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
      case InvoicingButtonVariant.secondary:
        bg = effectiveDisabled
            ? p.surface
            : (_hovered || _pressed ? p.subtle : p.surface);
        fg = effectiveDisabled ? p.onSurfaceSecondary : p.onSurface;
        borderColor = effectiveDisabled ? p.borderDefault : p.borderControl;
        break;
      case InvoicingButtonVariant.disabledLocked:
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
            duration: InvoicingMotion.stateChange,
            curve: InvoicingMotion.stateCurve,
            width: widget.fullWidth ? double.infinity : null,
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(
              horizontal: InvoicingSpacing.lg,
              vertical: InvoicingSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(InvoicingRadii.control),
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
                  const SizedBox(width: InvoicingSpacing.sm),
                ] else if (widget.icon != null) ...[
                  Icon(widget.icon, size: 18, color: fg),
                  const SizedBox(width: InvoicingSpacing.sm),
                ],
                Text(widget.label, style: InvoicingTypography.label(fg)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class InvoicingIconButton extends StatefulWidget {
  final InvoicingPalette palette;
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const InvoicingIconButton({
    super.key,
    required this.palette,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  State<InvoicingIconButton> createState() => _InvoicingIconButtonState();
}

class _InvoicingIconButtonState extends State<InvoicingIconButton> {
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
              duration: InvoicingMotion.stateChange,
              curve: InvoicingMotion.stateCurve,
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _hovered
                    ? widget.palette.subtle
                    : widget.palette.surface,
                borderRadius: BorderRadius.circular(InvoicingRadii.control),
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
