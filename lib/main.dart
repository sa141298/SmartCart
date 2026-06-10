import 'package:flutter/material.dart';
import 'package:smartcart/app.dart';
import 'package:smartcart/core/di/injection.dart';
import 'package:smartcart/core/utils/date_formatter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DateFormatter.initialize();
  await configureDependencies();
  runApp(const SmartCartApp());
}
