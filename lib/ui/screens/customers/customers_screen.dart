import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/themes/design_tokens.dart';
import '../../../core/widgets/sales_widgets.dart';
import 'widgets/create_customer_drawer.dart';
import 'widgets/customer_profile_card.dart';

enum CustomerStatus { active, suspended, blocked }

enum CustomerStatusFilter { all, active, suspended, blocked }

@immutable
class CustomerAddress {
  const CustomerAddress({
    required this.id,
    required this.address,
    this.isBillingDefault = false,
    this.addressAr,
    this.addressEn,
  });

  final String id;
  final String address;
  final bool isBillingDefault;
  final String? addressAr;
  final String? addressEn;

  String localized(bool isArabic) =>
      (isArabic ? addressAr : addressEn) ?? address;
}

@immutable
class Customer {
  const Customer({
    required this.uuid,
    required this.code,
    required this.name,
    required this.currency,
    required this.paymentDays,
    required this.status,
    required this.createdDate,
    required this.addresses,
    this.nameAr,
    this.nameEn,
  });

  final String uuid;
  final String code;
  final String name;
  final String? nameAr;
  final String? nameEn;
  final String currency;
  final int paymentDays;
  final CustomerStatus status;
  final String createdDate;
  final List<CustomerAddress> addresses;

  bool get isBillingEligible =>
      addresses.any((address) => address.isBillingDefault);

  String localizedName(bool isArabic) =>
      (isArabic ? nameAr : nameEn) ?? name;

  Customer copyWith({CustomerStatus? status}) => Customer(
    uuid: uuid,
    code: code,
    name: name,
    nameAr: nameAr,
    nameEn: nameEn,
    currency: currency,
    paymentDays: paymentDays,
    status: status ?? this.status,
    createdDate: createdDate,
    addresses: addresses,
  );
}

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({
    super.key,
    this.initialCustomerId,
    this.customers = _sampleCustomers,
    this.canCreate = true,
  });

  /// UUID from `/customers/:id`. Matching is exact and case-insensitive.
  final String? initialCustomerId;
  final List<Customer> customers;
  final bool canCreate;

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final _searchController = TextEditingController();
  CustomerStatusFilter _statusFilter = CustomerStatusFilter.all;
  late List<Customer> _customers;
  String? _selectedCustomerId;
  bool _drawerOpen = false;

  @override
  void initState() {
    super.initState();
    _customers = List<Customer>.of(widget.customers);
    _selectedCustomerId = _findById(widget.initialCustomerId)?.uuid;
    if (widget.initialCustomerId == null && _customers.isNotEmpty) {
      _selectedCustomerId = _customers.first.uuid;
    } else if (_selectedCustomerId == null &&
        widget.initialCustomerId != null) {
      _searchController.text = widget.initialCustomerId!;
    }
  }

  @override
  void didUpdateWidget(covariant CustomersScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialCustomerId != widget.initialCustomerId) {
      _selectedCustomerId = _findById(widget.initialCustomerId)?.uuid;
      _searchController.text = widget.initialCustomerId ?? '';
    }
    if (!identical(oldWidget.customers, widget.customers)) {
      _customers = List<Customer>.of(widget.customers);
      if (_selectedCustomerId != null &&
          _findById(_selectedCustomerId) == null) {
        _selectedCustomerId = null;
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Customer? _findById(String? uuid) {
    if (uuid == null) return null;
    final normalizedId = uuid.trim().toLowerCase();
    for (final customer in _customers) {
      if (customer.uuid.toLowerCase() == normalizedId) return customer;
    }
    return null;
  }

  List<Customer> get _filteredCustomers {
    final query = _searchController.text.trim().toLowerCase();
    return _customers.where((customer) {
      final matchesStatus =
          _statusFilter == CustomerStatusFilter.all ||
          customer.status.name == _statusFilter.name;
      return matchesStatus &&
          (query.isEmpty || customer.uuid.toLowerCase().contains(query));
    }).toList();
  }

  Customer? get _selectedCustomer => _findById(_selectedCustomerId);

  void _selectCustomer(Customer customer) {
    setState(() => _selectedCustomerId = customer.uuid);
    context.go('/customers/${customer.uuid}');
  }

  Future<void> _changeStatus(Customer customer, CustomerStatus nextStatus) async {
    if (customer.status == nextStatus) return;
    if (nextStatus != CustomerStatus.active) {
      final isArabic = Localizations.localeOf(context).languageCode == 'ar';
      final confirmed = await SalesConfirmDialog.show(
        context,
        title: isArabic ? 'تأكيد تغيير حالة العميل' : 'Confirm customer status',
        message: isArabic
            ? 'سيؤدي تغيير الحالة إلى ${_statusLabel(nextStatus, true)} إلى منع إنشاء عروض أسعار أو أوامر بيع جديدة لهذا العميل.'
            : 'Changing the status to ${_statusLabel(nextStatus, false)} will prevent creating new quotations or sales orders for this customer.',
        confirmLabel: isArabic ? 'تأكيد التغيير' : 'Change status',
        cancelLabel: isArabic ? 'إبقاء الحالة' : 'Keep current status',
        tone: SalesStatusTone.warning,
      );
      if (!confirmed || !mounted) return;
    }
    setState(() {
      final index = _customers.indexWhere((item) => item.uuid == customer.uuid);
      if (index != -1) _customers[index] = customer.copyWith(status: nextStatus);
    });
  }

  void _addCustomer(Customer customer) {
    setState(() {
      _customers.insert(0, customer);
      _selectedCustomerId = customer.uuid;
      _drawerOpen = false;
    });
    context.go('/customers/${customer.uuid}');
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final filtered = _filteredCustomers;
    final selected = _selectedCustomer;

    return SafeArea(
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  tokens.spacing.medium,
                  tokens.spacing.medium,
                  tokens.spacing.medium,
                  tokens.spacing.small,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: SalesLayout.maxContentWidth,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          isArabic ? 'العملاء' : 'Customers',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                      if (widget.canCreate)
                        FilledButton.icon(
                          onPressed: () => setState(() => _drawerOpen = true),
                          icon: const Icon(Icons.person_add_alt_1_outlined),
                          label: Text(isArabic ? 'إنشاء عميل' : 'Create customer'),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: tokens.spacing.medium,
                  vertical: tokens.spacing.small,
                ),
                child: SalesNoticeBanner(
                  title: 'GAP-001',
                  tone: SalesStatusTone.info,
                  message: isArabic
                      ? 'البحث عن العملاء متاح باستخدام UUID فقط حتى إغلاق GAP-001؛ البحث بالاسم أو الرمز غير متاح.'
                      : 'Customer search currently supports UUID only until GAP-001 is resolved; search by name or customer code is unavailable.',
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  tokens.spacing.medium,
                  tokens.spacing.small,
                  tokens.spacing.medium,
                  tokens.spacing.medium,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 640;
                    return Wrap(
                      spacing: tokens.spacing.medium,
                      runSpacing: tokens.spacing.small,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SizedBox(
                          width: isNarrow ? constraints.maxWidth : 360,
                          child: TextField(
                            controller: _searchController,
                            textDirection: TextDirection.ltr,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              labelText: isArabic
                                  ? 'البحث باستخدام UUID'
                                  : 'Search by UUID',
                              hintText: 'xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: _searchController.text.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: isArabic
                                          ? 'مسح البحث'
                                          : 'Clear search',
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() {});
                                      },
                                      icon: const Icon(Icons.clear),
                                    ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: isNarrow ? constraints.maxWidth : 240,
                          child: DropdownButtonFormField<CustomerStatusFilter>(
                            initialValue: _statusFilter,
                            decoration: InputDecoration(
                              labelText: isArabic ? 'الحالة' : 'Status',
                            ),
                            items: [
                              for (final status in CustomerStatusFilter.values)
                                DropdownMenuItem(
                                  value: status,
                                  child: Text(_filterLabel(status, isArabic)),
                                ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _statusFilter = value);
                              }
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 850) {
                      return ListView(
                        padding: EdgeInsets.fromLTRB(
                          tokens.spacing.medium,
                          0,
                          tokens.spacing.medium,
                          tokens.spacing.medium,
                        ),
                        children: [
                          SizedBox(
                            height: filtered.isEmpty
                                ? 96
                                : (filtered.length * 104)
                                      .clamp(104, 416)
                                      .toDouble(),
                            child: _CustomerList(
                              customers: filtered,
                              selectedCustomerId: _selectedCustomerId,
                              isArabic: isArabic,
                              onSelected: _selectCustomer,
                            ),
                          ),
                          SizedBox(height: tokens.spacing.medium),
                          if (selected != null)
                            CustomerProfileCard(
                              customer: selected,
                              isArabic: isArabic,
                              onStatusSelected: (status) =>
                                  _changeStatus(selected, status),
                            )
                          else
                          _NoCustomerSelected(
                            isArabic: isArabic,
                            hasUnknownCustomerId:
                                widget.initialCustomerId != null &&
                                selected == null,
                          ),
                        ],
                      );
                    }
                    return Padding(
                      padding: EdgeInsets.fromLTRB(
                        tokens.spacing.medium,
                        0,
                        tokens.spacing.medium,
                        tokens.spacing.medium,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: 340,
                            child: _CustomerList(
                              customers: filtered,
                              selectedCustomerId: _selectedCustomerId,
                              isArabic: isArabic,
                              onSelected: _selectCustomer,
                            ),
                          ),
                          SizedBox(width: tokens.spacing.medium),
                          Expanded(
                            child: selected == null
                                ? _NoCustomerSelected(
                                    isArabic: isArabic,
                                    hasUnknownCustomerId:
                                        widget.initialCustomerId != null,
                                  )
                                : SingleChildScrollView(
                                    child: CustomerProfileCard(
                                      customer: selected,
                                      isArabic: isArabic,
                                      onStatusSelected: (status) =>
                                          _changeStatus(selected, status),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          if (_drawerOpen) ...[
            Positioned.fill(
              child: GestureDetector(
                onTap: () {},
                child: ColoredBox(color: Colors.black.withValues(alpha: 0.35)),
              ),
            ),
            PositionedDirectional(
              top: 0,
              bottom: 0,
              end: 0,
              child: CreateCustomerDrawer(
                nextSuggestedCode:
                    'CUST-${1043 + (_customers.length - widget.customers.length)}',
                isArabic: isArabic,
                onClose: () => setState(() => _drawerOpen = false),
                onSave: _addCustomer,
              ),
            ),
          ],
        ],
      ),
    );
  }

}

class _CustomerList extends StatelessWidget {
  const _CustomerList({
    required this.customers,
    required this.selectedCustomerId,
    required this.isArabic,
    required this.onSelected,
  });

  final List<Customer> customers;
  final String? selectedCustomerId;
  final bool isArabic;
  final ValueChanged<Customer> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    if (customers.isEmpty) {
      return Card(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(tokens.spacing.large),
            child: Text(isArabic ? 'لا توجد نتائج مطابقة' : 'No matching customers'),
          ),
        ),
      );
    }
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListView.separated(
        itemCount: customers.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final customer = customers[index];
          final selected = customer.uuid == selectedCustomerId;
          return ListTile(
            selected: selected,
            selectedTileColor: tokens.colors.bgSubtle,
            title: Text(
              customer.localizedName(isArabic),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(customer.uuid, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(height: 4),
                _CustomerStatusBadge(status: customer.status, isArabic: isArabic),
              ],
            ),
            onTap: () => onSelected(customer),
          );
        },
      ),
    );
  }
}

class _NoCustomerSelected extends StatelessWidget {
  const _NoCustomerSelected({
    required this.isArabic,
    required this.hasUnknownCustomerId,
  });

  final bool isArabic;
  final bool hasUnknownCustomerId;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(SalesThemeTokens.of(context).spacing.large),
          child: Text(
            hasUnknownCustomerId
                ? (isArabic
                      ? 'لم يتم العثور على عميل بهذا UUID.'
                      : 'No customer was found for this UUID.')
                : (isArabic
                      ? 'اختر عميلاً لعرض ملفه.'
                      : 'Select a customer to view their profile.'),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _CustomerStatusBadge extends StatelessWidget {
  const _CustomerStatusBadge({required this.status, required this.isArabic});

  final CustomerStatus status;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final tone = switch (status) {
      CustomerStatus.active => SalesStatusTone.success,
      CustomerStatus.suspended => SalesStatusTone.warning,
      CustomerStatus.blocked => SalesStatusTone.danger,
    };
    final foreground = tokens.statusForeground(tone);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          switch (status) {
            CustomerStatus.active => Icons.check_circle_outline,
            CustomerStatus.suspended => Icons.pause_circle_outline,
            CustomerStatus.blocked => Icons.block,
          },
          size: 15,
          color: foreground,
        ),
        SizedBox(width: tokens.spacing.extraSmall),
        Text(
          _statusLabel(status, isArabic),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: foreground,
          ),
        ),
      ],
    );
  }
}

String _statusLabel(CustomerStatus status, bool isArabic) => switch (status) {
  CustomerStatus.active => isArabic ? 'نشط' : 'Active',
  CustomerStatus.suspended => isArabic ? 'موقوف' : 'Suspended',
  CustomerStatus.blocked => isArabic ? 'محظور' : 'Blocked',
};

String _filterLabel(CustomerStatusFilter filter, bool isArabic) =>
    switch (filter) {
      CustomerStatusFilter.all => isArabic ? 'الكل' : 'All statuses',
      CustomerStatusFilter.active => _statusLabel(CustomerStatus.active, isArabic),
      CustomerStatusFilter.suspended =>
        _statusLabel(CustomerStatus.suspended, isArabic),
      CustomerStatusFilter.blocked =>
        _statusLabel(CustomerStatus.blocked, isArabic),
    };

const _sampleCustomers = <Customer>[
  Customer(
    uuid: 'c9a1f482-8e1b-4d21-9c20-000000001042',
    code: 'CUST-1042',
    name: 'Al-Nukhba Trading & Contracting Co.',
    currency: 'YER',
    paymentDays: 30,
    status: CustomerStatus.active,
    createdDate: '2026-08-14',
    nameAr: 'شركة النخبة للتجارة والمقاولات',
    nameEn: 'Al-Nukhba Trading & Contracting Co.',
    addresses: [
      CustomerAddress(
        id: 'addr-1042',
        address: 'Sanaa — South 60th St, Al-Nukhba Commercial Bldg',
        addressAr: 'صنعاء — شارع الستين الجنوبي، مبنى النخبة التجاري',
        addressEn: 'Sanaa — South 60th St, Al-Nukhba Commercial Bldg',
        isBillingDefault: true,
      ),
    ],
  ),
  Customer(
    uuid: 'b4d891c3-7a02-4be6-9201-000000001041',
    code: 'CUST-1041',
    name: 'Al-Ufuq Industrial Supplies Est.',
    currency: 'SAR',
    paymentDays: 45,
    status: CustomerStatus.suspended,
    createdDate: '2026-07-22',
    nameAr: 'مؤسسة الأفق للتوريدات الصناعية',
    nameEn: 'Al-Ufuq Industrial Supplies Est.',
    addresses: [
      CustomerAddress(
        id: 'addr-1041',
        address: 'Aden — Free Zone, Block 4',
        addressAr: 'عدن — المنطقة الحرة، بلوك 4',
        addressEn: 'Aden — Free Zone, Block 4',
        isBillingDefault: true,
      ),
    ],
  ),
  Customer(
    uuid: 'e7f210a4-5c39-4a72-b51d-000000001038',
    code: 'CUST-1038',
    name: 'Al-Sahel General Contracting Co.',
    currency: 'YER',
    paymentDays: 15,
    status: CustomerStatus.blocked,
    createdDate: '2026-06-09',
    nameAr: 'شركة الساحل للمقاولات العامة',
    nameEn: 'Al-Sahel General Contracting Co.',
    addresses: [
      CustomerAddress(
        id: 'addr-1038',
        address: 'Hodeidah — Main Port Street',
        addressAr: 'الحديدة — شارع الميناء الرئيسي',
        addressEn: 'Hodeidah — Main Port Street',
        isBillingDefault: true,
      ),
    ],
  ),
];
