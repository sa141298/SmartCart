import 'package:flutter/material.dart';
import 'package:smartcart/app.dart';
import 'package:smartcart/core/di/injection.dart';
import 'package:smartcart/core/utils/date_formatter.dart';
import 'package:smartcart/features/products/domain/repositories/product_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DateFormatter.initialize();
  await configureDependencies();
  await getIt<ProductRepository>().seedDefaults();
  runApp(const SmartCartApp());
}
