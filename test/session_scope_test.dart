import 'package:flutter/material.dart';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:sales_sector_frontend/app/sales_app.dart';
import 'package:sales_sector_frontend/core/di/injection.dart';
import 'package:sales_sector_frontend/core/network/session_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();
  });

  tearDownAll(() async {
    await sl.reset();
  });

  testWidgets('expired session overlays AppShell and restores it', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    await tester.pumpWidget(const SalesApp());
    await tester.pumpAndSettle();

    sl<SessionController>().emit(SessionEvent.expired);
    await tester.pumpAndSettle();
    expect(find.text('انتهت الجلسة'), findsOneWidget);

    sl<SessionController>().emit(SessionEvent.restored);
    await tester.pumpAndSettle();
    expect(find.text('انتهت الجلسة'), findsNothing);
    await tester.binding.setSurfaceSize(null);
  });
}
