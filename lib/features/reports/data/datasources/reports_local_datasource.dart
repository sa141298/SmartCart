import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:smartcart/core/database/database.dart';
import 'package:smartcart/features/reports/domain/entities/report_entities.dart';

@lazySingleton
class ReportsLocalDatasource {
  final AppDatabase _db;
  ReportsLocalDatasource(this._db);

  Future<List<MonthlyReportEntity>> getMonthlySpending({int months = 6}) async {
    final now = DateTime.now();
    final results = <MonthlyReportEntity>[];
    for (var i = months - 1; i >= 0; i--) {
      final date = DateTime(now.year, now.month - i, 1);
      final start = DateTime(date.year, date.month, 1);
      final end = DateTime(date.year, date.month + 1, 0, 23, 59, 59);

      final lists = await (_db.select(_db.shoppingLists)
            ..where((t) =>
                t.createdAt.isBetweenValues(start, end) &
                t.status.equals('completed')))
          .get();
      final listIds = lists.map((l) => l.id).toList();

      double total = 0;
      int count = 0;
      for (final listId in listIds) {
        final items = await (_db.select(_db.shoppingItems)
              ..where((t) => t.listId.equals(listId)))
            .get();
        for (final item in items) {
          total += (item.isPurchased ? (item.realPrice ?? item.estimatedPrice) : item.estimatedPrice) *
              (item.quantityBought ?? item.quantityToBuy);
          count++;
        }
      }
      results.add(MonthlyReportEntity(
        month: date.month,
        year: date.year,
        totalSpent: total,
        purchaseCount: count,
      ));
    }
    return results;
  }

  Future<List<CategoryBreakdownEntity>> getCategoryBreakdown() async {
    final lists = await (_db.select(_db.shoppingLists)
          ..where((t) => t.status.equals('completed')))
        .get();
    final map = <String, double>{};
    for (final list in lists) {
      final rows = await (_db.select(_db.shoppingItems)
            ..where((t) => t.listId.equals(list.id))
            ..where((t) => t.isPurchased.equals(true)))
          .get();
      for (final item in rows) {
        final cat = item.category;
        map[cat] = (map[cat] ?? 0) +
            (item.realPrice ?? item.estimatedPrice) *
                (item.quantityBought ?? item.quantityToBuy);
      }
    }
    return map.entries
        .map((e) => CategoryBreakdownEntity(category: e.key, amount: e.value))
        .toList();
  }

  Future<List<PriceHistoryEntity>> getPriceHistory(int productId) async {
    final rows = await (_db.select(_db.priceHistory)
          ..where((t) => t.productId.equals(productId))
          ..orderBy([(t) => OrderingTerm.asc(t.recordedAt)]))
        .get();
    final product = await (_db.select(_db.products)
          ..where((t) => t.id.equals(productId)))
        .getSingleOrNull();
    return rows
        .map(
          (r) => PriceHistoryEntity(
            productId: productId,
            productName: product?.name ?? 'Producto',
            price: r.price,
            recordedAt: r.recordedAt,
          ),
        )
        .toList();
  }
}
