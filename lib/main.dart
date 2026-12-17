import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import 'app/sales_app.dart';
import 'core/config/app_config.dart';
import 'core/di/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appConfig = kReleaseMode
      ? AppConfig.fromEnvironment()
      : AppConfig.fromEnvironment(allowTestDefault: true);
  await configureDependencies(appConfig: appConfig);
  runApp(const SalesApp());
}
