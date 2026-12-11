import 'package:flutter/material.dart';

import '../themes/design_tokens.dart';

/// Renders a financial amount or quantity using `type.numeric`.
///
/// The value is always laid out left-to-right with tabular figures so decimals
/// align across table rows (`NFR-003`), even inside an Arabic RTL interface.
class SalesNumericText extends StatelessWidget {
  const SalesNumericText(
    this.value, {
    super.key,
    this.currency,
    this.style,
    this.textAlign = TextAlign.left,
    this.maxLines,
    this.overflow,
  });

  final String value;
  final String? currency;
  final TextStyle? style;
  final TextAlign textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final effectiveStyle = tokens.numericStyle
        .merge(style)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    final text = currency == null || currency!.isEmpty
        ? value
        : '$value $currency';

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text(
        text,
        style: effectiveStyle,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
      ),
    );
  }
}
