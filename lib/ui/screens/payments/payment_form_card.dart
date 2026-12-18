import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../application/core/application_core.dart';
import '../../../application/features/customers/customers_controller.dart';
import '../../../application/models/models.dart';
import '../../../core/themes/design_tokens.dart';
import '../../../core/widgets/sales_action_button.dart';
import '../../../core/widgets/sales_monetary_field.dart';
import '../../../core/utils/decimal_money.dart';
import '../../../core/utils/currency_places.dart';

enum PaymentType { payment, advance }

typedef PaymentSubmitHandler =
    Future<String?> Function(
      PaymentType type,
      CustomerViewModel customer,
      DecimalMoney amount,
      String idempotencyKey,
    );

class PaymentFormCard extends StatefulWidget {
  const PaymentFormCard({
    super.key,
    required this.onSubmit,
    required this.customersController,
    this.onDirtyChanged,
    this.enabled = true,
    this.isArabic = false,
  });

  final PaymentSubmitHandler onSubmit;
  final CustomersController? customersController;
  final ValueChanged<bool>? onDirtyChanged;
  final bool enabled;
  final bool isArabic;

  @override
  State<PaymentFormCard> createState() => _PaymentFormCardState();
}

class _PaymentFormCardState extends State<PaymentFormCard> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _idempotencyKeyController = TextEditingController();
  final _customerSearchController = TextEditingController();
  PaymentType _type = PaymentType.payment;
  CustomerViewModel? _customer;
  String _customerQuery = '';
  String? _idempotencyKey;
  bool _isSubmitting = false;
  String? _feedback;
  Timer? _searchDebounce;

  @override
  void dispose() {
    _amountController.dispose();
    _idempotencyKeyController.dispose();
    _customerSearchController.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  String _newIdempotencyKey() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0'));
    final value = hex.join();
    return '${value.substring(0, 8)}-${value.substring(8, 12)}-'
        '${value.substring(12, 16)}-${value.substring(16, 20)}-'
        '${value.substring(20)}';
  }

  Future<void> _submit() async {
    if (!widget.enabled ||
        _isSubmitting ||
        _customer == null ||
        !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final currency = _customer!.defaultCurrency.trim().toUpperCase();
    if (!_isCurrencyCode(currency)) {
      setState(() {
        _feedback = widget.isArabic
            ? 'العملة الافتراضية للعميل غير صالحة.'
            : 'The customer default currency is invalid.';
      });
      return;
    }
    final places = CurrencyPlaces.placesFor(currency);
    late final DecimalMoney amount;
    try {
      amount = DecimalMoney.parse(_amountController.text, places: places);
    } catch (_) {
      setState(() {
        _feedback = widget.isArabic
            ? 'أدخل مبلغًا صالحًا.'
            : 'Enter a valid amount.';
      });
      return;
    }
    final key = _newIdempotencyKey();
    setState(() {
      _isSubmitting = true;
      _idempotencyKey = key;
      _idempotencyKeyController.text = key;
      _feedback = null;
    });

    try {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      final error = await widget.onSubmit(_type, _customer!, amount, key);
      if (!mounted) return;
      setState(() {
        if (error == null) {
          _amountController.clear();
          _feedback = widget.isArabic
              ? 'تم تسجيل الدفعة بنجاح.'
              : 'Payment recorded successfully.';
        } else {
          _feedback = error;
        }
      });
      if (error == null) widget.onDirtyChanged?.call(false);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  String? _validateAmount(String? value) {
    final currency = _customer?.defaultCurrency;
    if (currency == null || currency.isEmpty) {
      return widget.isArabic
          ? 'اختر عميلًا أولاً.'
          : 'Select a customer first.';
    }
    if (!_isCurrencyCode(currency.trim().toUpperCase())) {
      return widget.isArabic
          ? 'العملة الافتراضية للعميل غير صالحة.'
          : 'The customer default currency is invalid.';
    }
    DecimalMoney amount;
    try {
      amount = DecimalMoney.parse(
        value ?? '',
        places: CurrencyPlaces.placesFor(currency),
      );
    } catch (_) {
      return widget.isArabic
          ? 'أدخل مبلغًا أكبر من صفر.'
          : 'Enter an amount greater than zero.';
    }
    if (!amount.isNegative && amount.isZero) {
      return widget.isArabic
          ? 'أدخل مبلغًا أكبر من صفر.'
          : 'Enter an amount greater than zero.';
    }
    if (amount.isNegative) {
      return widget.isArabic
          ? 'أدخل مبلغًا أكبر من صفر.'
          : 'Enter an amount greater than zero.';
    }
    return null;
  }

  bool _isCurrencyCode(String value) => RegExp(r'^[A-Z]{3}$').hasMatch(value);

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = widget.isArabic;
    final canEdit = widget.enabled && !_isSubmitting;
    final gap = tokens.spacing.medium;

    return _PaymentCardSurface(
      child: widget.customersController == null
          ? _customerUnavailable(isArabic)
          : BlocBuilder<CustomersController, PagedState<CustomerViewModel>>(
              bloc: widget.customersController,
              builder: (context, customerState) {
                final customers = switch (customerState) {
                  PagedSuccess<CustomerViewModel>(:final items) => items,
                  PagedLoadingNextPage<CustomerViewModel>(:final items) =>
                    items,
                  PagedRefreshing<CustomerViewModel>(:final items) => items,
                  PagedFailure<CustomerViewModel>(previousData: final previous)
                      when previous is PagedSuccess<CustomerViewModel> =>
                    previous.items,
                  _ => const <CustomerViewModel>[],
                };
                final visibleCustomers = customers
                    .where((customer) {
                      final query = _customerQuery.trim().toLowerCase();
                      return query.isEmpty ||
                          customer.name.toLowerCase().contains(query) ||
                          customer.customerCode.toLowerCase().contains(query) ||
                          customer.customerRef.toLowerCase().contains(query);
                    })
                    .toList(growable: false);
                CustomerViewModel? selected;
                for (final customer in customers) {
                  if (customer.id == _customer?.id) {
                    selected = customer;
                    break;
                  }
                }
                final loading =
                    customerState is PagedLoadingFirstPage<CustomerViewModel>;
                final error = customerState is PagedFailure<CustomerViewModel>;

                return Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        isArabic
                            ? 'تسجيل دفعة أو مقدمة'
                            : 'Record payment or advance',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      SizedBox(height: gap),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final stacked = constraints.maxWidth < 640;
                          final customerField = Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextField(
                                key: const ValueKey('payment-customer-search'),
                                controller: _customerSearchController,
                                enabled: canEdit && !loading && !error,
                                decoration: InputDecoration(
                                  labelText: isArabic
                                      ? 'ابحث عن عميل'
                                      : 'Search customers',
                                  prefixIcon: const Icon(Icons.search),
                                ),
                                onChanged: (value) {
                                  final query = value.trim().toLowerCase();
                                  setState(() {
                                    _customerQuery = value;
                                    if (_customer != null &&
                                        ![
                                          _customer!.name,
                                          _customer!.customerCode,
                                          _customer!.customerRef,
                                        ].any(
                                          (field) => field
                                              .toLowerCase()
                                              .contains(query),
                                        )) {
                                      _customer = null;
                                      _amountController.clear();
                                    }
                                  });
                                  _searchDebounce?.cancel();
                                  _searchDebounce = Timer(
                                    const Duration(milliseconds: 300),
                                    () => widget.customersController?.load(
                                      pageSize: 100,
                                      query: query.isEmpty
                                          ? null
                                          : value.trim(),
                                    ),
                                  );
                                },
                              ),
                              SizedBox(height: gap / 2),
                              DropdownButtonFormField<String>(
                                key: const ValueKey('payment-customer-select'),
                                initialValue:
                                    visibleCustomers.any(
                                      (customer) => customer.id == selected?.id,
                                    )
                                    ? selected!.id
                                    : null,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: isArabic ? 'العميل' : 'Customer',
                                  helperText: selected == null
                                      ? null
                                      : '${isArabic ? 'العملة' : 'Currency'}: ${selected.defaultCurrency}',
                                ),
                                items: visibleCustomers
                                    .map(
                                      (customer) => DropdownMenuItem(
                                        value: customer.id,
                                        child: Text(
                                          customer.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(growable: false),
                                onChanged: canEdit && !loading && !error
                                    ? (value) {
                                        if (value == null) return;
                                        setState(() {
                                          _customer = customers.firstWhere(
                                            (customer) => customer.id == value,
                                          );
                                          _amountController.clear();
                                        });
                                        widget.onDirtyChanged?.call(true);
                                      }
                                    : null,
                              ),
                              if (loading) ...[
                                SizedBox(height: gap / 2),
                                const LinearProgressIndicator(),
                                Text(
                                  isArabic
                                      ? 'جارٍ تحميل العملاء…'
                                      : 'Loading customers…',
                                ),
                              ] else if (error) ...[
                                SizedBox(height: gap / 2),
                                Text(
                                  isArabic
                                      ? 'تعذر تحميل العملاء.'
                                      : 'Unable to load customers.',
                                ),
                                TextButton(
                                  onPressed: canEdit
                                      ? () => widget.customersController!
                                            .refresh()
                                      : null,
                                  child: Text(
                                    isArabic ? 'إعادة المحاولة' : 'Retry',
                                  ),
                                ),
                              ] else if (customers.isEmpty) ...[
                                SizedBox(height: gap / 2),
                                Text(
                                  _customerQuery.trim().isEmpty
                                      ? (isArabic
                                            ? 'لا يوجد عملاء متاحون.'
                                            : 'No customers are available.')
                                      : (isArabic
                                            ? 'لا توجد نتائج مطابقة.'
                                            : 'No matching customers.'),
                                ),
                              ] else if (visibleCustomers.isEmpty) ...[
                                SizedBox(height: gap / 2),
                                Text(
                                  isArabic
                                      ? 'لا توجد نتائج مطابقة.'
                                      : 'No matching customers.',
                                ),
                              ],
                            ],
                          );
                          final typeField =
                              DropdownButtonFormField<PaymentType>(
                                key: const ValueKey('payment-type-select'),
                                initialValue: _type,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: isArabic
                                      ? 'نوع العملية'
                                      : 'Payment type',
                                ),
                                items: [
                                  DropdownMenuItem(
                                    value: PaymentType.payment,
                                    child: Text(isArabic ? 'دفعة' : 'Payment'),
                                  ),
                                  DropdownMenuItem(
                                    value: PaymentType.advance,
                                    child: Text(
                                      isArabic ? 'دفعة مقدمة' : 'Advance',
                                    ),
                                  ),
                                ],
                                onChanged: canEdit
                                    ? (value) {
                                        if (value != null) {
                                          setState(() => _type = value);
                                          widget.onDirtyChanged?.call(true);
                                        }
                                      }
                                    : null,
                              );
                          final amountField = SalesMonetaryField(
                            key: const ValueKey('payment-amount'),
                            controller: _amountController,
                            label: isArabic ? 'المبلغ' : 'Amount',
                            currency: _customer?.defaultCurrency ?? '',
                            validator: _validateAmount,
                            enabled: canEdit,
                            isRequired: true,
                            onChanged: (_) => widget.onDirtyChanged?.call(true),
                          );

                          if (stacked) {
                            return Column(
                              children: [
                                customerField,
                                SizedBox(height: gap),
                                typeField,
                                SizedBox(height: gap),
                                amountField,
                              ],
                            );
                          }
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: customerField),
                              SizedBox(width: gap),
                              Expanded(child: typeField),
                              SizedBox(width: gap),
                              Expanded(child: amountField),
                            ],
                          );
                        },
                      ),
                      SizedBox(height: gap),
                      if (_idempotencyKey != null) ...[
                        TextFormField(
                          key: const ValueKey('payment-idempotency-key'),
                          controller: _idempotencyKeyController,
                          readOnly: true,
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.left,
                          style: tokens.numericStyle,
                          decoration: InputDecoration(
                            labelText: 'idempotency_key',
                            helperText: isArabic
                                ? 'مفتاح محلي فريد لهذه المحاولة.'
                                : 'Unique local key for this payment attempt.',
                          ),
                        ),
                        SizedBox(height: gap),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              isArabic
                                  ? 'ينشأ مفتاح جديد لكل محاولة تسجيل.'
                                  : 'A fresh key is generated for each submission attempt.',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: tokens.colors.textSecondary,
                                  ),
                            ),
                          ),
                          SalesActionButton(
                            key: const ValueKey('payment-submit'),
                            label: _type == PaymentType.advance
                                ? (isArabic
                                      ? 'تسجيل المقدمة'
                                      : 'Record advance')
                                : (isArabic
                                      ? 'تسجيل الدفعة'
                                      : 'Record payment'),
                            icon: Icons.add_card_outlined,
                            loading: _isSubmitting,
                            onPressed: canEdit ? _submit : null,
                            disabledReason: widget.enabled
                                ? null
                                : (isArabic
                                      ? 'يتطلب هذا الإجراء صلاحية sales.payment.record.'
                                      : 'This action requires the sales.payment.record permission.'),
                          ),
                        ],
                      ),
                      if (_feedback != null) ...[
                        SizedBox(height: tokens.spacing.small),
                        Text(
                          _feedback!,
                          key: const ValueKey('payment-feedback'),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: tokens.colors.successFg),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _customerUnavailable(bool isArabic) => Padding(
    padding: const EdgeInsets.all(12),
    child: Text(
      isArabic ? 'تعذر فتح سجل العملاء.' : 'Customer records are unavailable.',
    ),
  );
}

class _PaymentCardSurface extends StatelessWidget {
  const _PaymentCardSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    return Container(
      padding: EdgeInsets.all(tokens.spacing.medium),
      decoration: BoxDecoration(
        color: tokens.colors.bgSurface,
        border: Border.all(color: tokens.colors.borderDefault),
        borderRadius: tokens.radii.controlRadius,
      ),
      child: child,
    );
  }
}
