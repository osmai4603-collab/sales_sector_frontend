import 'package:flutter/material.dart';

import 'design_tokens.dart';

export 'design_tokens.dart';

/// Contract for the Sales Sector design system.
///
/// Implementations build Material themes exclusively from the semantic tokens
/// in `docs/ux/design.md`. Both light and dark modes are first-class, and each
/// mode has a standard and a compact density variant.
abstract interface class SalesTheme {
  /// Light theme with standard density.
  ThemeData get light;

  /// Dark theme with standard density.
  ThemeData get dark;

  /// Light theme tuned for dense, high-volume tables.
  ThemeData get lightCompact;

  /// Dark theme tuned for dense, high-volume tables.
  ThemeData get darkCompact;

  /// Builds a theme for [brightness] using the requested [density].
  ThemeData themeFor({
    required Brightness brightness,
    SalesDensity density = SalesDensity.standard,
  });

  /// Semantic colour tokens for [brightness].
  SalesColors colorsFor(Brightness brightness);

  /// 4px spacing scale.
  SalesSpacing get spacing;

  /// Border radius scale (6px controls, 9999px pills).
  SalesBorderRadius get borderRadius;

  /// Fixed layout dimensions (sidebar, utility bar, breakpoints).
  SalesLayout get layout;
}
