import 'package:injectable/injectable.dart';
import 'package:smartcart/features/budget/domain/entities/budget.dart';
import 'package:smartcart/features/budget/domain/entities/budget_summary.dart';
import 'package:smartcart/features/budget/domain/repositories/budget_repository.dart';

@lazySingleton
class GetBudgets {
  final BudgetRepository _repo;
  GetBudgets(this._repo);
  Stream<List<BudgetEntity>> call() => _repo.watchBudgets();
}

@lazySingleton
class CreateBudget {
  final BudgetRepository _repo;
  CreateBudget(this._repo);
  Future<int> call(BudgetEntity budget) => _repo.createBudget(budget);
}

@lazySingleton
class GetBudgetSummary {
  final BudgetRepository _repo;
  GetBudgetSummary(this._repo);
  Stream<BudgetSummary> call(int id) => _repo.watchBudgetSummary(id);
}
