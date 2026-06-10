import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:smartcart/core/database/database.dart';

import 'injection.config.dart';

final getIt = GetIt.instance;

@InjectableInit()
Future<void> configureDependencies() async {
  getIt.registerSingleton<AppDatabase>(AppDatabase());
  getIt.init();
}
