import 'dart:async';
import 'package:injectable/injectable.dart';
import 'package:smartcart/core/error/exceptions.dart';
import 'package:smartcart/features/budget/data/datasources/budget_local_datasource.dart';
import 'package:smartcart/features/budget/domain/entities/budget.dart';
import 'package:smartcart/features/budget/domain/entities/budget_summary.dart';
import 'package:smartcart/features/budget/domain/repositories/budget_repository.dart';
import 'package:smartcart/features/shopping/domain/repositories/shopping_repository.dart';

@LazySingleton(as: BudgetRepository)
class BudgetRepositoryImpl implements BudgetRepository {
  final BudgetLocalDatasource _ds;
  final ShoppingRepository _shoppingRepo;

  BudgetRepositoryImpl(this._ds, this._shoppingRepo);

  @override
  Future<List<BudgetEntity>> getBudgets() async {
    try {
      final rows = await _ds.watchBudgets().first.timeout(
        const Duration(seconds: 10),
        onTimeout: () => [],
      );
      return rows.map((r) => r.toEntity()).toList();
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Stream<List<BudgetEntity>> watchBudgets() {
    return _ds.watchBudgets().map((rows) => rows.map((r) => r.toEntity()).toList());
  }

  @override
  Future<BudgetEntity?> getBudgetById(int id) async {
    final row = await _ds.getBudgetById(id);
    return row?.toEntity();
  }

  @override
  Future<int> createBudget(BudgetEntity budget) async {
    try {
      return _ds.insertBudget(budget.toCompanion());
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Future<void> updateBudget(BudgetEntity budget) async {
    try {
      await _ds.updateBudget(budget.toCompanion());
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Future<BudgetSummary> getBudgetSummary(int budgetId) async {
    final budget = await getBudgetById(budgetId);
    if (budget == null) throw const DatabaseException(message: 'Presupuesto no encontrado');
    final ids = await _ds.getShoppingListIdsByBudgetId(budgetId);
    final lists = <dynamic>[];
    for (final id in ids) {
      final list = await _shoppingRepo.getListById(id);
      if (list != null) lists.add(list);
    }
    return BudgetSummary(budget: budget, shoppingLists: lists.cast());
  }

  @override
  Stream<BudgetSummary> watchBudgetSummary(int budgetId) {
    return _ds.watchBudgets().asyncMap((_) async {
      final budget = await getBudgetById(budgetId);
      if (budget == null) {
        throw const DatabaseException(message: 'Presupuesto no encontrado');
      }
      final ids = await _ds.getShoppingListIdsByBudgetId(budgetId);
      final lists = <dynamic>[];
      for (final id in ids) {
        final list = await _shoppingRepo.getListById(id);
        if (list != null) lists.add(list);
      }
      return BudgetSummary(budget: budget, shoppingLists: lists.cast());
    });
  }

  @override
  Future<int> countActiveBudgets() => _ds.countActiveBudgets();
}
