import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/constants/app_constants.dart';
import 'package:smartcart/core/di/injection.dart';
import 'package:smartcart/core/router/app_router.dart';
import 'package:smartcart/core/theme/app_theme.dart';
import 'package:smartcart/core/theme/cubit/theme_cubit.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_cubit.dart';

class SmartCartApp extends StatefulWidget {
  const SmartCartApp({super.key});

  @override
  State<SmartCartApp> createState() => _SmartCartAppState();
}

class _SmartCartAppState extends State<SmartCartApp> {
  late final _router = createAppRouter();

  @override
  void initState() {
    super.initState();
    getIt<ThemeCubit>();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<CategoryCubit>()..load()),
        BlocProvider(create: (_) => getIt<ThemeCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp.router(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
