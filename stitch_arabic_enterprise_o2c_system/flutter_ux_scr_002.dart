import 'package:flutter/material.dart';

// ============================================================================
// 1. DESIGN SYSTEM TOKENS (WCAG 2.2 AA — Light & Dark Modes)
//    Note: Per DESIGN.md, this system uses flat neutral surfaces and 1px
//    borders with zero decorative gradients.
// ============================================================================

class CustomersPalette {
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
  final Color backdrop;

  const CustomersPalette({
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
    required this.backdrop,
  });

  static const CustomersPalette light = CustomersPalette(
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
    backdrop: Color(0x661F2328),
  );

  static const CustomersPalette dark = CustomersPalette(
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
    backdrop: Color(0xBF0D1117),
  );
}

class CustomersSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class CustomersRadii {
  static const double control = 6;
  static const double card = 6;
  static const double pill = 9999;
}

class CustomersTypography {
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

  static TextStyle label(Color color, {bool underline = false}) => TextStyle(
    fontFamily: sansFont,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: color,
    decoration: underline ? TextDecoration.underline : null,
    decorationColor: color,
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

enum CustomersLanguage { ar, en }

enum CustomerStatus { active, suspended, blocked }

enum CustomerStatusFilter { all, active, suspended, blocked }

class CustomersScopeModel {
  final String tenantId;
  final String companyId;
  final String userNameAr;
  final String userNameEn;
  final String userInitial;

  const CustomersScopeModel({
    required this.tenantId,
    required this.companyId,
    required this.userNameAr,
    required this.userNameEn,
    required this.userInitial,
  });
}

class CustomersNavItemModel {
  final String id;
  final String labelAr;
  final String labelEn;
  final IconData icon;
  final bool isLocked;

  const CustomersNavItemModel({
    required this.id,
    required this.labelAr,
    required this.labelEn,
    required this.icon,
    this.isLocked = false,
  });
}

class CustomerAddressModel {
  final String id;
  final String addressAr;
  final String addressEn;
  final bool isBillingDefault;

  const CustomerAddressModel({
    required this.id,
    required this.addressAr,
    required this.addressEn,
    required this.isBillingDefault,
  });
}

class CustomerModel {
  final String uuid;
  final String code;
  final String nameAr;
  final String nameEn;
  final String defaultCurrency;
  final int paymentDays;
  final CustomerStatus status;
  final String createdDate;
  final List<CustomerAddressModel> addresses;

  const CustomerModel({
    required this.uuid,
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.defaultCurrency,
    required this.paymentDays,
    required this.status,
    required this.createdDate,
    required this.addresses,
  });

  CustomerModel copyWith({CustomerStatus? status}) {
    return CustomerModel(
      uuid: uuid,
      code: code,
      nameAr: nameAr,
      nameEn: nameEn,
      defaultCurrency: defaultCurrency,
      paymentDays: paymentDays,
      status: status ?? this.status,
      createdDate: createdDate,
      addresses: addresses,
    );
  }
}

class CustomersManagementData {
  final CustomersScopeModel scope;
  final List<CustomersNavItemModel> readyNavItems;
  final List<CustomersNavItemModel> commercialNavItems;
  final int pageSize;
  final int totalRecords;
  final int totalPages;
  final List<CustomerModel> customers;

  const CustomersManagementData({
    required this.scope,
    required this.readyNavItems,
    required this.commercialNavItems,
    required this.pageSize,
    required this.totalRecords,
    required this.totalPages,
    required this.customers,
  });

  factory CustomersManagementData.sample() {
    return const CustomersManagementData(
      scope: CustomersScopeModel(
        tenantId: 'tenant-01',
        companyId: 'comp-ye-01',
        userNameAr: 'مدير المبيعات',
        userNameEn: 'Sales Manager',
        userInitial: 'م',
      ),
      readyNavItems: [
        CustomersNavItemModel(
          id: 'reports',
          labelAr: 'التقارير والعمليات',
          labelEn: 'Reports & Operations',
          icon: Icons.bar_chart_outlined,
        ),
        CustomersNavItemModel(
          id: 'catalog',
          labelAr: 'كتالوج المنتجات',
          labelEn: 'Product Catalog',
          icon: Icons.inventory_2_outlined,
        ),
        CustomersNavItemModel(
          id: 'pricing',
          labelAr: 'محاكي التسعير',
          labelEn: 'Pricing Simulator',
          icon: Icons.calculate_outlined,
        ),
      ],
      commercialNavItems: [
        CustomersNavItemModel(
          id: 'customers',
          labelAr: 'العملاء',
          labelEn: 'Customers',
          icon: Icons.group_outlined,
        ),
        CustomersNavItemModel(
          id: 'quotations',
          labelAr: 'عروض الأسعار',
          labelEn: 'Quotations',
          icon: Icons.request_quote_outlined,
          isLocked: true,
        ),
        CustomersNavItemModel(
          id: 'orders',
          labelAr: 'أوامر البيع',
          labelEn: 'Sales Orders',
          icon: Icons.shopping_cart_outlined,
          isLocked: true,
        ),
        CustomersNavItemModel(
          id: 'deliveries',
          labelAr: 'التسليمات',
          labelEn: 'Deliveries',
          icon: Icons.local_shipping_outlined,
          isLocked: true,
        ),
        CustomersNavItemModel(
          id: 'invoices',
          labelAr: 'الفواتير',
          labelEn: 'Invoices',
          icon: Icons.receipt_long_outlined,
          isLocked: true,
        ),
        CustomersNavItemModel(
          id: 'payments',
          labelAr: 'المدفوعات',
          labelEn: 'Payments',
          icon: Icons.payments_outlined,
          isLocked: true,
        ),
        CustomersNavItemModel(
          id: 'returns',
          labelAr: 'المرتجعات',
          labelEn: 'Sales Returns',
          icon: Icons.assignment_return_outlined,
          isLocked: true,
        ),
      ],
      pageSize: 20,
      totalRecords: 68,
      totalPages: 4,
      customers: [
        CustomerModel(
          uuid: 'c9a1-4f82-8e1b',
          code: 'CUST-1042',
          nameAr: 'شركة النخبة للتجارة والمقاولات',
          nameEn: 'Al-Nukhba Trading & Contracting Co.',
          defaultCurrency: 'YER',
          paymentDays: 30,
          status: CustomerStatus.active,
          createdDate: '2026-08-14',
          addresses: [
            CustomerAddressModel(
              id: 'addr-1',
              addressAr: 'صنعاء — شارع الستين الجنوبي، مبنى النخبة التجاري',
              addressEn: 'Sanaa — South 60th St, Al-Nukhba Commercial Bldg',
              isBillingDefault: true,
            ),
          ],
        ),
        CustomerModel(
          uuid: 'b4d8-91c3-7a02',
          code: 'CUST-1041',
          nameAr: 'مؤسسة الأفق للتوريدات الصناعية',
          nameEn: 'Al-Ufuq Industrial Supplies Est.',
          defaultCurrency: 'SAR',
          paymentDays: 45,
          status: CustomerStatus.suspended,
          createdDate: '2026-07-22',
          addresses: [
            CustomerAddressModel(
              id: 'addr-2',
              addressAr: 'عدن — المنطقة الحرة، بلوك 4',
              addressEn: 'Aden — Free Zone, Block 4',
              isBillingDefault: true,
            ),
          ],
        ),
        CustomerModel(
          uuid: 'e7f2-10a4-5c39',
          code: 'CUST-1038',
          nameAr: 'شركة الساحل للمقاولات العامة',
          nameEn: 'Al-Sahel General Contracting Co.',
          defaultCurrency: 'YER',
          paymentDays: 15,
          status: CustomerStatus.blocked,
          createdDate: '2026-06-09',
          addresses: [
            CustomerAddressModel(
              id: 'addr-3',
              addressAr: 'الحديدة — شارع الميناء الرئيسي',
              addressEn: 'Hodeidah — Main Port Street',
              isBillingDefault: true,
            ),
          ],
        ),
      ],
    );
  }
}

// ============================================================================
// 3. MAIN STATEFUL SCREEN
// ============================================================================

class CustomersManagementScreen extends StatefulWidget {
  final CustomersManagementData data;
  final ValueChanged<String>? onNavigate;
  final ValueChanged<CustomerModel>? onCreateCustomer;
  final void Function(CustomerModel customer, CustomerStatus newStatus)?
  onChangeCustomerStatus;

  const CustomersManagementScreen({
    super.key,
    required this.data,
    this.onNavigate,
    this.onCreateCustomer,
    this.onChangeCustomerStatus,
  });

  @override
  State<CustomersManagementScreen> createState() =>
      _CustomersManagementScreenState();
}

class _CustomersManagementScreenState extends State<CustomersManagementScreen> {
  bool _isDarkMode = false;
  CustomersLanguage _language = CustomersLanguage.ar;
  bool _isSidebarOpen = true;
  String _activeNavId = 'customers';
  String _searchQuery = '';
  CustomerStatusFilter _statusFilter = CustomerStatusFilter.all;
  int _currentPage = 1;
  late List<CustomerModel> _customers;
  late String _selectedCustomerCode;
  bool _isCreateDrawerOpen = true;
  bool _isStatusModalOpen = false;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _customers = List<CustomerModel>.from(widget.data.customers);
    _selectedCustomerCode = _customers.isNotEmpty ? _customers.first.code : '';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  CustomersPalette get _palette =>
      _isDarkMode ? CustomersPalette.dark : CustomersPalette.light;

  bool get _isAr => _language == CustomersLanguage.ar;

  List<CustomerModel> get _filteredCustomers {
    final q = _searchQuery.trim().toLowerCase();
    return _customers.where((c) {
      final matchesStatus = switch (_statusFilter) {
        CustomerStatusFilter.all => true,
        CustomerStatusFilter.active => c.status == CustomerStatus.active,
        CustomerStatusFilter.suspended => c.status == CustomerStatus.suspended,
        CustomerStatusFilter.blocked => c.status == CustomerStatus.blocked,
      };
      if (!matchesStatus) return false;
      if (q.isEmpty) return true;
      return c.code.toLowerCase().contains(q) ||
          c.nameAr.toLowerCase().contains(q) ||
          c.nameEn.toLowerCase().contains(q);
    }).toList();
  }

  CustomerModel? get _selectedCustomer {
    final list = _filteredCustomers;
    if (list.isEmpty) return null;
    for (final c in list) {
      if (c.code == _selectedCustomerCode) return c;
    }
    return list.first;
  }

  void _handleCreateCustomer(CustomerModel created) {
    setState(() {
      _customers.insert(0, created);
      _selectedCustomerCode = created.code;
      _isCreateDrawerOpen = false;
    });
    widget.onCreateCustomer?.call(created);
  }

  void _handleConfirmStatusChange() {
    final selected = _selectedCustomer;
    if (selected == null) return;
    final nextStatus = switch (selected.status) {
      CustomerStatus.active => CustomerStatus.suspended,
      CustomerStatus.suspended => CustomerStatus.blocked,
      CustomerStatus.blocked => CustomerStatus.active,
    };
    setState(() {
      final index = _customers.indexWhere((c) => c.code == selected.code);
      if (index != -1) {
        _customers[index] = selected.copyWith(status: nextStatus);
      }
      _isStatusModalOpen = false;
    });
    widget.onChangeCustomerStatus?.call(selected, nextStatus);
  }

  @override
  Widget build(BuildContext context) {
    final palette = _palette;
    final filtered = _filteredCustomers;
    final selected = _selectedCustomer;

    return Directionality(
      textDirection: _isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: palette.canvas,
        body: Column(
          children: [
            CustomersTopUtilityBar(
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
                            CustomersNavigationSidebar(
                              palette: palette,
                              isAr: _isAr,
                              readyItems: widget.data.readyNavItems,
                              commercialItems: widget.data.commercialNavItems,
                              activeNavId: _activeNavId,
                              onSelectNav: (id) {
                                setState(() => _activeNavId = id);
                                widget.onNavigate?.call(id);
                              },
                            ),
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(
                                CustomersSpacing.xl,
                              ),
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 1440,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      CustomersPageHeader(
                                        palette: palette,
                                        isAr: _isAr,
                                        onCreatePressed: () {
                                          setState(
                                            () => _isCreateDrawerOpen = true,
                                          );
                                        },
                                      ),
                                      const SizedBox(
                                        height: CustomersSpacing.lg,
                                      ),
                                      CustomersFilterToolbar(
                                        palette: palette,
                                        isAr: _isAr,
                                        searchController: _searchController,
                                        statusFilter: _statusFilter,
                                        onSearchChanged: (val) {
                                          setState(() => _searchQuery = val);
                                        },
                                        onStatusFilterChanged: (filter) {
                                          setState(
                                            () => _statusFilter = filter,
                                          );
                                        },
                                      ),
                                      const SizedBox(
                                        height: CustomersSpacing.lg,
                                      ),
                                      CustomersDataTable(
                                        palette: palette,
                                        isAr: _isAr,
                                        customers: filtered,
                                        selectedCode: selected?.code,
                                        pageSize: widget.data.pageSize,
                                        totalRecords: widget.data.totalRecords,
                                        currentPage: _currentPage,
                                        totalPages: widget.data.totalPages,
                                        onSelectCustomer: (customer) {
                                          setState(
                                            () => _selectedCustomerCode =
                                                customer.code,
                                          );
                                        },
                                        onPreviousPage: _currentPage > 1
                                            ? () =>
                                                  setState(() => _currentPage--)
                                            : null,
                                        onNextPage:
                                            _currentPage <
                                                widget.data.totalPages
                                            ? () =>
                                                  setState(() => _currentPage++)
                                            : null,
                                      ),
                                      if (selected != null) ...[
                                        const SizedBox(
                                          height: CustomersSpacing.lg,
                                        ),
                                        CustomerProfileCard(
                                          palette: palette,
                                          isAr: _isAr,
                                          customer: selected,
                                          onChangeStatusPressed: () {
                                            setState(
                                              () => _isStatusModalOpen = true,
                                            );
                                          },
                                        ),
                                      ],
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
                  if (_isCreateDrawerOpen)
                    Positioned.directional(
                      textDirection: _isAr
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      top: 0,
                      bottom: 0,
                      end: 0,
                      child: CreateCustomerSlideOverDrawer(
                        palette: palette,
                        isAr: _isAr,
                        nextSuggestedCode:
                            'CUST-${1043 + (_customers.length - widget.data.customers.length)}',
                        onClose: () {
                          setState(() => _isCreateDrawerOpen = false);
                        },
                        onSave: _handleCreateCustomer,
                      ),
                    ),
                  if (_isStatusModalOpen)
                    StatusChangeConfirmModal(
                      palette: palette,
                      isAr: _isAr,
                      onCancel: () {
                        setState(() => _isStatusModalOpen = false);
                      },
                      onConfirm: _handleConfirmStatusChange,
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

class CustomersTopUtilityBar extends StatelessWidget {
  final CustomersPalette palette;
  final bool isAr;
  final bool isDarkMode;
  final CustomersScopeModel scope;
  final VoidCallback onToggleSidebar;
  final ValueChanged<CustomersLanguage> onSelectLanguage;
  final VoidCallback onToggleTheme;

  const CustomersTopUtilityBar({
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
      padding: const EdgeInsets.symmetric(horizontal: CustomersSpacing.lg),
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
          const SizedBox(width: CustomersSpacing.md),
          Flexible(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    isAr
                        ? 'نظام المبيعات والتدفق النقدي'
                        : 'Sales & Cashflow System',
                    style: CustomersTypography.heading(palette.onSurface),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: CustomersSpacing.md),
                _ScopePillBadge(palette: palette, isAr: isAr, scope: scope),
              ],
            ),
          ),
          const SizedBox(width: CustomersSpacing.md),
          _LanguageSwitcherPill(
            palette: palette,
            isAr: isAr,
            onSelectLanguage: onSelectLanguage,
          ),
          const SizedBox(width: CustomersSpacing.md),
          _UtilityIconButton(
            palette: palette,
            icon: isDarkMode
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
            tooltip: isAr ? 'تبديل المظهر الفاتح والداكن' : 'Toggle Theme',
            onPressed: onToggleTheme,
          ),
          const SizedBox(width: CustomersSpacing.md),
          _UserAvatarChip(palette: palette, isAr: isAr, scope: scope),
        ],
      ),
    );
  }
}

class _UtilityIconButton extends StatefulWidget {
  final CustomersPalette palette;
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
              borderRadius: BorderRadius.circular(CustomersRadii.control),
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
  final CustomersPalette palette;
  final bool isAr;
  final CustomersScopeModel scope;

  const _ScopePillBadge({
    required this.palette,
    required this.isAr,
    required this.scope,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: CustomersSpacing.md,
        vertical: CustomersSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(CustomersRadii.pill),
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
          const SizedBox(width: CustomersSpacing.xs),
          Text(
            isAr ? 'المستأجر: ' : 'Tenant: ',
            style: CustomersTypography.caption(palette.onSurfaceSecondary),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              scope.tenantId,
              style: CustomersTypography.caption(
                palette.onSurface,
                numeric: true,
              ),
            ),
          ),
          Text(
            isAr ? ' · الشركة: ' : ' · Company: ',
            style: CustomersTypography.caption(palette.onSurfaceSecondary),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              scope.companyId,
              style: CustomersTypography.caption(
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
  final CustomersPalette palette;
  final bool isAr;
  final ValueChanged<CustomersLanguage> onSelectLanguage;

  const _LanguageSwitcherPill({
    required this.palette,
    required this.isAr,
    required this.onSelectLanguage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(CustomersSpacing.xs),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(CustomersRadii.pill),
        border: Border.all(color: palette.borderControl, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LanguagePillOption(
            palette: palette,
            label: 'العربية',
            isSelected: isAr,
            onTap: () => onSelectLanguage(CustomersLanguage.ar),
          ),
          _LanguagePillOption(
            palette: palette,
            label: 'English',
            isSelected: !isAr,
            onTap: () => onSelectLanguage(CustomersLanguage.en),
          ),
        ],
      ),
    );
  }
}

class _LanguagePillOption extends StatefulWidget {
  final CustomersPalette palette;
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
            horizontal: CustomersSpacing.md,
            vertical: CustomersSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: widget.isSelected ? p.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(CustomersRadii.pill),
            border: widget.isSelected
                ? Border.all(color: p.borderDefault, width: 1)
                : Border.all(color: Colors.transparent, width: 1),
          ),
          child: Text(
            widget.label,
            style: CustomersTypography.label(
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
  final CustomersPalette palette;
  final bool isAr;
  final CustomersScopeModel scope;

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
        padding: const EdgeInsets.symmetric(horizontal: CustomersSpacing.sm),
        decoration: BoxDecoration(
          color: _hovered ? p.subtle : p.surface,
          borderRadius: BorderRadius.circular(CustomersRadii.control),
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
                borderRadius: BorderRadius.circular(CustomersRadii.pill),
              ),
              child: Text(
                widget.scope.userInitial,
                style: CustomersTypography.caption(p.onInfo),
              ),
            ),
            const SizedBox(width: CustomersSpacing.sm),
            Text(
              widget.isAr ? widget.scope.userNameAr : widget.scope.userNameEn,
              style: CustomersTypography.label(p.onSurface),
            ),
            const SizedBox(width: CustomersSpacing.xs),
            Icon(Icons.expand_more, size: 16, color: p.onSurfaceSecondary),
          ],
        ),
      ),
    );
  }
}

class CustomersNavigationSidebar extends StatelessWidget {
  final CustomersPalette palette;
  final bool isAr;
  final List<CustomersNavItemModel> readyItems;
  final List<CustomersNavItemModel> commercialItems;
  final String activeNavId;
  final ValueChanged<String> onSelectNav;

  const CustomersNavigationSidebar({
    super.key,
    required this.palette,
    required this.isAr,
    required this.readyItems,
    required this.commercialItems,
    required this.activeNavId,
    required this.onSelectNav,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(CustomersSpacing.md),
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
              horizontal: CustomersSpacing.md,
              vertical: CustomersSpacing.xs,
            ),
            child: Text(
              isAr ? 'النطاق التشغيلي الجاهز' : 'Ready Operational Scope',
              style: CustomersTypography.caption(palette.onSurfaceSecondary),
            ),
          ),
          const SizedBox(height: CustomersSpacing.xs),
          for (final item in readyItems) ...[
            _SidebarNavTile(
              palette: palette,
              isAr: isAr,
              item: item,
              isActive: item.id == activeNavId,
              onTap: () => onSelectNav(item.id),
            ),
            const SizedBox(height: CustomersSpacing.xs),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(vertical: CustomersSpacing.md),
            child: Divider(
              height: 1,
              thickness: 1,
              color: palette.borderDefault,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: CustomersSpacing.md,
              vertical: CustomersSpacing.xs,
            ),
            child: Text(
              isAr ? 'العمليات التجارية' : 'Commercial Operations',
              style: CustomersTypography.caption(palette.onSurfaceSecondary),
            ),
          ),
          const SizedBox(height: CustomersSpacing.xs),
          for (final item in commercialItems) ...[
            _SidebarNavTile(
              palette: palette,
              isAr: isAr,
              item: item,
              isActive: item.id == activeNavId,
              onTap: item.isLocked ? null : () => onSelectNav(item.id),
            ),
            const SizedBox(height: CustomersSpacing.xs),
          ],
        ],
      ),
    );
  }
}

class _SidebarNavTile extends StatefulWidget {
  final CustomersPalette palette;
  final bool isAr;
  final CustomersNavItemModel item;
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
            horizontal: CustomersSpacing.md,
            vertical: locked ? CustomersSpacing.xs : CustomersSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(CustomersRadii.control),
            border: border,
          ),
          child: Row(
            children: [
              Icon(widget.item.icon, size: locked ? 16 : 18, color: iconColor),
              const SizedBox(width: CustomersSpacing.md),
              Expanded(
                child: Text(
                  widget.isAr ? widget.item.labelAr : widget.item.labelEn,
                  style: CustomersTypography.label(textColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CustomersPageHeader extends StatelessWidget {
  final CustomersPalette palette;
  final bool isAr;
  final VoidCallback onCreatePressed;

  const CustomersPageHeader({
    super.key,
    required this.palette,
    required this.isAr,
    required this.onCreatePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: CustomersSpacing.md,
      runSpacing: CustomersSpacing.md,
      children: [
        Text(
          isAr ? 'إدارة العملاء' : 'Customers Management',
          style: CustomersTypography.display(palette.onSurface),
        ),
        _PrimaryButton(
          palette: palette,
          icon: Icons.person_add_outlined,
          label: isAr ? 'إنشاء عميل جديد' : 'Create Customer',
          onPressed: onCreatePressed,
        ),
      ],
    );
  }
}

class CustomersFilterToolbar extends StatelessWidget {
  final CustomersPalette palette;
  final bool isAr;
  final TextEditingController searchController;
  final CustomerStatusFilter statusFilter;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<CustomerStatusFilter> onStatusFilterChanged;

  const CustomersFilterToolbar({
    super.key,
    required this.palette,
    required this.isAr,
    required this.searchController,
    required this.statusFilter,
    required this.onSearchChanged,
    required this.onStatusFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(CustomersSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(CustomersRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Wrap(
        spacing: CustomersSpacing.lg,
        runSpacing: CustomersSpacing.md,
        crossAxisAlignment: WrapCrossAlignment.end,
        children: [
          SizedBox(
            width: 320,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAr ? 'البحث' : 'Search',
                  style: CustomersTypography.label(palette.onSurface),
                ),
                const SizedBox(height: CustomersSpacing.xs),
                TextField(
                  controller: searchController,
                  onChanged: onSearchChanged,
                  style: CustomersTypography.body(palette.onSurface),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: palette.surface,
                    hintText: isAr
                        ? 'ابحث برمز العميل أو الاسم...'
                        : 'Search by customer code or name...',
                    hintStyle: CustomersTypography.body(
                      palette.onSurfaceSecondary,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      size: 18,
                      color: palette.onSurfaceSecondary,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: CustomersSpacing.md,
                      vertical: CustomersSpacing.sm,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        CustomersRadii.control,
                      ),
                      borderSide: BorderSide(
                        color: palette.borderControl,
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        CustomersRadii.control,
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
            width: 170,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAr ? 'الحالة' : 'Status',
                  style: CustomersTypography.label(palette.onSurface),
                ),
                const SizedBox(height: CustomersSpacing.xs),
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(
                    horizontal: CustomersSpacing.md,
                  ),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(CustomersRadii.control),
                    border: Border.all(color: palette.borderControl, width: 1),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<CustomerStatusFilter>(
                      value: statusFilter,
                      isExpanded: true,
                      dropdownColor: palette.surface,
                      style: CustomersTypography.body(palette.onSurface),
                      icon: Icon(
                        Icons.expand_more,
                        size: 18,
                        color: palette.onSurfaceSecondary,
                      ),
                      items: [
                        DropdownMenuItem(
                          value: CustomerStatusFilter.all,
                          child: Text(isAr ? 'الكل' : 'All'),
                        ),
                        DropdownMenuItem(
                          value: CustomerStatusFilter.active,
                          child: Text(isAr ? 'نشط' : 'Active'),
                        ),
                        DropdownMenuItem(
                          value: CustomerStatusFilter.suspended,
                          child: Text(isAr ? 'موقوف' : 'Suspended'),
                        ),
                        DropdownMenuItem(
                          value: CustomerStatusFilter.blocked,
                          child: Text(isAr ? 'محظور' : 'Blocked'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) onStatusFilterChanged(val);
                      },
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

class CustomersDataTable extends StatelessWidget {
  final CustomersPalette palette;
  final bool isAr;
  final List<CustomerModel> customers;
  final String? selectedCode;
  final int pageSize;
  final int totalRecords;
  final int currentPage;
  final int totalPages;
  final ValueChanged<CustomerModel> onSelectCustomer;
  final VoidCallback? onPreviousPage;
  final VoidCallback? onNextPage;

  const CustomersDataTable({
    super.key,
    required this.palette,
    required this.isAr,
    required this.customers,
    required this.selectedCode,
    required this.pageSize,
    required this.totalRecords,
    required this.currentPage,
    required this.totalPages,
    required this.onSelectCustomer,
    this.onPreviousPage,
    this.onNextPage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(CustomersRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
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
                        for (int i = 0; i < customers.length; i++)
                          _CustomerTableRow(
                            palette: palette,
                            isAr: isAr,
                            customer: customers[i],
                            isSelected: customers[i].code == selectedCode,
                            isStriped: i.isEven && i != 0,
                            onSelect: () => onSelectCustomer(customers[i]),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: CustomersSpacing.lg,
              vertical: CustomersSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: palette.surface,
              border: Border(
                top: BorderSide(color: palette.borderDefault, width: 1),
              ),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: CustomersSpacing.md,
              runSpacing: CustomersSpacing.sm,
              children: [
                Text(
                  isAr
                      ? 'عرض $pageSize سجل في الصفحة · إجمالي السجلات: $totalRecords'
                      : 'Showing $pageSize per page · Total records: $totalRecords',
                  style: CustomersTypography.caption(
                    palette.onSurfaceSecondary,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isAr
                          ? 'صفحة $currentPage من $totalPages'
                          : 'Page $currentPage of $totalPages',
                      style: CustomersTypography.caption(
                        palette.onSurfaceSecondary,
                      ),
                    ),
                    const SizedBox(width: CustomersSpacing.sm),
                    _PaginationIconButton(
                      palette: palette,
                      icon: Icons.chevron_right,
                      onPressed: onPreviousPage,
                    ),
                    const SizedBox(width: CustomersSpacing.xs),
                    _PaginationIconButton(
                      palette: palette,
                      icon: Icons.chevron_left,
                      onPressed: onNextPage,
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
            label: isAr ? 'رمز العميل' : 'Code',
            alignEnd: false,
            alignCenter: false,
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 240,
            label: isAr ? 'اسم العميل' : 'Customer Name',
            alignEnd: false,
            alignCenter: false,
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 130,
            label: isAr ? 'العملة الافتراضية' : 'Currency',
            alignEnd: false,
            alignCenter: false,
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 110,
            label: isAr ? 'أيام السداد' : 'Payment Days',
            alignEnd: true,
            alignCenter: false,
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 110,
            label: isAr ? 'الحالة' : 'Status',
            alignEnd: false,
            alignCenter: false,
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 120,
            label: isAr ? 'تاريخ الإنشاء' : 'Created Date',
            alignEnd: false,
            alignCenter: false,
            hasEndBorder: true,
          ),
          _HeaderCell(
            palette: palette,
            width: 80,
            label: isAr ? 'إجراء' : 'Action',
            alignEnd: false,
            alignCenter: true,
            hasEndBorder: false,
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final CustomersPalette palette;
  final double width;
  final String label;
  final bool alignEnd;
  final bool alignCenter;
  final bool hasEndBorder;

  const _HeaderCell({
    required this.palette,
    required this.width,
    required this.label,
    required this.alignEnd,
    required this.alignCenter,
    required this.hasEndBorder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(
        horizontal: CustomersSpacing.md,
        vertical: CustomersSpacing.sm,
      ),
      alignment: alignCenter
          ? Alignment.center
          : (alignEnd
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart),
      decoration: BoxDecoration(
        border: hasEndBorder
            ? BorderDirectional(
                end: BorderSide(color: palette.borderDefault, width: 1),
              )
            : null,
      ),
      child: Text(label, style: CustomersTypography.label(palette.onSurface)),
    );
  }
}

class _CustomerTableRow extends StatefulWidget {
  final CustomersPalette palette;
  final bool isAr;
  final CustomerModel customer;
  final bool isSelected;
  final bool isStriped;
  final VoidCallback onSelect;

  const _CustomerTableRow({
    required this.palette,
    required this.isAr,
    required this.customer,
    required this.isSelected,
    required this.isStriped,
    required this.onSelect,
  });

  @override
  State<_CustomerTableRow> createState() => _CustomerTableRowState();
}

class _CustomerTableRowState extends State<_CustomerTableRow> {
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

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onSelect,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          constraints: const BoxConstraints(minHeight: 36),
          decoration: BoxDecoration(
            color: bgColor,
            border: Border(
              bottom: BorderSide(color: p.borderDefault, width: 1),
            ),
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
                    widget.customer.code,
                    style: CustomersTypography.numeric(p.onSurface),
                  ),
                ),
              ),
              _DataCell(
                palette: p,
                width: 240,
                hasEndBorder: true,
                child: Text(
                  widget.isAr ? widget.customer.nameAr : widget.customer.nameEn,
                  style: CustomersTypography.body(p.onSurface),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              _DataCell(
                palette: p,
                width: 130,
                hasEndBorder: true,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    widget.customer.defaultCurrency,
                    style: CustomersTypography.numeric(p.onSurface),
                  ),
                ),
              ),
              _DataCell(
                palette: p,
                width: 110,
                hasEndBorder: true,
                alignment: AlignmentDirectional.centerEnd,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    widget.customer.paymentDays.toString(),
                    style: CustomersTypography.numeric(p.onSurface),
                  ),
                ),
              ),
              _DataCell(
                palette: p,
                width: 110,
                hasEndBorder: true,
                child: CustomerStatusBadge(
                  palette: p,
                  isAr: widget.isAr,
                  status: widget.customer.status,
                ),
              ),
              _DataCell(
                palette: p,
                width: 120,
                hasEndBorder: true,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    widget.customer.createdDate,
                    style: CustomersTypography.numeric(p.onSurfaceSecondary),
                  ),
                ),
              ),
              _DataCell(
                palette: p,
                width: 80,
                hasEndBorder: false,
                alignment: Alignment.center,
                child: _ViewRowLink(
                  palette: p,
                  label: widget.isAr ? 'عرض' : 'View',
                  onTap: widget.onSelect,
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
  final CustomersPalette palette;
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
        horizontal: CustomersSpacing.md,
        vertical: CustomersSpacing.xs,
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

class _ViewRowLink extends StatefulWidget {
  final CustomersPalette palette;
  final String label;
  final VoidCallback onTap;

  const _ViewRowLink({
    required this.palette,
    required this.label,
    required this.onTap,
  });

  @override
  State<_ViewRowLink> createState() => _ViewRowLinkState();
}

class _ViewRowLinkState extends State<_ViewRowLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Text(
          widget.label,
          style: CustomersTypography.label(
            widget.palette.primary,
            underline: _hovered,
          ),
        ),
      ),
    );
  }
}

class _PaginationIconButton extends StatefulWidget {
  final CustomersPalette palette;
  final IconData icon;
  final VoidCallback? onPressed;

  const _PaginationIconButton({
    required this.palette,
    required this.icon,
    this.onPressed,
  });

  @override
  State<_PaginationIconButton> createState() => _PaginationIconButtonState();
}

class _PaginationIconButtonState extends State<_PaginationIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final enabled = widget.onPressed != null;

    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: enabled && _hovered ? p.subtle : p.surface,
            borderRadius: BorderRadius.circular(CustomersRadii.control),
            border: Border.all(color: p.borderControl, width: 1),
          ),
          child: Icon(
            widget.icon,
            size: 18,
            color: enabled ? p.onSurface : p.onSurfaceSecondary,
          ),
        ),
      ),
    );
  }
}

class CustomerStatusBadge extends StatelessWidget {
  final CustomersPalette palette;
  final bool isAr;
  final CustomerStatus status;

  const CustomerStatusBadge({
    super.key,
    required this.palette,
    required this.isAr,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon, label) = switch (status) {
      CustomerStatus.active => (
        palette.success,
        palette.onSuccess,
        Icons.check_circle_outline,
        isAr ? 'نشط' : 'Active',
      ),
      CustomerStatus.suspended => (
        palette.warning,
        palette.onWarning,
        Icons.pause_circle_outline,
        isAr ? 'موقوف' : 'Suspended',
      ),
      CustomerStatus.blocked => (
        palette.danger,
        palette.onDanger,
        Icons.block,
        isAr ? 'محظور' : 'Blocked',
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: CustomersSpacing.md,
        vertical: CustomersSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(CustomersRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: CustomersSpacing.xs),
          Text(label, style: CustomersTypography.label(fg)),
        ],
      ),
    );
  }
}

class CustomerProfileCard extends StatelessWidget {
  final CustomersPalette palette;
  final bool isAr;
  final CustomerModel customer;
  final VoidCallback onChangeStatusPressed;

  const CustomerProfileCard({
    super.key,
    required this.palette,
    required this.isAr,
    required this.customer,
    required this.onChangeStatusPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(CustomersSpacing.xl),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(CustomersRadii.card),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.only(bottom: CustomersSpacing.md),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: palette.borderDefault, width: 1),
              ),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: CustomersSpacing.md,
              runSpacing: CustomersSpacing.md,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: CustomersSpacing.md,
                      children: [
                        Text(
                          isAr ? customer.nameAr : customer.nameEn,
                          style: CustomersTypography.heading(palette.onSurface),
                        ),
                        CustomerStatusBadge(
                          palette: palette,
                          isAr: isAr,
                          status: customer.status,
                        ),
                      ],
                    ),
                    const SizedBox(height: CustomersSpacing.xs),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        customer.code,
                        style: CustomersTypography.numeric(
                          palette.onSurfaceSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                _DangerActionButton(
                  palette: palette,
                  icon: Icons.gpp_maybe_outlined,
                  label: isAr ? 'تغيير الحالة' : 'Change Status',
                  onPressed: onChangeStatusPressed,
                ),
              ],
            ),
          ),
          const SizedBox(height: CustomersSpacing.lg),
          LayoutBuilder(
            builder: (context, constraints) {
              final isTwoCol = constraints.maxWidth >= 700;
              final summaryGrid = Wrap(
                spacing: CustomersSpacing.xl,
                runSpacing: CustomersSpacing.md,
                children: [
                  _ProfileMetric(
                    palette: palette,
                    label: isAr ? 'العملة الافتراضية' : 'Default Currency',
                    value: customer.defaultCurrency,
                  ),
                  _ProfileMetric(
                    palette: palette,
                    label: isAr ? 'أيام السداد' : 'Payment Days',
                    value: customer.paymentDays.toString(),
                  ),
                  _ProfileMetric(
                    palette: palette,
                    label: isAr ? 'تاريخ الإنشاء' : 'Created Date',
                    value: customer.createdDate,
                  ),
                  _ProfileMetric(
                    palette: palette,
                    label: isAr ? 'المعرّف (UUID)' : 'UUID',
                    value: customer.uuid,
                  ),
                ],
              );

              final addressesSection = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isAr ? 'العناوين المسجلة' : 'Registered Addresses',
                    style: CustomersTypography.label(palette.onSurface),
                  ),
                  const SizedBox(height: CustomersSpacing.sm),
                  for (final addr in customer.addresses)
                    Container(
                      padding: const EdgeInsets.all(CustomersSpacing.md),
                      decoration: BoxDecoration(
                        color: palette.subtle,
                        borderRadius: BorderRadius.circular(
                          CustomersRadii.card,
                        ),
                        border: Border.all(
                          color: palette.borderDefault,
                          width: 1,
                        ),
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: CustomersSpacing.sm,
                        runSpacing: CustomersSpacing.sm,
                        children: [
                          Text(
                            isAr ? addr.addressAr : addr.addressEn,
                            style: CustomersTypography.body(palette.onSurface),
                          ),
                          if (addr.isBillingDefault)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: CustomersSpacing.md,
                                vertical: CustomersSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: palette.info,
                                borderRadius: BorderRadius.circular(
                                  CustomersRadii.pill,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.verified_outlined,
                                    size: 14,
                                    color: palette.onInfo,
                                  ),
                                  const SizedBox(width: CustomersSpacing.xs),
                                  Text(
                                    isAr
                                        ? 'عنوان فوترة افتراضي'
                                        : 'Default Billing',
                                    style: CustomersTypography.label(
                                      palette.onInfo,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              );

              if (!isTwoCol) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    summaryGrid,
                    const SizedBox(height: CustomersSpacing.lg),
                    addressesSection,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: summaryGrid),
                  const SizedBox(width: CustomersSpacing.xl),
                  Expanded(child: addressesSection),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProfileMetric extends StatelessWidget {
  final CustomersPalette palette;
  final String label;
  final String value;

  const _ProfileMetric({
    required this.palette,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: CustomersTypography.caption(palette.onSurfaceSecondary),
          ),
          const SizedBox(height: CustomersSpacing.xs),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              value,
              style: CustomersTypography.numeric(palette.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

class CreateCustomerSlideOverDrawer extends StatefulWidget {
  final CustomersPalette palette;
  final bool isAr;
  final String nextSuggestedCode;
  final VoidCallback onClose;
  final ValueChanged<CustomerModel> onSave;

  const CreateCustomerSlideOverDrawer({
    super.key,
    required this.palette,
    required this.isAr,
    required this.nextSuggestedCode,
    required this.onClose,
    required this.onSave,
  });

  @override
  State<CreateCustomerSlideOverDrawer> createState() =>
      _CreateCustomerSlideOverDrawerState();
}

class _CreateCustomerSlideOverDrawerState
    extends State<CreateCustomerSlideOverDrawer> {
  late final TextEditingController _codeController;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _paymentDaysController = TextEditingController(
    text: '30',
  );
  final TextEditingController _addressController = TextEditingController();
  String _currency = 'YER';
  bool _isBillingDefault = true;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(text: widget.nextSuggestedCode);
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _paymentDaysController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _submit() {
    final code = _codeController.text.trim().isEmpty
        ? widget.nextSuggestedCode
        : _codeController.text.trim();
    final name = _nameController.text.trim().isEmpty
        ? (widget.isAr ? 'عميل جديد' : 'New Customer')
        : _nameController.text.trim();
    final days = int.tryParse(_paymentDaysController.text.trim()) ?? 30;
    final addressText = _addressController.text.trim().isEmpty
        ? (widget.isAr ? 'صنعاء — المقر الرئيسي' : 'Sanaa — HQ')
        : _addressController.text.trim();

    widget.onSave(
      CustomerModel(
        uuid: 'new-${DateTime.now().millisecondsSinceEpoch % 10000}',
        code: code,
        nameAr: name,
        nameEn: name,
        defaultCurrency: _currency,
        paymentDays: days,
        status: CustomerStatus.active,
        createdDate: '2026-12-10',
        addresses: [
          CustomerAddressModel(
            id: 'addr-new',
            addressAr: addressText,
            addressEn: addressText,
            isBillingDefault: _isBillingDefault,
          ),
        ],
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
              padding: const EdgeInsets.all(CustomersSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.only(bottom: CustomersSpacing.md),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: p.borderDefault, width: 1),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          widget.isAr ? 'إنشاء عميل جديد' : 'Create Customer',
                          style: CustomersTypography.heading(p.onSurface),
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
                  const SizedBox(height: CustomersSpacing.lg),
                  _DrawerInputField(
                    palette: p,
                    label: widget.isAr ? 'رمز العميل' : 'Customer Code',
                    controller: _codeController,
                    isLtrNumeric: true,
                  ),
                  const SizedBox(height: CustomersSpacing.md),
                  _DrawerInputField(
                    palette: p,
                    label: widget.isAr ? 'الاسم' : 'Name',
                    controller: _nameController,
                    hint: widget.isAr
                        ? 'أدخل الاسم التجاري الكامل للعميل'
                        : 'Enter full commercial customer name',
                  ),
                  const SizedBox(height: CustomersSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.isAr
                                  ? 'العملة الافتراضية'
                                  : 'Default Currency',
                              style: CustomersTypography.label(p.onSurface),
                            ),
                            const SizedBox(height: CustomersSpacing.xs),
                            Container(
                              height: 38,
                              padding: const EdgeInsets.symmetric(
                                horizontal: CustomersSpacing.md,
                              ),
                              decoration: BoxDecoration(
                                color: p.surface,
                                borderRadius: BorderRadius.circular(
                                  CustomersRadii.control,
                                ),
                                border: Border.all(
                                  color: p.borderControl,
                                  width: 1,
                                ),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _currency,
                                  isExpanded: true,
                                  dropdownColor: p.surface,
                                  style: CustomersTypography.numeric(
                                    p.onSurface,
                                  ),
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'YER',
                                      child: Text('YER'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'SAR',
                                      child: Text('SAR'),
                                    ),
                                  ],
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _currency = val);
                                    }
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: CustomersSpacing.md),
                      Expanded(
                        child: _DrawerInputField(
                          palette: p,
                          label: widget.isAr ? 'أيام السداد' : 'Payment Days',
                          controller: _paymentDaysController,
                          isLtrNumeric: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: CustomersSpacing.md),
                  _DrawerInputField(
                    palette: p,
                    label: widget.isAr ? 'العنوان' : 'Address',
                    controller: _addressController,
                    hint: widget.isAr
                        ? 'المدينة، الشارع، المبنى...'
                        : 'City, Street, Building...',
                    maxLines: 3,
                  ),
                  const SizedBox(height: CustomersSpacing.md),
                  InkWell(
                    onTap: () =>
                        setState(() => _isBillingDefault = !_isBillingDefault),
                    child: Row(
                      children: [
                        Checkbox(
                          value: _isBillingDefault,
                          activeColor: p.primary,
                          onChanged: (v) =>
                              setState(() => _isBillingDefault = v ?? true),
                        ),
                        Text(
                          widget.isAr
                              ? 'عنوان فوترة افتراضي'
                              : 'Default Billing Address',
                          style: CustomersTypography.body(p.onSurface),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(CustomersSpacing.xl),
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
                const SizedBox(width: CustomersSpacing.md),
                _PrimaryButton(
                  palette: p,
                  icon: Icons.save_outlined,
                  label: widget.isAr ? 'حفظ العميل' : 'Save Customer',
                  onPressed: _submit,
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
  final CustomersPalette palette;
  final String label;
  final TextEditingController controller;
  final String? hint;
  final bool isLtrNumeric;
  final int maxLines;

  const _DrawerInputField({
    required this.palette,
    required this.label,
    required this.controller,
    this.hint,
    this.isLtrNumeric = false,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      controller: controller,
      maxLines: maxLines,
      style: isLtrNumeric
          ? CustomersTypography.numeric(palette.onSurface)
          : CustomersTypography.body(palette.onSurface),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: palette.surface,
        hintText: hint,
        hintStyle: CustomersTypography.body(palette.onSurfaceSecondary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: CustomersSpacing.md,
          vertical: CustomersSpacing.sm,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CustomersRadii.control),
          borderSide: BorderSide(color: palette.borderControl, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CustomersRadii.control),
          borderSide: BorderSide(color: palette.focusRing, width: 2),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: CustomersTypography.label(palette.onSurface)),
        const SizedBox(height: CustomersSpacing.xs),
        isLtrNumeric
            ? Directionality(textDirection: TextDirection.ltr, child: field)
            : field,
      ],
    );
  }
}

class StatusChangeConfirmModal extends StatelessWidget {
  final CustomersPalette palette;
  final bool isAr;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  const StatusChangeConfirmModal({
    super.key,
    required this.palette,
    required this.isAr,
    required this.onCancel,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: palette.backdrop,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(CustomersSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Container(
            padding: const EdgeInsets.all(CustomersSpacing.xl),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(CustomersRadii.card),
              border: Border.all(color: palette.borderDefault, width: 1),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: palette.danger,
                        borderRadius: BorderRadius.circular(
                          CustomersRadii.card,
                        ),
                      ),
                      child: Icon(
                        Icons.warning_amber_rounded,
                        size: 20,
                        color: palette.onDanger,
                      ),
                    ),
                    const SizedBox(width: CustomersSpacing.md),
                    Expanded(
                      child: Text(
                        isAr
                            ? 'تأكيد تغيير حالة العميل'
                            : 'Confirm Status Change',
                        style: CustomersTypography.heading(palette.onSurface),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: CustomersSpacing.lg),
                Text(
                  isAr
                      ? 'تحذير: تحويل حالة العميل إلى «موقوف» أو «محظور» سيمنع إنشاء عروض أسعار أو أوامر بيع جديدة لهذا العميل.'
                      : 'Warning: Setting status to Suspended or Blocked will prevent creating new quotations or sales orders for this customer.',
                  style: CustomersTypography.body(palette.onSurfaceSecondary),
                ),
                const SizedBox(height: CustomersSpacing.xl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _SecondaryButton(
                      palette: palette,
                      label: isAr ? 'إلغاء' : 'Cancel',
                      onPressed: onCancel,
                    ),
                    const SizedBox(width: CustomersSpacing.md),
                    _DangerActionButton(
                      palette: palette,
                      label: isAr ? 'تأكيد تغيير الحالة' : 'Confirm Change',
                      onPressed: onConfirm,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatefulWidget {
  final CustomersPalette palette;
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
              horizontal: CustomersSpacing.lg,
              vertical: CustomersSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: p.primary,
              borderRadius: BorderRadius.circular(CustomersRadii.control),
              border: Border.all(
                color: _focused ? p.focusRing : p.primary,
                width: _focused ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(widget.icon, size: 18, color: p.onPrimary),
                const SizedBox(width: CustomersSpacing.sm),
                Text(
                  widget.label,
                  style: CustomersTypography.label(p.onPrimary),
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
  final CustomersPalette palette;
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
            horizontal: CustomersSpacing.lg,
            vertical: CustomersSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: _hovered ? p.subtle : p.surface,
            borderRadius: BorderRadius.circular(CustomersRadii.control),
            border: Border.all(color: p.borderControl, width: 1),
          ),
          child: Text(
            widget.label,
            style: CustomersTypography.label(p.onSurface),
          ),
        ),
      ),
    );
  }
}

class _DangerActionButton extends StatefulWidget {
  final CustomersPalette palette;
  final IconData? icon;
  final String label;
  final VoidCallback onPressed;

  const _DangerActionButton({
    required this.palette,
    this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  State<_DangerActionButton> createState() => _DangerActionButtonState();
}

class _DangerActionButtonState extends State<_DangerActionButton> {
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
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 120),
          opacity: _hovered ? 0.9 : 1.0,
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(
              horizontal: CustomersSpacing.lg,
              vertical: CustomersSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: p.danger,
              borderRadius: BorderRadius.circular(CustomersRadii.control),
              border: Border.all(color: p.onDanger, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: 18, color: p.onDanger),
                  const SizedBox(width: CustomersSpacing.sm),
                ],
                Text(
                  widget.label,
                  style: CustomersTypography.label(p.onDanger),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
