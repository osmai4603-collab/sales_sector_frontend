import 'package:flutter/material.dart';
import 'package:sales_api/sales_api.dart';

import '../../../../application/models/models.dart';
import '../../../../core/themes/design_tokens.dart';
import '../../../../core/widgets/sales_widgets.dart';

class CreateProductDrawer extends StatefulWidget {
  const CreateProductDrawer({
    super.key,
    required this.onClose,
    this.uoms = const [],
    required this.onSubmit,
  });

  final VoidCallback onClose;
  final List<UnitOfMeasure> uoms;
  final Future<bool> Function(CreateProductInput input) onSubmit;

  @override
  State<CreateProductDrawer> createState() => _CreateProductDrawerState();
}

typedef CreateProductSlideOverDrawer = CreateProductDrawer;

class _CreateProductDrawerState extends State<CreateProductDrawer> {
  final _formKey = GlobalKey<FormState>();
  final _skuController = TextEditingController();
  final _itemRefController = TextEditingController();
  final _nameController = TextEditingController();
  final _baseUomController = TextEditingController();
  final _taxController = TextEditingController();
  String _itemType = ItemType.goods;
  bool _isSellable = true;
  bool _dirty = false;
  bool _submitting = false;

  @override
  void dispose() {
    _skuController.dispose();
    _itemRefController.dispose();
    _nameController.dispose();
    _baseUomController.dispose();
    _taxController.dispose();
    super.dispose();
  }

  Future<bool> _confirmClose() async {
    if (!_dirty) return true;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return SalesConfirmDialog.show(
      context,
      title: isArabic ? 'تجاهل المسودة؟' : 'Discard draft?',
      message: isArabic
          ? 'سيتم فقدان مسودة المنتج غير المحفوظة.'
          : 'The unsaved product draft will be lost.',
      confirmLabel: isArabic ? 'تجاهل' : 'Discard',
      cancelLabel: isArabic ? 'متابعة التحرير' : 'Keep editing',
    );
  }

  Future<void> _close() async {
    if (await _confirmClose()) widget.onClose();
  }

  Future<void> _save() async {
    if (_submitting || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _submitting = true);
    final success = await widget.onSubmit(
      CreateProductInput(
        sku: _skuController.text.trim(),
        itemRef: _itemRefController.text.trim(),
        name: _nameController.text.trim(),
        itemType: _itemType,
        baseUomId: _baseUomController.text.trim(),
        taxCode: _taxController.text.trim().isEmpty
            ? null
            : _taxController.text.trim(),
        isSellable: _isSellable,
      ),
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (success) {
      _dirty = false;
      widget.onClose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final drawerWidth = MediaQuery.sizeOf(context).width < 600
        ? MediaQuery.sizeOf(context).width
        : 420.0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _close();
      },
      child: Material(
        elevation: 8,
        color: tokens.colors.bgSurface,
        child: SizedBox(
          width: drawerWidth,
          child: SafeArea(
            child: Form(
              key: _formKey,
              onChanged: () => _dirty = true,
              child: ListView(
                padding: EdgeInsets.all(tokens.spacing.medium),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          isArabic ? 'إنشاء منتج' : 'Create product',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        onPressed: _close,
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  SalesNoticeBanner(
                    tone: SalesStatusTone.info,
                    title: 'GAP-002',
                    message: isArabic
                        ? 'معرف وحدة القياس الأساسي مطلوب وقد يختلف عن تعريفات UOM المتاحة.'
                        : 'A Base UOM ID is required and may differ from available UOM definitions.',
                  ),
                  SizedBox(height: tokens.spacing.small),
                  TextFormField(
                    controller: _skuController,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(labelText: 'SKU'),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? (isArabic ? 'مطلوب' : 'Required')
                        : null,
                  ),
                  SizedBox(height: tokens.spacing.small),
                  TextFormField(
                    controller: _itemRefController,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(labelText: 'ItemRef'),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? (isArabic
                              ? 'معرف الصنف مطلوب'
                              : 'ItemRef is required')
                        : null,
                  ),
                  SizedBox(height: tokens.spacing.small),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Name / الاسم',
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? (isArabic ? 'مطلوب' : 'Required')
                        : null,
                  ),
                  SizedBox(height: tokens.spacing.small),
                  DropdownButtonFormField<String>(
                    initialValue: _itemType,
                    decoration: InputDecoration(
                      labelText: isArabic ? 'نوع الصنف' : 'Item Type',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: ItemType.goods,
                        child: Text('GOODS'),
                      ),
                      DropdownMenuItem(
                        value: ItemType.service,
                        child: Text('SERVICE'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _itemType = value;
                          _dirty = true;
                        });
                      }
                    },
                  ),
                  SizedBox(height: tokens.spacing.small),
                  if (widget.uoms.isEmpty)
                    TextFormField(
                      controller: _baseUomController,
                      textDirection: TextDirection.ltr,
                      decoration: const InputDecoration(labelText: 'BaseUOMID'),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? (isArabic
                                ? 'معرف وحدة القياس مطلوب'
                                : 'BaseUOMID is required')
                          : null,
                    )
                  else
                    DropdownButtonFormField<String>(
                      initialValue: _baseUomController.text.isEmpty
                          ? null
                          : _baseUomController.text,
                      decoration: const InputDecoration(labelText: 'Base UOM'),
                      items: widget.uoms
                          .map(
                            (uom) => DropdownMenuItem(
                              value: uom.id,
                              child: Text('${uom.code} · ${uom.name}'),
                            ),
                          )
                          .toList(),
                      validator: (value) => value == null || value.isEmpty
                          ? (isArabic
                                ? 'معرف وحدة القياس مطلوب'
                                : 'BaseUOMID is required')
                          : null,
                      onChanged: (value) {
                        _baseUomController.text = value ?? '';
                        setState(() => _dirty = true);
                      },
                    ),
                  SizedBox(height: tokens.spacing.small),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(isArabic ? 'قابل للبيع' : 'IsSellable'),
                    value: _isSellable,
                    onChanged: (value) => setState(() {
                      _isSellable = value;
                      _dirty = true;
                    }),
                  ),
                  TextFormField(
                    controller: _taxController,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(labelText: 'TaxCode'),
                    validator: (value) {
                      if (_isSellable &&
                          (value == null || value.trim().isEmpty)) {
                        return isArabic
                            ? 'رمز الضريبة مطلوب للمنتجات القابلة للبيع'
                            : 'TaxCode is required when IsSellable is true';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: tokens.spacing.largeMedium),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _close,
                          child: Text(isArabic ? 'إلغاء' : 'Cancel'),
                        ),
                      ),
                      SizedBox(width: tokens.spacing.small),
                      Expanded(
                        child: FilledButton(
                          onPressed: _submitting ? null : _save,
                          child: _submitting
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(isArabic ? 'حفظ' : 'Save'),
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
    );
  }
}
