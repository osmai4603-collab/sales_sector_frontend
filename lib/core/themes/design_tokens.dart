import 'package:flutter/material.dart';

/// Semantic status tones used by badges, banners and notices.
///
/// The design specification requires status colours to always be paired with an
/// icon and a text label, never used as a colour-only signal.
enum SalesStatusTone {
  neutral,
  info,
  success,
  warning,
  danger,
  pending,
  reconciliationRequired,
}

/// Layout density modes from `docs/ux/design.md`.
///
/// `standard` is the default for forms and workspaces; `compact` is intended
/// for high-volume financial tables on desktop breakpoints.
enum SalesDensity {
  standard,
  compact;

  /// Height of text fields and action buttons.
  double get controlHeight => this == SalesDensity.compact ? 32 : 40;

  /// Height of a populated table row.
  double get tableRowHeight => this == SalesDensity.compact ? 36 : 48;

  /// Height of the table header row.
  double get tableHeadingRowHeight => this == SalesDensity.compact ? 36 : 44;

  /// Cell padding inside financial data tables.
  EdgeInsetsGeometry get tableCellPadding => EdgeInsets.symmetric(
    horizontal: this == SalesDensity.compact ? 8 : 12,
    vertical: this == SalesDensity.compact ? 4 : 8,
  );

  /// Vertical padding used by inputs and buttons.
  double get controlVerticalPadding => this == SalesDensity.compact ? 4 : 8;
}

/// 4px spacing scale from the design specification.
@immutable
final class SalesSpacing {
  const SalesSpacing({
    this.extraSmall = 4,
    this.small = 8,
    this.smallMedium = 12,
    this.medium = 16,
    this.largeMedium = 24,
    this.large = 32,
    this.extraLarge = 48,
  });

  static const standard = SalesSpacing();

  final double extraSmall;
  final double small;
  final double smallMedium;
  final double medium;
  final double largeMedium;
  final double large;
  final double extraLarge;
}

/// Border radii from the design specification.
///
/// Cards, inputs and buttons use [medium] (6px); status pills use [pill].
@immutable
final class SalesBorderRadius {
  const SalesBorderRadius({
    this.small = 4,
    this.medium = 6,
    this.large = 12,
    this.extraLarge = 16,
    this.pill = 9999,
  });

  final double small;
  final double medium;
  final double large;
  final double extraLarge;
  final double pill;

  /// Radius mandated for interactive controls and surfaces.
  double get control => medium;

  BorderRadius get controlRadius => BorderRadius.circular(control);
  BorderRadius get pillRadius => BorderRadius.circular(pill);
}

/// Fixed layout dimensions from the responsive section of the specification.
@immutable
final class SalesLayout {
  const SalesLayout();

  static const double sidebarExpandedWidth = 250;
  static const double sidebarRailWidth = 64;
  static const double utilityBarHeight = 56;
  static const double maxContentWidth = 1440;
  static const double desktopBreakpoint = 1280;
  static const double narrowBreakpoint = 1024;
  static const double compactBreakpoint = 600;
}

/// Functional motion tokens (`150–200ms` ease-out).
///
/// The design specification forbids decorative animation. Always route
/// durations through [resolve] so `prefers-reduced-motion` collapses them to
/// instant state changes.
abstract final class SalesMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration standard = Duration(milliseconds: 200);
  static const Curve curve = Curves.easeOut;

  static Duration resolve(BuildContext context, Duration duration) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return reduceMotion ? Duration.zero : duration;
  }
}

/// Focus-visible treatment from `UX-CMP` interaction conventions.
abstract final class SalesFocus {
  static const double width = 2;
  static const double offset = 2;
}

/// Light and dark semantic colour tokens.
///
/// Values mirror the verified token table in `docs/ux/design.md`
/// (`UX-VAL-011`). Never use [borderDefault] as the sole border of an
/// interactive control; use [borderControl] instead (`WCAG 1.4.11`).
@immutable
final class SalesColors {
  const SalesColors({
    required this.bgCanvas,
    required this.bgSurface,
    required this.bgSubtle,
    required this.borderDefault,
    required this.borderControl,
    required this.textPrimary,
    required this.textSecondary,
    required this.actionPrimary,
    required this.onActionPrimary,
    required this.focusRing,
    required this.successBg,
    required this.successFg,
    required this.warningBg,
    required this.warningFg,
    required this.dangerBg,
    required this.dangerFg,
    required this.infoBg,
    required this.infoFg,
  });

  static const light = SalesColors(
    bgCanvas: Color(0xFFF6F8FA),
    bgSurface: Color(0xFFFFFFFF),
    bgSubtle: Color(0xFFEEF2F6),
    borderDefault: Color(0xFFD0D7DE),
    borderControl: Color(0xFF858E98),
    textPrimary: Color(0xFF1F2328),
    textSecondary: Color(0xFF57606A),
    actionPrimary: Color(0xFF0969DA),
    onActionPrimary: Color(0xFFFFFFFF),
    focusRing: Color(0xFF0550AE),
    successBg: Color(0xFFDAFBE1),
    successFg: Color(0xFF116329),
    warningBg: Color(0xFFFFF8C5),
    warningFg: Color(0xFF7D4E00),
    dangerBg: Color(0xFFFFEBE9),
    dangerFg: Color(0xFFA40E26),
    infoBg: Color(0xFFDDF4FF),
    infoFg: Color(0xFF0550AE),
  );

  static const dark = SalesColors(
    bgCanvas: Color(0xFF0D1117),
    bgSurface: Color(0xFF161B22),
    bgSubtle: Color(0xFF1F2630),
    borderDefault: Color(0xFF30363D),
    borderControl: Color(0xFF6E7681),
    textPrimary: Color(0xFFF0F6FC),
    textSecondary: Color(0xFF9198A1),
    actionPrimary: Color(0xFF4493F8),
    onActionPrimary: Color(0xFF0D1117),
    focusRing: Color(0xFF79C0FF),
    successBg: Color(0xFF122B1A),
    successFg: Color(0xFF56D364),
    warningBg: Color(0xFF2B210B),
    warningFg: Color(0xFFE3B341),
    dangerBg: Color(0xFF331418),
    dangerFg: Color(0xFFFF7B72),
    infoBg: Color(0xFF12263A),
    infoFg: Color(0xFF79C0FF),
  );

  final Color bgCanvas;
  final Color bgSurface;
  final Color bgSubtle;
  final Color borderDefault;
  final Color borderControl;
  final Color textPrimary;
  final Color textSecondary;
  final Color actionPrimary;
  final Color onActionPrimary;
  final Color focusRing;
  final Color successBg;
  final Color successFg;
  final Color warningBg;
  final Color warningFg;
  final Color dangerBg;
  final Color dangerFg;
  final Color infoBg;
  final Color infoFg;

  Color get neutralBg => bgSubtle;
  Color get neutralFg => textSecondary;

  Color statusBackground(SalesStatusTone tone) => switch (tone) {
    SalesStatusTone.neutral => neutralBg,
    SalesStatusTone.info => infoBg,
    SalesStatusTone.success => successBg,
    SalesStatusTone.warning => warningBg,
    SalesStatusTone.danger => dangerBg,
    SalesStatusTone.pending => warningBg,
    SalesStatusTone.reconciliationRequired => dangerBg,
  };

  Color statusForeground(SalesStatusTone tone) => switch (tone) {
    SalesStatusTone.neutral => neutralFg,
    SalesStatusTone.info => infoFg,
    SalesStatusTone.success => successFg,
    SalesStatusTone.warning => warningFg,
    SalesStatusTone.danger => dangerFg,
    SalesStatusTone.pending => warningFg,
    SalesStatusTone.reconciliationRequired => dangerFg,
  };

  static SalesColors lerp(SalesColors a, SalesColors b, double t) {
    if (identical(a, b) || t <= 0) return a;
    if (t >= 1) return b;
    Color mix(Color x, Color y) => Color.lerp(x, y, t)!;
    return SalesColors(
      bgCanvas: mix(a.bgCanvas, b.bgCanvas),
      bgSurface: mix(a.bgSurface, b.bgSurface),
      bgSubtle: mix(a.bgSubtle, b.bgSubtle),
      borderDefault: mix(a.borderDefault, b.borderDefault),
      borderControl: mix(a.borderControl, b.borderControl),
      textPrimary: mix(a.textPrimary, b.textPrimary),
      textSecondary: mix(a.textSecondary, b.textSecondary),
      actionPrimary: mix(a.actionPrimary, b.actionPrimary),
      onActionPrimary: mix(a.onActionPrimary, b.onActionPrimary),
      focusRing: mix(a.focusRing, b.focusRing),
      successBg: mix(a.successBg, b.successBg),
      successFg: mix(a.successFg, b.successFg),
      warningBg: mix(a.warningBg, b.warningBg),
      warningFg: mix(a.warningFg, b.warningFg),
      dangerBg: mix(a.dangerBg, b.dangerBg),
      dangerFg: mix(a.dangerFg, b.dangerFg),
      infoBg: mix(a.infoBg, b.infoBg),
      infoFg: mix(a.infoFg, b.infoFg),
    );
  }
}

/// Font stacks proposed by the design specification.
///
/// The fonts are referenced as fallbacks so the app stays dependency-free and
/// renders with the platform font until licensed font assets are bundled.
abstract final class SalesFonts {
  static const List<String> fallback = [
    'IBM Plex Sans Arabic',
    'Noto Sans Arabic',
    'Inter',
    'IBM Plex Sans',
    'Roboto',
    'sans-serif',
  ];

  static const List<String> numeric = [
    'IBM Plex Mono',
    'Roboto Mono',
    'SF Mono',
    'DejaVu Sans Mono',
    'monospace',
  ];
}

/// Typography roles from the specification mapped onto a Material [TextTheme].
abstract final class SalesTypography {
  static TextTheme textTheme(SalesColors colors) {
    TextStyle style({
      required double fontSize,
      required double height,
      required FontWeight weight,
      required Color color,
    }) {
      return TextStyle(
        fontSize: fontSize,
        height: height,
        fontWeight: weight,
        color: color,
        fontFamilyFallback: SalesFonts.fallback,
        letterSpacing: 0,
      );
    }

    final primary = colors.textPrimary;
    final secondary = colors.textSecondary;

    return TextTheme(
      displayLarge: style(
        fontSize: 32,
        height: 1.25,
        weight: FontWeight.w600,
        color: primary,
      ),
      displayMedium: style(
        fontSize: 28,
        height: 1.3,
        weight: FontWeight.w600,
        color: primary,
      ),
      displaySmall: style(
        fontSize: 24,
        height: 1.35,
        weight: FontWeight.w600,
        color: primary,
      ),
      headlineLarge: style(
        fontSize: 22,
        height: 1.35,
        weight: FontWeight.w600,
        color: primary,
      ),
      headlineMedium: style(
        fontSize: 20,
        height: 1.4,
        weight: FontWeight.w600,
        color: primary,
      ),
      headlineSmall: style(
        fontSize: 18,
        height: 1.4,
        weight: FontWeight.w600,
        color: primary,
      ),
      titleLarge: style(
        fontSize: 16,
        height: 1.4,
        weight: FontWeight.w600,
        color: primary,
      ),
      titleMedium: style(
        fontSize: 15,
        height: 1.45,
        weight: FontWeight.w600,
        color: primary,
      ),
      titleSmall: style(
        fontSize: 14,
        height: 1.45,
        weight: FontWeight.w600,
        color: primary,
      ),
      bodyLarge: style(
        fontSize: 15,
        height: 1.5,
        weight: FontWeight.w400,
        color: primary,
      ),
      bodyMedium: style(
        fontSize: 14,
        height: 1.5,
        weight: FontWeight.w400,
        color: primary,
      ),
      bodySmall: style(
        fontSize: 12,
        height: 1.4,
        weight: FontWeight.w400,
        color: secondary,
      ),
      labelLarge: style(
        fontSize: 13,
        height: 1.4,
        weight: FontWeight.w500,
        color: primary,
      ),
      labelMedium: style(
        fontSize: 13,
        height: 1.4,
        weight: FontWeight.w500,
        color: secondary,
      ),
      labelSmall: style(
        fontSize: 12,
        height: 1.4,
        weight: FontWeight.w500,
        color: secondary,
      ),
    );
  }

  /// `type.numeric`: monospace, tabular figures and LTR rendering.
  static TextStyle numeric(SalesColors colors) {
    return TextStyle(
      fontSize: 14,
      height: 1.4,
      fontWeight: FontWeight.w500,
      color: colors.textPrimary,
      fontFamilyFallback: SalesFonts.numeric,
      fontFeatures: const [FontFeature.tabularFigures()],
      letterSpacing: 0,
    );
  }
}

/// Theme extension that exposes the design-system tokens to widgets.
@immutable
final class SalesThemeTokens extends ThemeExtension<SalesThemeTokens> {
  const SalesThemeTokens({
    required this.colors,
    required this.spacing,
    required this.radii,
    required this.density,
    required this.numericStyle,
    this.layout = const SalesLayout(),
  });

  final SalesColors colors;
  final SalesSpacing spacing;
  final SalesBorderRadius radii;
  final SalesDensity density;
  final TextStyle numericStyle;
  final SalesLayout layout;

  static SalesThemeTokens of(BuildContext context) {
    final tokens = Theme.of(context).extension<SalesThemeTokens>();
    assert(tokens != null, 'SalesThemeTokens is missing from the ThemeData.');
    return tokens!;
  }

  static SalesThemeTokens? maybeOf(BuildContext context) {
    return Theme.of(context).extension<SalesThemeTokens>();
  }

  Color statusBackground(SalesStatusTone tone) => colors.statusBackground(tone);

  Color statusForeground(SalesStatusTone tone) => colors.statusForeground(tone);

  @override
  SalesThemeTokens copyWith({
    SalesColors? colors,
    SalesSpacing? spacing,
    SalesBorderRadius? radii,
    SalesDensity? density,
    TextStyle? numericStyle,
    SalesLayout? layout,
  }) {
    return SalesThemeTokens(
      colors: colors ?? this.colors,
      spacing: spacing ?? this.spacing,
      radii: radii ?? this.radii,
      density: density ?? this.density,
      numericStyle: numericStyle ?? this.numericStyle,
      layout: layout ?? this.layout,
    );
  }

  @override
  SalesThemeTokens lerp(covariant SalesThemeTokens? other, double t) {
    if (other == null) return this;
    return SalesThemeTokens(
      colors: SalesColors.lerp(colors, other.colors, t),
      spacing: t < 0.5 ? spacing : other.spacing,
      radii: t < 0.5 ? radii : other.radii,
      density: t < 0.5 ? density : other.density,
      numericStyle: TextStyle.lerp(numericStyle, other.numericStyle, t)!,
      layout: t < 0.5 ? layout : other.layout,
    );
  }
}

/// Convenience access to design tokens from any widget.
extension SalesThemeContext on BuildContext {
  SalesThemeTokens get salesTokens => SalesThemeTokens.of(this);
}
