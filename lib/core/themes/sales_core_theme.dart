import 'package:flutter/material.dart';
import 'sales_theme.dart';

/// Concrete implementation of the Sales design system.
///
/// Every colour, radius, spacing and typography value comes from
/// `docs/ux/design.md` (verified light/dark token table `UX-VAL-011`).
/// The theme is token-driven: widgets should read semantic values from
/// [SalesThemeTokens] instead of hard-coding colours.
final class SalesCoreTheme implements SalesTheme {
  const SalesCoreTheme();

  @override
  SalesSpacing get spacing => SalesSpacing.standard;

  @override
  SalesBorderRadius get borderRadius => const SalesBorderRadius();

  @override
  SalesLayout get layout => const SalesLayout();

  @override
  ThemeData get light => themeFor(brightness: Brightness.light);

  @override
  ThemeData get dark => themeFor(brightness: Brightness.dark);

  @override
  ThemeData get lightCompact =>
      themeFor(brightness: Brightness.light, density: SalesDensity.compact);

  @override
  ThemeData get darkCompact =>
      themeFor(brightness: Brightness.dark, density: SalesDensity.compact);

  @override
  SalesColors colorsFor(Brightness brightness) {
    return brightness == Brightness.dark ? SalesColors.dark : SalesColors.light;
  }

  @override
  ThemeData themeFor({
    required Brightness brightness,
    SalesDensity density = SalesDensity.standard,
  }) {
    final isDark = brightness == Brightness.dark;
    final colors = colorsFor(brightness);
    final colorScheme = _colorScheme(brightness, colors);
    final textTheme = SalesTypography.textTheme(colors);
    final numericStyle = SalesTypography.numeric(colors);
    final controlRadius = borderRadius.controlRadius;
    final compact = density == SalesDensity.compact;
    final modalShadow = Colors.black.withValues(alpha: isDark ? 0 : 0.12);

    OutlineInputBorder inputBorder(Color color, {double width = 1}) {
      return OutlineInputBorder(
        borderRadius: controlRadius,
        borderSide: BorderSide(color: color, width: width),
      );
    }

    WidgetStateProperty<BorderSide?> focusSide({BorderSide? idle}) {
      return WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.focused)) {
          return BorderSide(color: colors.focusRing, width: SalesFocus.width);
        }
        return idle;
      });
    }

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      textTheme: textTheme,
      primaryTextTheme: textTheme.apply(
        bodyColor: colors.onActionPrimary,
        displayColor: colors.onActionPrimary,
      ),
      scaffoldBackgroundColor: colors.bgCanvas,
      canvasColor: colors.bgCanvas,
      dividerColor: colors.borderDefault,
      disabledColor: colors.textSecondary.withValues(alpha: 0.6),
      unselectedWidgetColor: colors.borderControl,
      hintColor: colors.textSecondary,
      focusColor: colors.focusRing.withValues(alpha: 0.12),
      hoverColor: colors.bgSubtle,
      highlightColor: colors.actionPrimary.withValues(alpha: 0.08),
      splashColor: colors.actionPrimary.withValues(alpha: 0.08),
      splashFactory: InkRipple.splashFactory,
      visualDensity: compact ? VisualDensity.compact : VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      iconTheme: IconThemeData(color: colors.textSecondary, size: 20),
      primaryIconTheme: IconThemeData(color: colors.onActionPrimary, size: 20),
      extensions: [
        SalesThemeTokens(
          colors: colors,
          spacing: spacing,
          radii: borderRadius,
          density: density,
          numericStyle: numericStyle,
        ),
      ],
      appBarTheme: AppBarTheme(
        backgroundColor: colors.bgSurface,
        foregroundColor: colors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: SalesLayout.utilityBarHeight,
        centerTitle: false,
        shape: Border(bottom: BorderSide(color: colors.borderDefault)),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colors.textPrimary,
        ),
        iconTheme: IconThemeData(color: colors.textSecondary, size: 20),
        actionsIconTheme: IconThemeData(color: colors.textSecondary, size: 20),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.bgSurface,
        isDense: compact,
        constraints: BoxConstraints(minHeight: density.controlHeight),
        contentPadding: EdgeInsets.symmetric(
          horizontal: spacing.smallMedium,
          vertical: density.controlVerticalPadding,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
        floatingLabelStyle: textTheme.labelMedium?.copyWith(
          color: colors.textSecondary,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
        helperStyle: textTheme.bodySmall,
        helperMaxLines: 3,
        errorStyle: textTheme.bodySmall?.copyWith(color: colors.dangerFg),
        errorMaxLines: 3,
        border: inputBorder(colors.borderControl),
        enabledBorder: inputBorder(colors.borderControl),
        focusedBorder: inputBorder(colors.focusRing, width: 2),
        errorBorder: inputBorder(colors.dangerFg),
        focusedErrorBorder: inputBorder(colors.dangerFg, width: 2),
        disabledBorder: inputBorder(colors.borderDefault),
        prefixIconColor: colors.textSecondary,
        suffixIconColor: colors.textSecondary,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.actionPrimary,
          foregroundColor: colors.onActionPrimary,
          disabledBackgroundColor: colors.bgSubtle,
          disabledForegroundColor: colors.textSecondary,
          minimumSize: Size(0, density.controlHeight),
          padding: EdgeInsets.symmetric(
            horizontal: spacing.medium,
            vertical: density.controlVerticalPadding,
          ),
          textStyle: textTheme.labelLarge,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: controlRadius),
        ).copyWith(side: focusSide()),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style:
            ElevatedButton.styleFrom(
              backgroundColor: colors.bgSurface,
              foregroundColor: colors.textPrimary,
              disabledBackgroundColor: colors.bgSubtle,
              disabledForegroundColor: colors.textSecondary,
              elevation: 0,
              shadowColor: Colors.transparent,
              side: BorderSide(color: colors.borderControl),
              minimumSize: Size(0, density.controlHeight),
              padding: EdgeInsets.symmetric(
                horizontal: spacing.medium,
                vertical: density.controlVerticalPadding,
              ),
              textStyle: textTheme.labelLarge,
              shape: RoundedRectangleBorder(borderRadius: controlRadius),
            ).copyWith(
              side: focusSide(idle: BorderSide(color: colors.borderControl)),
            ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            OutlinedButton.styleFrom(
              foregroundColor: colors.textPrimary,
              disabledForegroundColor: colors.textSecondary,
              side: BorderSide(color: colors.borderControl),
              minimumSize: Size(0, density.controlHeight),
              padding: EdgeInsets.symmetric(
                horizontal: spacing.medium,
                vertical: density.controlVerticalPadding,
              ),
              textStyle: textTheme.labelLarge,
              shape: RoundedRectangleBorder(borderRadius: controlRadius),
            ).copyWith(
              side: focusSide(idle: BorderSide(color: colors.borderControl)),
            ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.actionPrimary,
          disabledForegroundColor: colors.textSecondary,
          minimumSize: Size(0, density.controlHeight),
          padding: EdgeInsets.symmetric(
            horizontal: spacing.smallMedium,
            vertical: density.controlVerticalPadding,
          ),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: controlRadius),
        ).copyWith(side: focusSide()),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: colors.textSecondary,
          disabledForegroundColor: colors.textSecondary.withValues(alpha: 0.5),
          minimumSize: Size.square(density.controlHeight),
          shape: RoundedRectangleBorder(borderRadius: controlRadius),
        ).copyWith(side: focusSide()),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return colors.bgSubtle;
          if (states.contains(WidgetState.selected)) {
            return colors.actionPrimary;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStatePropertyAll(colors.onActionPrimary),
        side: BorderSide(color: colors.borderControl, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius.small),
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.actionPrimary;
          }
          return Colors.transparent;
        }),
        side: BorderSide(color: colors.borderControl, width: 1.5),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.onActionPrimary;
          }
          return colors.bgSurface;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.actionPrimary;
          }
          return colors.bgSubtle;
        }),
        trackOutlineColor: WidgetStatePropertyAll(colors.borderControl),
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStatePropertyAll(colors.bgSubtle),
        headingTextStyle: textTheme.labelMedium?.copyWith(
          color: colors.textSecondary,
          fontWeight: FontWeight.w500,
        ),
        dataTextStyle: textTheme.bodyMedium,
        dataRowMinHeight: density.tableRowHeight,
        dataRowMaxHeight: density.tableRowHeight,
        headingRowHeight: density.tableHeadingRowHeight,
        horizontalMargin: spacing.smallMedium,
        columnSpacing: spacing.largeMedium,
        dividerThickness: 1,
      ),
      cardTheme: CardThemeData(
        color: colors.bgSurface,
        surfaceTintColor: Colors.transparent,
        shadowColor: modalShadow,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: controlRadius,
          side: BorderSide(color: colors.borderDefault),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.bgSurface,
        surfaceTintColor: Colors.transparent,
        shadowColor: modalShadow,
        elevation: isDark ? 0 : 8,
        insetPadding: EdgeInsets.all(spacing.largeMedium),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
        actionsPadding: EdgeInsets.fromLTRB(
          spacing.largeMedium,
          0,
          spacing.largeMedium,
          spacing.medium,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: controlRadius,
          side: BorderSide(color: colors.borderDefault),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.bgSurface,
        modalBackgroundColor: colors.bgSurface,
        surfaceTintColor: Colors.transparent,
        shadowColor: modalShadow,
        elevation: 0,
        modalElevation: isDark ? 0 : 8,
        showDragHandle: true,
        dragHandleColor: colors.borderControl,
        constraints: const BoxConstraints(maxWidth: 720),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(borderRadius.control),
          ),
          side: BorderSide(color: colors.borderDefault),
        ),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: colors.bgSurface,
        surfaceTintColor: Colors.transparent,
        shadowColor: modalShadow,
        elevation: isDark ? 0 : 8,
        width: SalesLayout.sidebarExpandedWidth,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: colors.borderDefault),
        ),
        endShape: RoundedRectangleBorder(
          side: BorderSide(color: colors.borderDefault),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colors.bgSurface,
        elevation: 0,
        useIndicator: true,
        indicatorColor: colors.actionPrimary.withValues(alpha: 0.12),
        indicatorShape: RoundedRectangleBorder(borderRadius: controlRadius),
        selectedIconTheme: IconThemeData(color: colors.actionPrimary, size: 20),
        unselectedIconTheme: IconThemeData(
          color: colors.textSecondary,
          size: 20,
        ),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: colors.actionPrimary,
          fontWeight: FontWeight.w500,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium,
        minWidth: SalesLayout.sidebarRailWidth,
        minExtendedWidth: SalesLayout.sidebarExpandedWidth,
      ),
      navigationDrawerTheme: NavigationDrawerThemeData(
        backgroundColor: colors.bgSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        tileHeight: 44,
        indicatorColor: colors.actionPrimary.withValues(alpha: 0.12),
        indicatorShape: RoundedRectangleBorder(borderRadius: controlRadius),
        indicatorSize: const Size(0, 32),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? colors.actionPrimary
                : colors.textSecondary,
            size: 20,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return textTheme.labelLarge?.copyWith(
            color: states.contains(WidgetState.selected)
                ? colors.actionPrimary
                : colors.textPrimary,
          );
        }),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 64,
        backgroundColor: colors.bgSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: colors.actionPrimary.withValues(alpha: 0.12),
        indicatorShape: RoundedRectangleBorder(borderRadius: controlRadius),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? colors.actionPrimary
                : colors.textSecondary,
            size: 20,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return textTheme.labelSmall?.copyWith(
            color: states.contains(WidgetState.selected)
                ? colors.actionPrimary
                : colors.textSecondary,
          );
        }),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colors.textSecondary,
        textColor: colors.textPrimary,
        selectedColor: colors.actionPrimary,
        selectedTileColor: colors.actionPrimary.withValues(alpha: 0.08),
        titleTextStyle: textTheme.bodyMedium,
        subtitleTextStyle: textTheme.bodySmall,
        contentPadding: EdgeInsets.symmetric(
          horizontal: spacing.smallMedium,
          vertical: spacing.extraSmall,
        ),
        minVerticalPadding: spacing.small,
        shape: RoundedRectangleBorder(borderRadius: controlRadius),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: colors.textPrimary,
          borderRadius: BorderRadius.circular(borderRadius.small),
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: colors.bgSurface),
        waitDuration: const Duration(milliseconds: 500),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colors.bgSurface,
        surfaceTintColor: Colors.transparent,
        shadowColor: modalShadow,
        elevation: isDark ? 0 : 8,
        textStyle: textTheme.bodyMedium,
        shape: RoundedRectangleBorder(
          borderRadius: controlRadius,
          side: BorderSide(color: colors.borderDefault),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.bgSurface,
        contentTextStyle: textTheme.bodyMedium,
        actionTextColor: colors.actionPrimary,
        disabledActionTextColor: colors.textSecondary,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        insetPadding: EdgeInsets.all(spacing.medium),
        shape: RoundedRectangleBorder(
          borderRadius: controlRadius,
          side: BorderSide(color: colors.borderControl),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.actionPrimary,
        linearTrackColor: colors.bgSubtle,
        circularTrackColor: colors.bgSubtle,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.actionPrimary,
        selectionColor: colors.actionPrimary.withValues(alpha: 0.24),
        selectionHandleColor: colors.actionPrimary,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(colors.borderControl),
        trackColor: WidgetStatePropertyAll(colors.bgSubtle),
        trackVisibility: const WidgetStatePropertyAll(false),
        thickness: const WidgetStatePropertyAll(8),
        radius: const Radius.circular(4),
        interactive: true,
      ),
      dividerTheme: DividerThemeData(
        color: colors.borderDefault,
        thickness: 1,
        space: 1,
      ),
    );
  }

  ColorScheme _colorScheme(Brightness brightness, SalesColors colors) {
    final isDark = brightness == Brightness.dark;
    final base = ColorScheme(
      brightness: brightness,
      primary: colors.actionPrimary,
      onPrimary: colors.onActionPrimary,
      secondary: colors.textSecondary,
      onSecondary: colors.bgSurface,
      error: colors.dangerFg,
      onError: isDark ? colors.bgCanvas : Colors.white,
      surface: colors.bgSurface,
      onSurface: colors.textPrimary,
    );

    return base.copyWith(
      primaryContainer: colors.bgSubtle,
      onPrimaryContainer: colors.textPrimary,
      secondaryContainer: colors.bgSubtle,
      onSecondaryContainer: colors.textPrimary,
      tertiary: colors.infoFg,
      onTertiary: colors.infoBg,
      tertiaryContainer: colors.infoBg,
      onTertiaryContainer: colors.infoFg,
      errorContainer: colors.dangerBg,
      onErrorContainer: colors.dangerFg,
      surfaceDim: colors.bgCanvas,
      surfaceBright: colors.bgSurface,
      surfaceContainerLowest: colors.bgCanvas,
      surfaceContainerLow: colors.bgCanvas,
      surfaceContainer: colors.bgSurface,
      surfaceContainerHigh: colors.bgSubtle,
      surfaceContainerHighest: colors.bgSubtle,
      onSurfaceVariant: colors.textSecondary,
      outline: colors.borderControl,
      outlineVariant: colors.borderDefault,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: colors.textPrimary,
      onInverseSurface: colors.bgSurface,
      inversePrimary: colors.actionPrimary,
    );
  }
}
