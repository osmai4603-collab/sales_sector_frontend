import 'package:flutter/material.dart';

import 'app/sales_app.dart';
import 'core/di/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const SalesApp());
}
