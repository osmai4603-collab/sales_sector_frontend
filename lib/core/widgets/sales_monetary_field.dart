import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../themes/design_tokens.dart';
import '../utils/currency_places.dart';

/// Monetary decimal-string input (`UX-CMP-004`, `NFR-003`).
///
/// The field is always rendered left-to-right with tabular figures, accepts
/// only a plain decimal string (no grouping separators), and normalises
/// Arabic-Indic digits and separators to their Latin equivalents. Rounding is
/// never performed here: the value is forwarded to the API as entered.
class SalesMonetaryField extends StatelessWidget {
  const SalesMonetaryField({
    super.key,
    required this.controller,
    this.label,
    this.currency,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.validator,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.isRequired = false,
    this.decimalPlaces,
    this.allowNegative = false,
    this.currencyCode,
  });

  final TextEditingController controller;
  final String? label;
  final String? currency;
  final String? currencyCode;
  final String? helperText;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final bool isRequired;
  final int? decimalPlaces;
  final bool allowNegative;

  int get effectiveDecimalPlaces {
    if (decimalPlaces != null) return decimalPlaces!;
    final code = currencyCode ?? currency;
    return code == null ? 2 : CurrencyPlaces.placesFor(code);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);

    return TextFormField(
      controller: controller,
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.left,
      keyboardType: TextInputType.numberWithOptions(
        decimal: true,
        signed: allowNegative,
      ),
      textInputAction: TextInputAction.next,
      style: tokens.numericStyle,
      inputFormatters: [
        _DecimalTextInputFormatter(
          decimalPlaces: effectiveDecimalPlaces,
          allowNegative: allowNegative,
        ),
      ],
      validator: validator,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        errorText: errorText,
        suffixText: currency,
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        suffixStyle: tokens.numericStyle.copyWith(
          color: tokens.colors.textSecondary,
        ),
        helperStyle: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: tokens.colors.textSecondary),
        errorStyle: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: tokens.colors.dangerFg),
      ),
    );
  }
}

/// Restricts input to a decimal string with at most [decimalPlaces] places.
class _DecimalTextInputFormatter extends TextInputFormatter {
  const _DecimalTextInputFormatter({
    required this.decimalPlaces,
    required this.allowNegative,
  });

  final int decimalPlaces;
  final bool allowNegative;

  static final _arabicDigits = RegExp('[\u0660-\u0669]');
  static final _extendedArabicDigits = RegExp('[\u06F0-\u06F9]');
  static const _arabicDecimalSeparator = '\u066B';

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final normalized = _normalize(newValue.text);
    if (normalized.isEmpty) {
      return newValue.copyWith(text: normalized);
    }

    final sign = allowNegative ? '-?' : '';
    final pattern = decimalPlaces == 0
        ? RegExp('^$sign\\d*\$')
        : RegExp('^$sign\\d*(\\.\\d{0,$decimalPlaces})?\$');
    if (!pattern.hasMatch(normalized)) return oldValue;

    return newValue.copyWith(
      text: normalized,
      selection: TextSelection.collapsed(offset: normalized.length),
    );
  }

  String _normalize(String value) {
    var result = value.replaceAll(_arabicDecimalSeparator, '.');
    result = result.replaceAllMapped(_arabicDigits, (match) {
      final code = match.group(0)!.codeUnitAt(0) - 0x0660;
      return String.fromCharCode(0x30 + code);
    });
    result = result.replaceAllMapped(_extendedArabicDigits, (match) {
      final code = match.group(0)!.codeUnitAt(0) - 0x06F0;
      return String.fromCharCode(0x30 + code);
    });
    return result;
  }
}
