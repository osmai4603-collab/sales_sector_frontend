import 'package:flutter/material.dart';
import 'app/sales_app.dart';
import 'core/config/app_config.dart';
import 'core/di/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appConfig = AppConfig.fromEnvironment();
  await configureDependencies(appConfig: appConfig);
  runApp(const SalesApp());
}
