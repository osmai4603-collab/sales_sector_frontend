import 'package:flutter/material.dart';
import 'package:sales_sector_frontend/application/models/view_models.dart';

import '../../../../core/themes/design_tokens.dart';
import '../../../../core/widgets/sales_widgets.dart';

class CreateCustomerDrawer extends StatefulWidget {
  const CreateCustomerDrawer({
    super.key,
    required this.nextSuggestedCode,
    required this.isArabic,
    required this.onClose,
    required this.onSave,
  });

  final String nextSuggestedCode;
  final bool isArabic;
  final VoidCallback onClose;
  final ValueChanged<CreateCustomerInput> onSave;

  @override
  State<CreateCustomerDrawer> createState() => _CreateCustomerDrawerState();
}

class _CreateCustomerDrawerState extends State<CreateCustomerDrawer> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeController;
  final _nameController = TextEditingController();
  final _paymentDaysController = TextEditingController(text: '30');
  final _addressController = TextEditingController();
  String _currency = 'YER';
  bool _isBillingDefault = true;
  bool _dirty = false;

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

  Future<bool> _confirmClose() async {
    if (!_dirty) return true;
    return SalesConfirmDialog.show(
      context,
      title: widget.isArabic ? 'تغييرات غير محفوظة' : 'Discard customer draft?',
      message: widget.isArabic
          ? 'سيتم فقدان بيانات العميل غير المحفوظة.'
          : 'The unsaved customer draft will be lost.',
      confirmLabel: widget.isArabic ? 'تجاهل المسودة' : 'Discard draft',
      cancelLabel: widget.isArabic ? 'متابعة التحرير' : 'Keep editing',
      tone: SalesStatusTone.warning,
    );
  }

  Future<void> _close() async {
    if (await _confirmClose() && mounted) widget.onClose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final name = _nameController.text.trim();
    final address = _addressController.text.trim();
    final paymentDays = int.parse(_paymentDaysController.text.trim());
    widget.onSave(
      CreateCustomerInput(
        customerRef: _codeController.text.trim(),
        customerCode: _codeController.text.trim(),
        name: name,
        defaultCurrency: _currency,
        paymentTermsDays: paymentDays,
        address: address.isEmpty
            ? null
            : CustomerAddressViewModel(
                addressType: 'billing',
                line1: address,
                city: '',
                countryCode: '',
                isBillingDefault: _isBillingDefault,
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final width = MediaQuery.sizeOf(context).width.clamp(0.0, 480.0);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Material(
        elevation: 8,
        color: tokens.colors.bgSurface,
        child: SizedBox(
          width: width,
          child: SafeArea(
            child: Form(
              key: _formKey,
              onChanged: () => _dirty = true,
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.all(tokens.spacing.medium),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.isArabic
                                ? 'إنشاء عميل جديد'
                                : 'Create customer',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        IconButton(
                          tooltip: widget.isArabic ? 'إغلاق' : 'Close',
                          onPressed: _close,
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.all(tokens.spacing.medium),
                      children: [
                        TextFormField(
                          controller: _codeController,
                          textDirection: TextDirection.ltr,
                          decoration: InputDecoration(
                            labelText: widget.isArabic
                                ? 'رمز العميل'
                                : 'Customer code',
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? (widget.isArabic
                                    ? 'الرمز مطلوب'
                                    : 'Customer code is required')
                              : null,
                        ),
                        SizedBox(height: tokens.spacing.medium),
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: widget.isArabic ? 'الاسم' : 'Name',
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? (widget.isArabic
                                    ? 'الاسم مطلوب'
                                    : 'Name is required')
                              : null,
                        ),
                        SizedBox(height: tokens.spacing.medium),
                        DropdownButtonFormField<String>(
                          initialValue: _currency,
                          decoration: InputDecoration(
                            labelText: widget.isArabic
                                ? 'العملة الافتراضية'
                                : 'Default currency',
                          ),
                          items: const [
                            DropdownMenuItem(value: 'YER', child: Text('YER')),
                            DropdownMenuItem(value: 'SAR', child: Text('SAR')),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _currency = value;
                                _dirty = true;
                              });
                            }
                          },
                        ),
                        SizedBox(height: tokens.spacing.medium),
                        TextFormField(
                          controller: _paymentDaysController,
                          keyboardType: TextInputType.number,
                          textDirection: TextDirection.ltr,
                          decoration: InputDecoration(
                            labelText: widget.isArabic
                                ? 'أيام السداد'
                                : 'Payment days',
                          ),
                          validator: (value) {
                            final days = int.tryParse(value?.trim() ?? '');
                            if (days == null || days < 0 || days > 3650) {
                              return widget.isArabic
                                  ? 'أدخل عدداً بين 0 و3650'
                                  : 'Enter a number between 0 and 3650';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: tokens.spacing.medium),
                        TextFormField(
                          controller: _addressController,
                          minLines: 2,
                          maxLines: 4,
                          decoration: InputDecoration(
                            labelText: widget.isArabic
                                ? 'عنوان الفوترة'
                                : 'Billing address',
                          ),
                          validator: (value) {
                            if (_isBillingDefault &&
                                (value == null || value.trim().isEmpty)) {
                              return widget.isArabic
                                  ? 'عنوان الفوترة الافتراضي مطلوب'
                                  : 'A default billing address is required';
                            }
                            return null;
                          },
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            widget.isArabic
                                ? 'العنوان الافتراضي للفوترة'
                                : 'Default billing address',
                          ),
                          value: _isBillingDefault,
                          onChanged: (value) => setState(() {
                            _isBillingDefault = value;
                            _dirty = true;
                          }),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: EdgeInsets.all(tokens.spacing.medium),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _close,
                            child: Text(widget.isArabic ? 'إلغاء' : 'Cancel'),
                          ),
                        ),
                        SizedBox(width: tokens.spacing.small),
                        Expanded(
                          child: FilledButton(
                            onPressed: _save,
                            child: Text(widget.isArabic ? 'حفظ' : 'Save'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
