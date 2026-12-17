import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sales_sector_frontend/app/sales_app.dart';
import 'package:sales_sector_frontend/core/di/injection.dart';
import 'package:sales_sector_frontend/core/network/session_controller.dart';
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';
import 'package:sales_sector_frontend/core/themes/sales_theme.dart';
import 'package:sales_sector_frontend/core/widgets/sales_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('design tokens', () {
    const theme = SalesCoreTheme();

    test('light palette matches the design document', () {
      final colors = theme.colorsFor(Brightness.light);
      expect(colors.bgCanvas, const Color(0xFFF6F8FA));
      expect(colors.bgSurface, const Color(0xFFFFFFFF));
      expect(colors.bgSubtle, const Color(0xFFEEF2F6));
      expect(colors.borderDefault, const Color(0xFFD0D7DE));
      expect(colors.borderControl, const Color(0xFF858E98));
      expect(colors.textPrimary, const Color(0xFF1F2328));
      expect(colors.textSecondary, const Color(0xFF57606A));
      expect(colors.actionPrimary, const Color(0xFF0969DA));
      expect(colors.focusRing, const Color(0xFF0550AE));
      expect(colors.successFg, const Color(0xFF116329));
      expect(colors.warningFg, const Color(0xFF7D4E00));
      expect(colors.dangerFg, const Color(0xFFA40E26));
      expect(colors.infoFg, const Color(0xFF0550AE));
    });

    test('dark palette matches the design document', () {
      final colors = theme.colorsFor(Brightness.dark);
      expect(colors.bgCanvas, const Color(0xFF0D1117));
      expect(colors.bgSurface, const Color(0xFF161B22));
      expect(colors.bgSubtle, const Color(0xFF1F2630));
      expect(colors.borderDefault, const Color(0xFF30363D));
      expect(colors.borderControl, const Color(0xFF6E7681));
      expect(colors.textPrimary, const Color(0xFFF0F6FC));
      expect(colors.textSecondary, const Color(0xFF9198A1));
      expect(colors.actionPrimary, const Color(0xFF4493F8));
      expect(colors.focusRing, const Color(0xFF79C0FF));
      expect(colors.successFg, const Color(0xFF56D364));
      expect(colors.warningFg, const Color(0xFFE3B341));
      expect(colors.dangerFg, const Color(0xFFFF7B72));
      expect(colors.infoFg, const Color(0xFF79C0FF));
    });

    test('typography roles follow the specified sizes and weights', () {
      final textTheme = theme.light.textTheme;
      expect(textTheme.displaySmall?.fontSize, 24);
      expect(textTheme.displaySmall?.height, 1.35);
      expect(textTheme.displaySmall?.fontWeight, FontWeight.w600);
      expect(textTheme.headlineSmall?.fontSize, 18);
      expect(textTheme.headlineSmall?.fontWeight, FontWeight.w600);
      expect(textTheme.bodyMedium?.fontSize, 14);
      expect(textTheme.bodyMedium?.height, 1.5);
      expect(textTheme.bodyMedium?.fontWeight, FontWeight.w400);
      expect(textTheme.labelLarge?.fontSize, 13);
      expect(textTheme.labelLarge?.fontWeight, FontWeight.w500);
      expect(textTheme.bodySmall?.fontSize, 12);
      expect(textTheme.bodyLarge?.height, 1.5);
    });

    test('numeric style uses tabular figures', () {
      final tokens = theme.light.extension<SalesThemeTokens>();
      expect(tokens, isNotNull);
      expect(
        tokens!.numericStyle.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
      expect(tokens.numericStyle.fontSize, 14);
    });

    test('interactive controls use the verified control border token', () {
      final inputTheme = theme.light.inputDecorationTheme;
      final enabledBorder = inputTheme.enabledBorder! as OutlineInputBorder;
      final focusedBorder = inputTheme.focusedBorder! as OutlineInputBorder;

      expect(enabledBorder.borderSide.color, SalesColors.light.borderControl);
      expect(enabledBorder.borderSide.width, 1);
      expect(focusedBorder.borderSide.color, SalesColors.light.focusRing);
      expect(focusedBorder.borderSide.width, 2);
      expect(
        enabledBorder.borderSide.color,
        isNot(SalesColors.light.borderDefault),
      );
    });

    test('keyboard focus uses the 2px focus ring token', () {
      final filled = theme.light.filledButtonTheme.style!;
      final focusedSide = filled.side!.resolve({WidgetState.focused});
      expect(focusedSide?.color, SalesColors.light.focusRing);
      expect(focusedSide?.width, SalesFocus.width);

      final idleSide = theme.light.outlinedButtonTheme.style!.side!.resolve({});
      expect(idleSide?.color, SalesColors.light.borderControl);
    });

    test('spacing and radius scales match the specification', () {
      expect(theme.spacing.extraSmall, 4);
      expect(theme.spacing.small, 8);
      expect(theme.spacing.smallMedium, 12);
      expect(theme.spacing.medium, 16);
      expect(theme.spacing.largeMedium, 24);
      expect(theme.spacing.large, 32);
      expect(theme.spacing.extraLarge, 48);
      expect(theme.borderRadius.control, 6);
      expect(theme.borderRadius.pill, 9999);
    });

    test('verified token pairs meet WCAG contrast targets', () {
      double ratio(Color a, Color b) {
        final la = a.computeLuminance();
        final lb = b.computeLuminance();
        final lighter = math.max(la, lb);
        final darker = math.min(la, lb);
        return (lighter + 0.05) / (darker + 0.05);
      }

      for (final colors in [SalesColors.light, SalesColors.dark]) {
        expect(
          ratio(colors.textPrimary, colors.bgSurface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          ratio(colors.textSecondary, colors.bgSurface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          ratio(colors.onActionPrimary, colors.actionPrimary),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          ratio(colors.borderControl, colors.bgSurface),
          greaterThanOrEqualTo(3.0),
        );
        expect(
          ratio(colors.focusRing, colors.bgSurface),
          greaterThanOrEqualTo(3.0),
        );
        expect(
          ratio(colors.successFg, colors.successBg),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          ratio(colors.warningFg, colors.warningBg),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          ratio(colors.dangerFg, colors.dangerBg),
          greaterThanOrEqualTo(4.5),
        );
        expect(ratio(colors.infoFg, colors.infoBg), greaterThanOrEqualTo(4.5));
      }
    });

    test('standard and compact densities expose distinct table metrics', () {
      final standard = theme.light.extension<SalesThemeTokens>()!;
      final compact = theme.lightCompact.extension<SalesThemeTokens>()!;

      expect(standard.density, SalesDensity.standard);
      expect(standard.density.tableRowHeight, 48);
      expect(standard.density.controlHeight, 40);
      expect(compact.density, SalesDensity.compact);
      expect(compact.density.tableRowHeight, 36);
      expect(compact.density.controlHeight, 32);
      expect(theme.lightCompact.dataTableTheme.dataRowMinHeight, 36);
    });

    test('color scheme maps primary action and surfaces', () {
      final scheme = theme.dark.colorScheme;
      expect(scheme.brightness, Brightness.dark);
      expect(scheme.primary, SalesColors.dark.actionPrimary);
      expect(scheme.onPrimary, SalesColors.dark.onActionPrimary);
      expect(scheme.surface, SalesColors.dark.bgSurface);
      expect(scheme.onSurface, SalesColors.dark.textPrimary);
      expect(scheme.onSurfaceVariant, SalesColors.dark.textSecondary);
      expect(scheme.outline, SalesColors.dark.borderControl);
      expect(scheme.outlineVariant, SalesColors.dark.borderDefault);
    });
  });

  group('design system widgets', () {
    const theme = SalesCoreTheme();

    testWidgets('status badge always pairs an icon with the label', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme.light,
          home: const Scaffold(
            body: SalesStatusBadge(
              label: 'Confirmed',
              tone: SalesStatusTone.success,
            ),
          ),
        ),
      );

      expect(find.text('Confirmed'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    });

    testWidgets('numeric text is LTR with tabular figures', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme.light,
          home: const Scaffold(
            body: SalesNumericText('1234.50', currency: 'USD'),
          ),
        ),
      );

      expect(find.text('1234.50 USD'), findsOneWidget);
      final directionality = tester.widget<Directionality>(
        find.descendant(
          of: find.byType(SalesNumericText),
          matching: find.byType(Directionality),
        ),
      );
      expect(directionality.textDirection, TextDirection.ltr);
      final text = tester.widget<Text>(find.text('1234.50 USD'));
      expect(
        text.style?.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
    });

    testWidgets('notice banner renders the copyable correlation id', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme.light,
          home: const Scaffold(
            body: SalesNoticeBanner(
              title: 'Operation blocked',
              message: 'Segregation of duties prevents self-approval.',
              tone: SalesStatusTone.danger,
              correlationId: 'corr-123',
            ),
          ),
        ),
      );

      expect(find.text('Operation blocked'), findsOneWidget);
      expect(find.text('corr-123'), findsOneWidget);
      expect(find.byIcon(Icons.copy_all_outlined), findsOneWidget);
    });

    testWidgets('action button disables itself while loading', (tester) async {
      var pressed = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme.light,
          home: Scaffold(
            body: SalesActionButton(
              label: 'Approve',
              loading: true,
              onPressed: () => pressed = true,
            ),
          ),
        ),
      );

      expect(find.text('Approve'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(SalesActionButton));
      expect(pressed, isFalse);
    });

    testWidgets('monetary input stays LTR and normalises Arabic digits', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: theme.light,
          home: Scaffold(
            body: Directionality(
              textDirection: TextDirection.rtl,
              child: SalesMonetaryField(
                controller: controller,
                label: 'المبلغ',
                currency: 'SAR',
              ),
            ),
          ),
        ),
      );

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.textDirection, TextDirection.ltr);
      expect(field.textAlign, TextAlign.left);

      await tester.enterText(find.byType(TextField), '١٢٣.٤٥');
      await tester.pump();
      expect(controller.text, '123.45');

      await tester.enterText(find.byType(TextField), '123.456');
      await tester.pump();
      expect(controller.text, '123.45');
    });

    testWidgets('directional icons mirror only in RTL', (tester) async {
      // A custom glyph that does not opt into `matchTextDirection`; the
      // widget must add the mirror itself. Standard Material arrows already
      // self-mirror and must not be flipped twice.
      const customArrow = IconData(0xe5c8, fontFamily: 'MaterialIcons');

      Widget build(TextDirection direction, IconData icon) {
        return MaterialApp(
          theme: theme.light,
          home: Directionality(
            textDirection: direction,
            child: Scaffold(body: SalesDirectionalIcon(icon)),
          ),
        );
      }

      await tester.pumpWidget(build(TextDirection.ltr, customArrow));
      expect(find.byKey(SalesDirectionalIcon.mirrorKey), findsNothing);

      await tester.pumpWidget(build(TextDirection.rtl, customArrow));
      expect(find.byKey(SalesDirectionalIcon.mirrorKey), findsOneWidget);

      await tester.pumpWidget(build(TextDirection.rtl, Icons.chevron_right));
      expect(find.byKey(SalesDirectionalIcon.mirrorKey), findsNothing);
      expect(
        find.descendant(
          of: find.byType(SalesDirectionalIcon),
          matching: find.byType(Transform),
        ),
        findsOneWidget,
      );
    });

    testWidgets('confirm dialog resolves true only after confirmation', (
      tester,
    ) async {
      Future<bool>? confirmation;

      await tester.pumpWidget(
        MaterialApp(
          theme: theme.light,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () {
                  confirmation = SalesConfirmDialog.show(
                    context,
                    title: 'Cancel order',
                    message: 'This action cannot be undone.',
                    confirmLabel: 'Cancel order',
                  );
                },
                child: const Text('Open dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open dialog'));
      await tester.pump(const Duration(milliseconds: 1000));
      expect(find.text('Cancel order'), findsWidgets);

      await tester.tap(find.widgetWithText(SalesActionButton, 'Cancel order'));
      await tester.pump(const Duration(milliseconds: 1000));
      expect(await confirmation, isTrue);
    });

    testWidgets('reduced motion collapses animation durations', (tester) async {
      late Duration resolved;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Builder(
            builder: (context) {
              resolved = SalesMotion.resolve(context, SalesMotion.standard);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(resolved, Duration.zero);
    });
  });

  group('theme persistence', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    tearDown(() async {
      await sl.reset();
    });

    testWidgets('persisted dark mode wins over the system preference', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'sales.theme_mode': 'dark'});
      final preferences = await SharedPreferences.getInstance();
      await configureDependencies(preferences: preferences);
      sl<SessionController>().restore(
        const SessionScope(
          tenantId: 'test-tenant',
          companyId: 'test-company',
          userId: 'test-user',
          roles: {
            'sales.read',
            'sales.modify',
            'sales.create',
            'sales.approve',
            'pricing.read',
          },
          permissions: {
            'sales.read',
            'sales.modify',
            'sales.create',
            'sales.approve',
            'pricing.read',
          },
          authenticated: true,
        ),
      );

      await tester.pumpWidget(const SalesApp());
      await tester.pump(const Duration(milliseconds: 1000));

      MaterialApp app = tester.widget(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.dark);

      await tester.tap(find.byIcon(Icons.light_mode_outlined));
      await tester.pump(const Duration(milliseconds: 1000));

      app = tester.widget(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.light);
      expect(preferences.getString('sales.theme_mode'), 'light');
    });
  });
}
