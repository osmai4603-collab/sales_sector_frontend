import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sales_sector_frontend/app/sales_app.dart';
import 'package:sales_sector_frontend/core/di/injection.dart';
import 'package:sales_sector_frontend/core/network/session_controller.dart';
import 'package:sales_sector_frontend/core/themes/design_tokens.dart';
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';
import 'package:sales_sector_frontend/core/widgets/sales_action_button.dart';
import 'package:sales_sector_frontend/core/widgets/sales_notice_banner.dart';
import 'package:sales_sector_frontend/core/widgets/sales_numeric_text.dart';
import 'package:sales_sector_frontend/ui/layouts/app_shell.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();
    sl<SessionController>().restore(
      const SessionScope(
        tenantId: 'tenant-a11y',
        companyId: 'company-a11y',
        userId: 'user-a11y',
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
  });

  tearDownAll(() async {
    await sl.reset();
  });

  testWidgets(
    'integrated routes stay usable in Arabic/English and light/dark themes',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 900));
      await tester.pumpWidget(
        const SalesApp(initialThemeMode: ThemeMode.light),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final uiState = tester.widget<AppShell>(find.byType(AppShell)).uiState;
      for (final locale in const [Locale('ar'), Locale('en')]) {
        uiState.setLocale(locale);
        for (final themeMode in const [ThemeMode.light, ThemeMode.dark]) {
          uiState.setThemeMode(themeMode);
          await tester.pump(const Duration(milliseconds: 300));

          final shellElement = tester.element(find.byType(AppShell));
          expect(
            Directionality.of(shellElement),
            locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          );
          expect(uiState.themeMode, themeMode);
          expect(tester.takeException(), isNull);
        }
      }

      await tester.binding.setSurfaceSize(null);
    },
  );

  testWidgets('RTL numeric content and monetary fields remain isolated', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        theme: const SalesCoreTheme().light,
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: Column(
              children: [SalesNumericText('1234.50', currency: 'SAR')],
            ),
          ),
        ),
      ),
    );

    final numericDirection = tester.widget<Directionality>(
      find.descendant(
        of: find.byType(SalesNumericText),
        matching: find.byType(Directionality),
      ),
    );
    expect(numericDirection.textDirection, TextDirection.ltr);
    expect(find.text('1234.50 SAR'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('notice banners expose semantics and status text', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        theme: const SalesCoreTheme().light,
        home: const Scaffold(
          body: SalesNoticeBanner(
            title: 'تعذر إكمال الطلب',
            message: 'تعارض فصل المهام.',
            tone: SalesStatusTone.danger,
            correlationId: 'corr-a11y-001',
          ),
        ),
      ),
    );
    await tester.pump();

    final noticeSemantics = tester.getSemantics(find.byType(SalesNoticeBanner));
    expect(noticeSemantics.label, contains('تعذر إكمال الطلب'));
    expect(noticeSemantics.label, contains('تعارض فصل المهام.'));
    expect(find.text('corr-a11y-001'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('action controls support keyboard activation and focus', (
    tester,
  ) async {
    var pressed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: const SalesCoreTheme().light,
        home: Scaffold(
          body: SalesActionButton(
            label: 'Approve',
            onPressed: () => pressed = true,
          ),
        ),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.context, isNotNull);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(pressed, isTrue);
  });

  test('status and text token pairs meet WCAG AA contrast', () {
    for (final palette in [SalesColors.light, SalesColors.dark]) {
      expect(
        _contrastRatio(palette.textPrimary, palette.bgCanvas),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(palette.textSecondary, palette.bgCanvas),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(palette.actionPrimary, palette.bgCanvas),
        greaterThanOrEqualTo(3),
      );
      expect(
        _contrastRatio(palette.onActionPrimary, palette.actionPrimary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(palette.focusRing, palette.bgCanvas),
        greaterThanOrEqualTo(3),
      );
      expect(
        _contrastRatio(palette.borderControl, palette.bgCanvas),
        greaterThanOrEqualTo(3),
      );

      expect(
        _contrastRatio(palette.successFg, palette.successBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(palette.warningFg, palette.warningBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(palette.dangerFg, palette.dangerBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(palette.infoFg, palette.infoBg),
        greaterThanOrEqualTo(4.5),
      );
    }
  });
}

double _contrastRatio(Color foreground, Color background) {
  final foregroundLuminance = foreground.computeLuminance();
  final backgroundLuminance = background.computeLuminance();
  final lighter = foregroundLuminance > backgroundLuminance
      ? foregroundLuminance
      : backgroundLuminance;
  final darker = foregroundLuminance > backgroundLuminance
      ? backgroundLuminance
      : foregroundLuminance;
  return (lighter + 0.05) / (darker + 0.05);
}
