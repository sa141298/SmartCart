import 'package:injectable/injectable.dart';
import 'package:smartcart/core/constants/app_constants.dart';
import 'package:smartcart/features/budget/domain/repositories/budget_repository.dart';
import 'package:smartcart/features/shopping/domain/repositories/shopping_repository.dart';

@lazySingleton
class FreeVersionGuard {
  Future<bool> canCreateBudget(BudgetRepository repo) async {
    final active = await repo.countActiveBudgets();
    return active < AppConstants.maxActiveBudgets;
  }

  Future<bool> canCreateList(ShoppingRepository repo) async {
    final active = await repo.countActiveLists();
    return active < AppConstants.maxActiveLists;
  }
}
