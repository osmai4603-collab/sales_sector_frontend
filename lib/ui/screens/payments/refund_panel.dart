import 'package:flutter/material.dart';
import '../../../core/themes/design_tokens.dart';
import '../../../core/widgets/sales_action_button.dart';
import '../../../core/widgets/sales_monetary_field.dart';
import '../../../core/widgets/sales_numeric_text.dart';
import '../../../core/utils/currency_places.dart';
import '../../../core/utils/decimal_money.dart';

typedef RefundSubmitHandler =
    Future<String?> Function(DecimalMoney amount, String reason);

class RefundPanel extends StatefulWidget {
  const RefundPanel({
    super.key,
    required this.paymentReference,
    required this.customerName,
    required this.refundableBalance,
    required this.currency,
    required this.onSubmit,
    this.onDirtyChanged,
    this.enabled = true,
    this.isArabic = false,
  });

  final String paymentReference;
  final String customerName;
  final DecimalMoney refundableBalance;
  final String currency;
  final RefundSubmitHandler onSubmit;
  final ValueChanged<bool>? onDirtyChanged;
  final bool enabled;
  final bool isArabic;

  @override
  State<RefundPanel> createState() => _RefundPanelState();
}

class _RefundPanelState extends State<RefundPanel> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _reasonController = TextEditingController();
  bool _isSubmitting = false;
  String? _feedback;

  @override
  void dispose() {
    _amountController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  String? _validateAmount(String? value) {
    DecimalMoney amount;
    try {
      amount = DecimalMoney.parse(
        value ?? '',
        places: CurrencyPlaces.placesFor(widget.currency),
      );
    } catch (_) {
      return widget.isArabic
          ? 'أدخل مبلغًا أكبر من صفر.'
          : 'Enter an amount greater than zero.';
    }
    if (amount.isNegative || amount.isZero) {
      return widget.isArabic
          ? 'أدخل مبلغًا أكبر من صفر.'
          : 'Enter an amount greater than zero.';
    }
    if (!(amount < widget.refundableBalance) &&
        amount != widget.refundableBalance) {
      return widget.isArabic
          ? 'لا يمكن أن يتجاوز الاسترداد الرصيد المتاح.'
          : 'Refund cannot exceed the refundable balance.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!widget.enabled ||
        _isSubmitting ||
        !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final amount = DecimalMoney.parse(
      _amountController.text,
      places: CurrencyPlaces.placesFor(widget.currency),
    );
    final reason = _reasonController.text.trim();
    setState(() {
      _isSubmitting = true;
      _feedback = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;
    final error = await widget.onSubmit(amount, reason);
    if (!mounted) return;
    setState(() {
      if (error == null) {
        _amountController.clear();
        _reasonController.clear();
        _feedback = widget.isArabic
            ? 'تم تسجيل الاسترداد بنجاح.'
            : 'Refund recorded successfully.';
      } else {
        _feedback = error;
      }
      _isSubmitting = false;
    });
    if (error == null) widget.onDirtyChanged?.call(false);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = widget.isArabic;
    final canEdit = widget.enabled && !_isSubmitting;

    return Container(
      padding: EdgeInsets.all(tokens.spacing.medium),
      decoration: BoxDecoration(
        color: tokens.colors.bgSurface,
        border: Border.all(color: tokens.colors.borderDefault),
        borderRadius: tokens.radii.controlRadius,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isArabic ? 'إصدار استرداد' : 'Issue refund',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: tokens.spacing.small),
            Wrap(
              spacing: tokens.spacing.small,
              runSpacing: tokens.spacing.extraSmall,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(isArabic ? 'الدفعة المحددة:' : 'Selected payment:'),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    widget.paymentReference,
                    style: tokens.numericStyle.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text('· ${widget.customerName}'),
              ],
            ),
            SizedBox(height: tokens.spacing.small),
            Row(
              children: [
                Text(
                  isArabic ? 'الرصيد القابل للاسترداد' : 'Refundable balance',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const Spacer(),
                SalesNumericText(
                  widget.refundableBalance.toPlainString(),
                  currency: widget.currency,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            SizedBox(height: tokens.spacing.medium),
            LayoutBuilder(
              builder: (context, constraints) {
                final amountField = SalesMonetaryField(
                  key: const ValueKey('refund-amount'),
                  controller: _amountController,
                  label: isArabic ? 'مبلغ الاسترداد' : 'Refund amount',
                  currency: widget.currency,
                  validator: _validateAmount,
                  enabled: canEdit,
                  isRequired: true,
                  onChanged: (_) => widget.onDirtyChanged?.call(true),
                );
                final reasonField = TextFormField(
                  key: const ValueKey('refund-reason'),
                  controller: _reasonController,
                  enabled: canEdit,
                  maxLength: 240,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => widget.onDirtyChanged?.call(true),
                  decoration: InputDecoration(
                    labelText: isArabic ? 'سبب الاسترداد' : 'Refund reason',
                  ),
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? (isArabic
                            ? 'أدخل سبب الاسترداد.'
                            : 'Enter a refund reason.')
                      : null,
                );
                if (constraints.maxWidth < 640) {
                  return Column(
                    children: [
                      amountField,
                      SizedBox(height: tokens.spacing.medium),
                      reasonField,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: amountField),
                    SizedBox(width: tokens.spacing.medium),
                    Expanded(child: reasonField),
                  ],
                );
              },
            ),
            SizedBox(height: tokens.spacing.medium),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SalesActionButton(
                key: const ValueKey('refund-submit'),
                label: isArabic ? 'تأكيد الاسترداد' : 'Issue refund',
                tone: SalesButtonTone.destructive,
                icon: Icons.currency_exchange_outlined,
                loading: _isSubmitting,
                onPressed: canEdit ? _submit : null,
                disabledReason: widget.enabled
                    ? null
                    : (isArabic
                          ? 'يتطلب هذا الإجراء صلاحية sales.modify.'
                          : 'This action requires the sales.modify permission.'),
              ),
            ),
            if (_feedback != null) ...[
              SizedBox(height: tokens.spacing.small),
              Text(
                _feedback!,
                key: const ValueKey('refund-feedback'),
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: tokens.colors.successFg),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
