import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:smartcart/core/database/database.dart';
import 'package:smartcart/features/budget/domain/entities/budget.dart' as entity;

extension BudgetRowMapper on Budget {
  entity.BudgetEntity toEntity() => entity.BudgetEntity(
        id: id,
        name: name,
        totalAmount: totalAmount,
        period: period,
        startDate: startDate,
        endDate: endDate,
        status: status,
        createdAt: createdAt,
      );
}

extension BudgetEntityMapper on entity.BudgetEntity {
  BudgetsCompanion toCompanion() => BudgetsCompanion(
        id: id == null ? const Value.absent() : Value(id!),
        name: Value(name),
        totalAmount: Value(totalAmount),
        period: Value(period),
        startDate: Value(startDate),
        endDate: Value(endDate),
        status: Value(status),
        createdAt: Value(createdAt),
      );
}

@lazySingleton
class BudgetLocalDatasource {
  final AppDatabase _db;
  BudgetLocalDatasource(this._db);

  Stream<List<Budget>> watchBudgets() {
    return (_db.select(_db.budgets)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<Budget?> getBudgetById(int id) {
    return (_db.select(_db.budgets)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> insertBudget(BudgetsCompanion c) =>
      _db.into(_db.budgets).insert(c);

  Future<void> updateBudget(BudgetsCompanion c) =>
      _db.update(_db.budgets).replace(c);

  Future<List<int>> getShoppingListIdsByBudgetId(int budgetId) async {
    final rows = await (_db.select(_db.shoppingLists)
          ..where((t) => t.budgetId.equals(budgetId)))
        .get();
    return rows.map((r) => r.id).toList();
  }

  Future<int> countActiveBudgets() async {
    final count = _db.budgets.id.count();
    final q = _db.selectOnly(_db.budgets)
      ..addColumns([count])
      ..where(_db.budgets.status.equals('active'));
    return q.getSingle().then((r) => r.read(count) ?? 0);
  }
}
