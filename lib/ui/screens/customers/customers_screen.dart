import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_api/sales_api.dart';

import '../../../application/core/application_core.dart';
import '../../../application/features/customers/customers_controller.dart';
import '../../../application/models/view_models.dart';
import '../../../core/di/injection.dart';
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

  String localizedName(bool isArabic) => (isArabic ? nameAr : nameEn) ?? name;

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
    this.canCreate = true,
    this.canChangeStatus = true,
    this.controller,
  });

  /// UUID from `/customers/:id`. Matching is exact and case-insensitive.
  final String? initialCustomerId;
  final bool canCreate;
  final bool canChangeStatus;
  final CustomersController? controller;

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final _searchController = TextEditingController();
  CustomerStatusFilter _statusFilter = CustomerStatusFilter.all;
  late final CustomersController _controller;
  late final bool _ownsController;
  List<Customer> _customers = const [];
  String? _selectedCustomerId;
  bool _drawerOpen = false;
  bool _commandInProgress = false;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? sl<CustomersController>();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadServerCustomers();
    });
  }

  @override
  void didUpdateWidget(covariant CustomersScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialCustomerId != widget.initialCustomerId) {
      _searchController.text = widget.initialCustomerId ?? '';
      _selectedCustomerId = null;
      if (widget.initialCustomerId != null) {
        _controller.get(widget.initialCustomerId!);
      }
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    if (_ownsController) _controller.close();
    super.dispose();
  }

  void _onSearchChanged() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() {});
      _loadFirstPage();
    });
  }

  void _loadFirstPage() {
    _controller.load(
      pageSize: 20,
      query: _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim(),
      status: _statusFilter == CustomerStatusFilter.all
          ? null
          : _apiStatus(_statusFilter),
    );
  }

  bool get _hasActiveCustomerFilters =>
      _searchController.text.trim().isNotEmpty ||
      _statusFilter != CustomerStatusFilter.all;

  void _resetCustomerFilters() {
    _searchDebounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.clear();
    _searchController.addListener(_onSearchChanged);
    setState(() => _statusFilter = CustomerStatusFilter.all);
    _loadFirstPage();
  }

  Future<void> _loadServerCustomers() async {
    await _controller.load(pageSize: 20);
    if (!mounted) return;
    if (widget.initialCustomerId != null) {
      await _controller.get(widget.initialCustomerId!);
    } else if (_controller.state is PagedSuccess<CustomerViewModel>) {
      final success = _controller.state as PagedSuccess<CustomerViewModel>;
      if (success.items.isNotEmpty) {
        setState(() => _selectedCustomerId = success.items.first.id);
        await _controller.get(success.items.first.id);
      }
    }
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
      final matchesQuery =
          query.isEmpty ||
          customer.code.toLowerCase().contains(query) ||
          customer.name.toLowerCase().contains(query);
      return matchesStatus && matchesQuery;
    }).toList();
  }

  Customer? get _selectedCustomer => _findById(_selectedCustomerId);

  Customer _mapCustomer(CustomerViewModel vm) {
    final status = CustomerStatus.values.firstWhere(
      (value) => value.name == vm.status.toLowerCase(),
      orElse: () => CustomerStatus.blocked,
    );
    final created = vm.createdAt?.toIso8601String().substring(0, 10) ?? '';
    return Customer(
      uuid: vm.id,
      code: vm.customerCode,
      name: vm.name,
      nameAr: vm.name,
      nameEn: vm.name,
      currency: vm.defaultCurrency,
      paymentDays: vm.paymentTermsDays,
      status: status,
      createdDate: created,
      addresses: vm.addresses
          .map(
            (address) => CustomerAddress(
              id: address.id ?? '',
              address: address.line1,
              addressAr: address.line1,
              addressEn: address.line1,
              isBillingDefault: address.isBillingDefault,
            ),
          )
          .toList(growable: false),
    );
  }

  String _formatApiError(ApiError error, bool isArabic) {
    final correlation = error.correlationId;
    if (correlation == null || correlation.isEmpty) return error.message;
    return isArabic
        ? '${error.message}\ncorrelation_id: $correlation'
        : '${error.message}\ncorrelation_id: $correlation';
  }

  String _apiStatus(CustomerStatusFilter filter) => switch (filter) {
    CustomerStatusFilter.active => 'Active',
    CustomerStatusFilter.suspended => 'Suspended',
    CustomerStatusFilter.blocked => 'Blocked',
    CustomerStatusFilter.all => '',
  };

  void _selectCustomer(Customer customer) {
    setState(() => _selectedCustomerId = customer.uuid);
    _controller.get(customer.uuid);
    context.go('/customers/${customer.uuid}');
  }

  Future<void> _changeStatus(
    Customer customer,
    CustomerStatus nextStatus,
  ) async {
    if (customer.status == nextStatus) return;
    if (_commandInProgress) return;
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
    setState(() => _commandInProgress = true);
    final apiStatus = switch (nextStatus) {
      CustomerStatus.active => 'Active',
      CustomerStatus.suspended => 'Suspended',
      CustomerStatus.blocked => 'Blocked',
    };
    await _controller.changeStatus(customer.uuid, apiStatus);
    if (!mounted) return;
    setState(() => _commandInProgress = false);
  }

  Future<void> _addCustomer(CreateCustomerInput input) async {
    if (_commandInProgress) return;
    setState(() => _commandInProgress = true);
    final result = await _controller.create(input);
    if (!mounted) return;
    setState(() => _commandInProgress = false);
    if (result is CommandSuccess<CustomerViewModel>) {
      setState(() {
        _drawerOpen = false;
        _selectedCustomerId = result.result.id;
      });
      context.go('/customers/${result.result.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CustomersController, PagedState<CustomerViewModel>>(
      bloc: _controller,
      builder: (context, pagedState) {
        final tokens = SalesThemeTokens.of(context);
        final isArabic = Localizations.localeOf(context).languageCode == 'ar';
        if (pagedState is PagedSuccess<CustomerViewModel>) {
          _customers = pagedState.items
              .map(_mapCustomer)
              .toList(growable: false);
        } else if (pagedState is PagedEmpty<CustomerViewModel>) {
          _customers = const [];
        } else if (pagedState is PagedFailure<CustomerViewModel> &&
            pagedState.previousData != null) {
          _customers = pagedState.previousData!.items
              .map(_mapCustomer)
              .toList(growable: false);
        }
        final detailState = _controller.detailState;
        if (detailState is AsyncSuccess<CustomerViewModel>) {
          final detail = _mapCustomer(detailState.data);
          final index = _customers.indexWhere(
            (item) => item.uuid == detail.uuid,
          );
          if (index >= 0) {
            _customers[index] = detail;
          } else {
            _customers = [detail, ..._customers];
          }
          _selectedCustomerId ??= detail.uuid;
          if (_selectedCustomerId == detail.uuid) {
            // Keep route/detail selection synchronized by using mapped detail.
          }
        }
        final filtered = _filteredCustomers;
        final selected =
            _selectedCustomer ??
            (detailState is AsyncSuccess<CustomerViewModel>
                ? _mapCustomer(detailState.data)
                : null);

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
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        runSpacing: tokens.spacing.small,
                        children: [
                          Text(
                            isArabic ? 'العملاء' : 'Customers',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          if (widget.canCreate)
                            FilledButton.icon(
                              onPressed: () =>
                                  setState(() => _drawerOpen = true),
                              icon: const Icon(Icons.person_add_alt_1_outlined),
                              label: Text(
                                isArabic ? 'إنشاء عميل' : 'Create customer',
                              ),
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
                    child:
                        pagedState is PagedLoadingFirstPage<CustomerViewModel>
                        ? const LinearProgressIndicator()
                        : pagedState is PagedFailure<CustomerViewModel>
                        ? SalesNoticeBanner(
                            title: isArabic
                                ? 'تعذر تحميل العملاء'
                                : 'Unable to load customers',
                            tone: SalesStatusTone.danger,
                            message: _formatApiError(
                              pagedState.error,
                              isArabic,
                            ),
                          )
                        : pagedState is PagedEmpty<CustomerViewModel>
                        ? SalesNoticeBanner(
                            key: ValueKey(
                              _hasActiveCustomerFilters
                                  ? 'customers-no-results'
                                  : 'customers-empty',
                            ),
                            title: _hasActiveCustomerFilters
                                ? (isArabic
                                      ? 'لا توجد نتائج مطابقة'
                                      : 'No matching customers')
                                : (isArabic
                                      ? 'لا يوجد عملاء'
                                      : 'No customers'),
                            tone: _hasActiveCustomerFilters
                                ? SalesStatusTone.warning
                                : SalesStatusTone.info,
                            message: _hasActiveCustomerFilters
                                ? (isArabic
                                      ? 'جرّب تغيير البحث أو عوامل التصفية.'
                                      : 'Try changing the search or filters.')
                                : (isArabic
                                      ? 'لا توجد سجلات عملاء متاحة.'
                                      : 'No customer records are available.'),
                            action: _hasActiveCustomerFilters
                                ? TextButton(
                                    key: const ValueKey(
                                      'customers-reset-filters',
                                    ),
                                    onPressed: _resetCustomerFilters,
                                    child: Text(
                                      isArabic
                                          ? 'إعادة تعيين عوامل التصفية'
                                          : 'Reset filters',
                                    ),
                                  )
                                : null,
                          )
                        : pagedState is PagedSuccess<CustomerViewModel> &&
                              pagedState.page * pagedState.pageSize <
                                  pagedState.total
                        ? Center(
                            child: TextButton(
                              onPressed: _controller.loadNextPage,
                              child: Text(
                                isArabic ? 'تحميل المزيد' : 'Load more',
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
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
                                      ? 'بحث بالاسم أو رمز العميل'
                                      : 'Search by name or customer code',
                                  hintText: isArabic
                                      ? 'الاسم أو رمز العميل'
                                      : 'Name or customer code',
                                  prefixIcon: const Icon(Icons.search),
                                  suffixIcon: _searchController.text.isEmpty
                                      ? null
                                      : IconButton(
                                          tooltip: isArabic
                                              ? 'مسح البحث'
                                              : 'Clear search',
                                          onPressed: _searchController.clear,
                                          icon: const Icon(Icons.clear),
                                        ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: isNarrow ? constraints.maxWidth : 240,
                              child:
                                  DropdownButtonFormField<CustomerStatusFilter>(
                                    initialValue: _statusFilter,
                                    decoration: InputDecoration(
                                      labelText: isArabic ? 'الحالة' : 'Status',
                                    ),
                                    items: [
                                      for (final status
                                          in CustomerStatusFilter.values)
                                        DropdownMenuItem(
                                          value: status,
                                          child: Text(
                                            _filterLabel(status, isArabic),
                                          ),
                                        ),
                                    ],
                                    onChanged: (value) {
                                      if (value != null) {
                                        setState(() => _statusFilter = value);
                                        _loadFirstPage();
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
                              _CustomerList(
                                customers: filtered,
                                selectedCustomerId: _selectedCustomerId,
                                isArabic: isArabic,
                                shrinkWrap: true,
                                onSelected: _selectCustomer,
                              ),
                              SizedBox(height: tokens.spacing.medium),
                              if (selected != null)
                                CustomerProfileCard(
                                  customer: selected,
                                  isArabic: isArabic,
                                  canChangeStatus: widget.canChangeStatus,
                                  onStatusSelected: (status) =>
                                      _changeStatus(selected, status),
                                )
                              else if (detailState
                                  is AsyncLoading<CustomerViewModel>)
                                Card(
                                  child: Padding(
                                    padding: EdgeInsets.all(
                                      tokens.spacing.largeMedium,
                                    ),
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  ),
                                )
                              else if (detailState
                                  is AsyncFailure<CustomerViewModel>)
                                Card(
                                  child: Padding(
                                    padding: EdgeInsets.all(
                                      tokens.spacing.medium,
                                    ),
                                    child: SalesNoticeBanner(
                                      title: isArabic
                                          ? 'تعذر تحميل تفاصيل العميل'
                                          : 'Unable to load customer details',
                                      tone: SalesStatusTone.danger,
                                      message: _formatApiError(
                                        detailState.error,
                                        isArabic,
                                      ),
                                    ),
                                  ),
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
                                child:
                                    detailState
                                        is AsyncLoading<CustomerViewModel>
                                    ? const Card(
                                        child: Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                      )
                                    : detailState
                                          is AsyncFailure<CustomerViewModel>
                                    ? Card(
                                        child: Padding(
                                          padding: EdgeInsets.all(
                                            tokens.spacing.medium,
                                          ),
                                          child: SalesNoticeBanner(
                                            title: isArabic
                                                ? 'تعذر تحميل تفاصيل العميل'
                                                : 'Unable to load customer details',
                                            tone: SalesStatusTone.danger,
                                            message: _formatApiError(
                                              detailState.error,
                                              isArabic,
                                            ),
                                          ),
                                        ),
                                      )
                                    : selected == null
                                    ? _NoCustomerSelected(
                                        isArabic: isArabic,
                                        hasUnknownCustomerId:
                                            widget.initialCustomerId != null,
                                      )
                                    : SingleChildScrollView(
                                        child: CustomerProfileCard(
                                          customer: selected,
                                          isArabic: isArabic,
                                          canChangeStatus:
                                              widget.canChangeStatus,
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
                    child: ColoredBox(
                      color: tokens.colors.textPrimary.withValues(alpha: 0.35),
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: 0,
                  bottom: 0,
                  end: 0,
                  child: CreateCustomerDrawer(
                    nextSuggestedCode: 'CUST-${1043 + _customers.length}',
                    isArabic: isArabic,
                    onClose: () => setState(() => _drawerOpen = false),
                    onSave: _addCustomer,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _CustomerList extends StatelessWidget {
  const _CustomerList({
    required this.customers,
    required this.selectedCustomerId,
    required this.isArabic,
    required this.onSelected,
    this.shrinkWrap = false,
  });

  final List<Customer> customers;
  final String? selectedCustomerId;
  final bool isArabic;
  final ValueChanged<Customer> onSelected;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    if (customers.isEmpty) {
      return Card(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(tokens.spacing.large),
            child: Text(
              isArabic ? 'لا توجد نتائج مطابقة' : 'No matching customers',
            ),
          ),
        ),
      );
    }
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListView.separated(
        shrinkWrap: shrinkWrap,
        physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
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
                  child: Text(
                    customer.uuid,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 4),
                _CustomerStatusBadge(
                  status: customer.status,
                  isArabic: isArabic,
                ),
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
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: foreground),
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
      CustomerStatusFilter.active => _statusLabel(
        CustomerStatus.active,
        isArabic,
      ),
      CustomerStatusFilter.suspended => _statusLabel(
        CustomerStatus.suspended,
        isArabic,
      ),
      CustomerStatusFilter.blocked => _statusLabel(
        CustomerStatus.blocked,
        isArabic,
      ),
    };
