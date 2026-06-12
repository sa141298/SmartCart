// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:smartcart/core/database/database.dart' as _i87;
import 'package:smartcart/core/domain/free_version_guard.dart' as _i161;
import 'package:smartcart/core/theme/cubit/theme_cubit.dart' as _i358;
import 'package:smartcart/features/budget/data/datasources/budget_local_datasource.dart'
    as _i209;
import 'package:smartcart/features/budget/data/repositories/budget_repository_impl.dart'
    as _i723;
import 'package:smartcart/features/budget/domain/repositories/budget_repository.dart'
    as _i897;
import 'package:smartcart/features/budget/domain/usecases/budget_usecases.dart'
    as _i89;
import 'package:smartcart/features/budget/presentation/cubit/budget_cubit.dart'
    as _i144;
import 'package:smartcart/features/categories/data/datasources/category_local_datasource.dart'
    as _i630;
import 'package:smartcart/features/categories/data/repositories/category_repository_impl.dart'
    as _i172;
import 'package:smartcart/features/categories/domain/repositories/category_repository.dart'
    as _i541;
import 'package:smartcart/features/categories/domain/usecases/category_usecases.dart'
    as _i940;
import 'package:smartcart/features/categories/presentation/cubit/category_cubit.dart'
    as _i647;
import 'package:smartcart/features/dashboard/presentation/cubit/dashboard_cubit.dart'
    as _i929;
import 'package:smartcart/features/inventory/data/datasources/inventory_local_datasource.dart'
    as _i121;
import 'package:smartcart/features/inventory/data/repositories/inventory_repository_impl.dart'
    as _i88;
import 'package:smartcart/features/inventory/domain/repositories/inventory_repository.dart'
    as _i158;
import 'package:smartcart/features/inventory/domain/usecases/inventory_usecases.dart'
    as _i381;
import 'package:smartcart/features/inventory/presentation/cubit/inventory_cubit.dart'
    as _i700;
import 'package:smartcart/features/products/data/datasources/product_local_datasource.dart'
    as _i820;
import 'package:smartcart/features/products/data/repositories/product_repository_impl.dart'
    as _i888;
import 'package:smartcart/features/products/domain/repositories/product_repository.dart'
    as _i311;
import 'package:smartcart/features/products/domain/usecases/delete_product.dart'
    as _i268;
import 'package:smartcart/features/products/domain/usecases/get_all_products.dart'
    as _i378;
import 'package:smartcart/features/products/domain/usecases/save_product.dart'
    as _i435;
import 'package:smartcart/features/products/domain/usecases/update_stock.dart'
    as _i330;
import 'package:smartcart/features/products/presentation/cubit/products_cubit.dart'
    as _i152;
import 'package:smartcart/features/reports/data/datasources/reports_local_datasource.dart'
    as _i919;
import 'package:smartcart/features/reports/data/repositories/reports_repository_impl.dart'
    as _i254;
import 'package:smartcart/features/reports/domain/repositories/reports_repository.dart'
    as _i730;
import 'package:smartcart/features/reports/domain/usecases/reports_usecases.dart'
    as _i150;
import 'package:smartcart/features/reports/presentation/cubit/reports_cubit.dart'
    as _i197;
import 'package:smartcart/features/shopping/data/datasources/shopping_local_datasource.dart'
    as _i484;
import 'package:smartcart/features/shopping/data/repositories/shopping_repository_impl.dart'
    as _i1014;
import 'package:smartcart/features/shopping/domain/repositories/shopping_repository.dart'
    as _i1057;
import 'package:smartcart/features/shopping/domain/usecases/shopping_usecases.dart'
    as _i486;
import 'package:smartcart/features/shopping/presentation/cubit/shopping_cubit.dart'
    as _i287;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    gh.lazySingleton<_i161.FreeVersionGuard>(() => _i161.FreeVersionGuard());
    gh.lazySingleton<_i358.ThemeCubit>(() => _i358.ThemeCubit());
    gh.lazySingleton<_i209.BudgetLocalDatasource>(
        () => _i209.BudgetLocalDatasource(gh<_i87.AppDatabase>()));
    gh.lazySingleton<_i630.CategoryLocalDatasource>(
        () => _i630.CategoryLocalDatasource(gh<_i87.AppDatabase>()));
    gh.lazySingleton<_i121.InventoryLocalDatasource>(
        () => _i121.InventoryLocalDatasource(gh<_i87.AppDatabase>()));
    gh.lazySingleton<_i820.ProductLocalDatasource>(
        () => _i820.ProductLocalDatasource(gh<_i87.AppDatabase>()));
    gh.lazySingleton<_i919.ReportsLocalDatasource>(
        () => _i919.ReportsLocalDatasource(gh<_i87.AppDatabase>()));
    gh.lazySingleton<_i484.ShoppingLocalDatasource>(
        () => _i484.ShoppingLocalDatasource(gh<_i87.AppDatabase>()));
    gh.lazySingleton<_i311.ProductRepository>(
        () => _i888.ProductRepositoryImpl(gh<_i820.ProductLocalDatasource>()));
    gh.lazySingleton<_i730.ReportsRepository>(
        () => _i254.ReportsRepositoryImpl(gh<_i919.ReportsLocalDatasource>()));
    gh.lazySingleton<_i150.GetMonthlySpending>(
        () => _i150.GetMonthlySpending(gh<_i730.ReportsRepository>()));
    gh.lazySingleton<_i150.GetCategoryBreakdown>(
        () => _i150.GetCategoryBreakdown(gh<_i730.ReportsRepository>()));
    gh.lazySingleton<_i150.GetPriceHistory>(
        () => _i150.GetPriceHistory(gh<_i730.ReportsRepository>()));
    gh.lazySingleton<_i158.InventoryRepository>(() =>
        _i88.InventoryRepositoryImpl(gh<_i121.InventoryLocalDatasource>()));
    gh.lazySingleton<_i1057.ShoppingRepository>(() =>
        _i1014.ShoppingRepositoryImpl(gh<_i484.ShoppingLocalDatasource>()));
    gh.lazySingleton<_i268.DeleteProduct>(
        () => _i268.DeleteProduct(gh<_i311.ProductRepository>()));
    gh.lazySingleton<_i378.GetAllProducts>(
        () => _i378.GetAllProducts(gh<_i311.ProductRepository>()));
    gh.lazySingleton<_i435.SaveProduct>(
        () => _i435.SaveProduct(gh<_i311.ProductRepository>()));
    gh.lazySingleton<_i330.UpdateStock>(
        () => _i330.UpdateStock(gh<_i311.ProductRepository>()));
    gh.factory<_i197.ReportsCubit>(() => _i197.ReportsCubit(
          gh<_i150.GetMonthlySpending>(),
          gh<_i150.GetCategoryBreakdown>(),
        ));
    gh.lazySingleton<_i541.CategoryRepository>(() =>
        _i172.CategoryRepositoryImpl(gh<_i630.CategoryLocalDatasource>()));
    gh.lazySingleton<_i381.GetInventory>(
        () => _i381.GetInventory(gh<_i158.InventoryRepository>()));
    gh.lazySingleton<_i381.UpdateInventoryStock>(
        () => _i381.UpdateInventoryStock(gh<_i158.InventoryRepository>()));
    gh.lazySingleton<_i381.GetRestockSuggestions>(
        () => _i381.GetRestockSuggestions(gh<_i158.InventoryRepository>()));
    gh.lazySingleton<_i940.GetCategories>(
        () => _i940.GetCategories(gh<_i541.CategoryRepository>()));
    gh.lazySingleton<_i940.CreateCategory>(
        () => _i940.CreateCategory(gh<_i541.CategoryRepository>()));
    gh.lazySingleton<_i940.UpdateCategory>(
        () => _i940.UpdateCategory(gh<_i541.CategoryRepository>()));
    gh.lazySingleton<_i940.DeleteCategory>(
        () => _i940.DeleteCategory(gh<_i541.CategoryRepository>()));
    gh.lazySingleton<_i486.GetActiveLists>(
        () => _i486.GetActiveLists(gh<_i1057.ShoppingRepository>()));
    gh.lazySingleton<_i486.CreateShoppingList>(
        () => _i486.CreateShoppingList(gh<_i1057.ShoppingRepository>()));
    gh.lazySingleton<_i486.AddItemToList>(
        () => _i486.AddItemToList(gh<_i1057.ShoppingRepository>()));
    gh.lazySingleton<_i486.MarkItemPurchased>(
        () => _i486.MarkItemPurchased(gh<_i1057.ShoppingRepository>()));
    gh.lazySingleton<_i486.DuplicateList>(
        () => _i486.DuplicateList(gh<_i1057.ShoppingRepository>()));
    gh.lazySingleton<_i486.CompleteShoppingList>(
        () => _i486.CompleteShoppingList(gh<_i1057.ShoppingRepository>()));
    gh.lazySingleton<_i486.UpdateShoppingList>(
        () => _i486.UpdateShoppingList(gh<_i1057.ShoppingRepository>()));
    gh.lazySingleton<_i486.GetShoppingListById>(
        () => _i486.GetShoppingListById(gh<_i1057.ShoppingRepository>()));
    gh.lazySingleton<_i486.DeleteShoppingList>(
        () => _i486.DeleteShoppingList(gh<_i1057.ShoppingRepository>()));
    gh.lazySingleton<_i486.UpdateShoppingItem>(
        () => _i486.UpdateShoppingItem(gh<_i1057.ShoppingRepository>()));
    gh.lazySingleton<_i486.DeleteShoppingItem>(
        () => _i486.DeleteShoppingItem(gh<_i1057.ShoppingRepository>()));
    gh.lazySingleton<_i486.SavePurchaseHistory>(
        () => _i486.SavePurchaseHistory(gh<_i1057.ShoppingRepository>()));
    gh.lazySingleton<_i486.GetPurchaseHistory>(
        () => _i486.GetPurchaseHistory(gh<_i1057.ShoppingRepository>()));
    gh.lazySingleton<_i486.GetAllPurchaseHistory>(
        () => _i486.GetAllPurchaseHistory(gh<_i1057.ShoppingRepository>()));
    gh.lazySingleton<_i486.DeletePurchaseHistory>(
        () => _i486.DeletePurchaseHistory(gh<_i1057.ShoppingRepository>()));
    gh.lazySingleton<_i897.BudgetRepository>(() => _i723.BudgetRepositoryImpl(
          gh<_i209.BudgetLocalDatasource>(),
          gh<_i1057.ShoppingRepository>(),
        ));
    gh.factory<_i287.ShoppingCubit>(() => _i287.ShoppingCubit(
          gh<_i486.GetActiveLists>(),
          gh<_i486.GetShoppingListById>(),
          gh<_i486.CreateShoppingList>(),
          gh<_i486.UpdateShoppingList>(),
          gh<_i486.AddItemToList>(),
          gh<_i486.MarkItemPurchased>(),
          gh<_i486.DuplicateList>(),
          gh<_i486.CompleteShoppingList>(),
          gh<_i486.DeleteShoppingList>(),
          gh<_i486.UpdateShoppingItem>(),
          gh<_i486.DeleteShoppingItem>(),
          gh<_i486.SavePurchaseHistory>(),
          gh<_i486.GetPurchaseHistory>(),
          gh<_i486.GetAllPurchaseHistory>(),
          gh<_i486.DeletePurchaseHistory>(),
          gh<_i161.FreeVersionGuard>(),
          gh<_i1057.ShoppingRepository>(),
        ));
    gh.factory<_i152.ProductsCubit>(() => _i152.ProductsCubit(
          gh<_i378.GetAllProducts>(),
          gh<_i435.SaveProduct>(),
          gh<_i268.DeleteProduct>(),
          gh<_i330.UpdateStock>(),
          gh<_i311.ProductRepository>(),
        ));
    gh.factory<_i700.InventoryCubit>(() => _i700.InventoryCubit(
          gh<_i381.GetInventory>(),
          gh<_i381.UpdateInventoryStock>(),
        ));
    gh.lazySingleton<_i89.GetBudgets>(
        () => _i89.GetBudgets(gh<_i897.BudgetRepository>()));
    gh.lazySingleton<_i89.CreateBudget>(
        () => _i89.CreateBudget(gh<_i897.BudgetRepository>()));
    gh.lazySingleton<_i89.GetBudgetSummary>(
        () => _i89.GetBudgetSummary(gh<_i897.BudgetRepository>()));
    gh.factory<_i144.BudgetCubit>(() => _i144.BudgetCubit(
          gh<_i89.GetBudgets>(),
          gh<_i89.CreateBudget>(),
          gh<_i89.GetBudgetSummary>(),
          gh<_i161.FreeVersionGuard>(),
          gh<_i897.BudgetRepository>(),
        ));
    gh.factory<_i929.DashboardCubit>(() => _i929.DashboardCubit(
          gh<_i897.BudgetRepository>(),
          gh<_i1057.ShoppingRepository>(),
          gh<_i381.GetRestockSuggestions>(),
        ));
    gh.factory<_i647.CategoryCubit>(() => _i647.CategoryCubit(
          gh<_i940.GetCategories>(),
          gh<_i940.CreateCategory>(),
          gh<_i940.UpdateCategory>(),
          gh<_i940.DeleteCategory>(),
        ));
    return this;
  }
}
