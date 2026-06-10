import 'package:smartcart/features/budget/domain/entities/budget.dart';
import 'package:smartcart/features/budget/domain/entities/budget_summary.dart';

abstract class BudgetRepository {
  Future<List<BudgetEntity>> getBudgets();
  Stream<List<BudgetEntity>> watchBudgets();
  Future<BudgetEntity?> getBudgetById(int id);
  Future<int> createBudget(BudgetEntity budget);
  Future<void> updateBudget(BudgetEntity budget);
  Future<BudgetSummary> getBudgetSummary(int budgetId);
  Stream<BudgetSummary> watchBudgetSummary(int budgetId);
  Future<int> countActiveBudgets();
}
