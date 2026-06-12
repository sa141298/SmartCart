import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartcart/core/di/injection.dart';
import 'package:smartcart/core/router/main_scaffold.dart';
import 'package:smartcart/features/budget/presentation/cubit/budget_cubit.dart';
import 'package:smartcart/features/budget/presentation/pages/budget_detail_page.dart';
import 'package:smartcart/features/budget/presentation/pages/budget_form_page.dart';
import 'package:smartcart/features/budget/presentation/pages/budgets_page.dart';
import 'package:smartcart/features/categories/presentation/pages/categories_page.dart';
import 'package:smartcart/features/categories/presentation/pages/category_form_page.dart';
import 'package:smartcart/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:smartcart/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:smartcart/features/inventory/presentation/cubit/inventory_cubit.dart';
import 'package:smartcart/features/inventory/presentation/pages/inventory_page.dart';
import 'package:smartcart/features/products/presentation/cubit/products_cubit.dart';
import 'package:smartcart/features/products/presentation/pages/product_form_page.dart';
import 'package:smartcart/features/products/presentation/pages/products_page.dart';
import 'package:smartcart/features/reports/presentation/cubit/reports_cubit.dart';
import 'package:smartcart/features/reports/presentation/pages/reports_page.dart';
import 'package:smartcart/features/shopping/domain/entities/purchase_history.dart';
import 'package:smartcart/features/shopping/presentation/cubit/shopping_cubit.dart';
import 'package:smartcart/features/shopping/presentation/pages/all_purchase_history_page.dart';
import 'package:smartcart/features/shopping/presentation/pages/purchase_detail_page.dart';
import 'package:smartcart/features/shopping/presentation/pages/purchase_history_page.dart';
import 'package:smartcart/features/shopping/presentation/pages/shopping_detail_page.dart';
import 'package:smartcart/features/shopping/presentation/pages/shopping_list_form_page.dart';
import 'package:smartcart/features/shopping/presentation/pages/shopping_lists_page.dart';
import 'package:smartcart/features/shopping/presentation/pages/shopping_mode_page.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createAppRouter() {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainScaffold(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, __) => BlocProvider(
                  create: (_) => getIt<DashboardCubit>(),
                  child: const DashboardPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/products',
                builder: (_, __) => BlocProvider(
                  create: (_) => getIt<ProductsCubit>()..loadProducts(),
                  child: const ProductsPage(),
                ),
                routes: [
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'new',
                    builder: (_, __) => BlocProvider(
                      create: (_) => getIt<ProductsCubit>(),
                      child: const ProductFormPage(),
                    ),
                  ),
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: ':id',
                    builder: (_, state) => BlocProvider(
                      create: (_) => getIt<ProductsCubit>(),
                      child: ProductFormPage(
                        productId: int.parse(state.pathParameters['id']!),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/shopping',
                builder: (_, __) => BlocProvider(
                  create: (_) => getIt<ShoppingCubit>(),
                  child: const ShoppingListsPage(),
                ),
                routes: [
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'new',
                    builder: (_, __) => BlocProvider(
                      create: (_) => getIt<ShoppingCubit>(),
                      child: const ShoppingListFormPage(),
                    ),
                  ),
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: ':id',
                    builder: (_, state) => BlocProvider(
                      create: (_) => getIt<ShoppingCubit>(),
                      child: ShoppingDetailPage(
                        listId: int.parse(state.pathParameters['id']!),
                      ),
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (_, state) => BlocProvider(
                          create: (_) => getIt<ShoppingCubit>(),
                          child: ShoppingListFormPage(
                            listId: int.parse(state.pathParameters['id']!),
                          ),
                        ),
                      ),
                      GoRoute(
                        parentNavigatorKey: _rootNavigatorKey,
                        path: 'compra',
                        builder: (_, state) {
                          final extra = state.extra as Map<String, dynamic>?;
                          return                           BlocProvider(
                            create: (_) => getIt<ShoppingCubit>(),
                            child: ShoppingModePage(
                              listId: int.parse(state.pathParameters['id']!),
                              budgetId: extra?['budgetId'] as int?,
                              budgetName: extra?['budgetName'] as String?,
                              budgetTotalAmount: extra?['budgetTotal'] as double?,
                            ),
                          );
                        },
                      ),
                      GoRoute(
                        parentNavigatorKey: _rootNavigatorKey,
                        path: 'history',
                        builder: (_, state) => BlocProvider(
                          create: (_) => getIt<ShoppingCubit>(),
                          child: PurchaseHistoryPage(
                            listId: int.parse(state.pathParameters['id']!),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/budget',
                builder: (_, __) => BlocProvider(
                  create: (_) => getIt<BudgetCubit>(),
                  child: const BudgetsPage(),
                ),
                routes: [
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'new',
                    builder: (_, __) => BlocProvider(
                      create: (_) => getIt<BudgetCubit>(),
                      child: const BudgetFormPage(),
                    ),
                  ),
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: ':id',
                    builder: (_, state) => BlocProvider(
                      create: (_) => getIt<BudgetCubit>(),
                      child: BudgetDetailPage(
                        budgetId: int.parse(state.pathParameters['id']!),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/reports',
                builder: (_, __) => BlocProvider(
                  create: (_) => getIt<ReportsCubit>(),
                  child: const ReportsPage(),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/inventory',
        builder: (_, __) => BlocProvider(
          create: (_) => getIt<InventoryCubit>(),
          child: const InventoryPage(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/categories',
        builder: (_, __) => const CategoriesPage(),
        routes: [
          GoRoute(
            path: 'new',
            builder: (_, __) => const CategoryFormPage(),
          ),
          GoRoute(
            path: ':id',
            builder: (_, state) => CategoryFormPage(
              categoryId: int.parse(state.pathParameters['id']!),
            ),
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/purchases',
        builder: (_, __) => BlocProvider(
          create: (_) => getIt<ShoppingCubit>(),
          child: const AllPurchaseHistoryPage(),
        ),
        routes: [
          GoRoute(
            path: ':purchaseId',
            builder: (_, state) {
              final extra = state.extra as PurchaseHistoryEntity?;
              if (extra != null) {
                return PurchaseDetailPage(purchase: extra);
              }
              return const Scaffold(
                body: Center(child: Text('Error: compra no encontrada')),
              );
            },
          ),
        ],
      ),
    ],
  );
}
