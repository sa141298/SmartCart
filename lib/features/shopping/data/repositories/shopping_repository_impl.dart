import 'package:injectable/injectable.dart';
import 'package:smartcart/core/database/database.dart';
import 'package:smartcart/core/error/exceptions.dart';
import 'package:smartcart/features/shopping/data/datasources/shopping_local_datasource.dart';
import 'package:smartcart/features/shopping/domain/entities/purchase_history.dart';
import 'package:smartcart/features/shopping/domain/entities/purchase_history_item.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_item.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_list.dart';
import 'package:smartcart/features/shopping/domain/repositories/shopping_repository.dart';

@LazySingleton(as: ShoppingRepository)
class ShoppingRepositoryImpl implements ShoppingRepository {
  final ShoppingLocalDatasource _datasource;

  ShoppingRepositoryImpl(this._datasource);

  Future<ShoppingListEntity> _mapListWithItems(ShoppingList row) async {
    final items = await _datasource.getItemsForList(row.id);
    return row.toEntity(
      items: items.map((i) => i.toEntity()).toList(),
    );
  }

  @override
  Future<List<ShoppingListEntity>> getActiveLists() async {
    try {
      final rows = await _datasource.getActiveLists();
      return Future.wait(rows.map(_mapListWithItems));
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Stream<List<ShoppingListEntity>> watchActiveLists() {
    return _datasource.watchActiveLists().asyncMap((rows) async {
      return Future.wait(rows.map(_mapListWithItems));
    });
  }

  @override
  Future<ShoppingListEntity?> getListById(int id) async {
    try {
      final row = await _datasource.getListById(id);
      if (row == null) return null;
      return _mapListWithItems(row);
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Stream<ShoppingListEntity?> watchListById(int id) {
    return _datasource.watchListById(id).asyncMap((row) async {
      if (row == null) return null;
      return _mapListWithItems(row);
    });
  }

  @override
  Future<int> createList(ShoppingListEntity list) async {
    try {
      return _datasource.insertList(list.toCompanion());
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Future<void> updateList(ShoppingListEntity list) async {
    try {
      await _datasource.updateList(list.toCompanion());
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Future<int> addItem(ShoppingItemEntity item) async {
    try {
      final id = await _datasource.insertItem(item.toCompanion());
      await _recalculateTotals(item.listId);
      return id;
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Future<void> updateItem(ShoppingItemEntity item) async {
    try {
      await _datasource.updateItem(item.toCompanion());
      await _recalculateTotals(item.listId);
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Future<void> deleteItem(int id) async {
    try {
      final row = await _datasource.getItemById(id);
      await _datasource.deleteItem(id);
      if (row != null) await _recalculateTotals(row.listId);
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Future<void> markItemPurchased(
    int itemId, {
    double? realPrice,
    int? quantityBought,
  }) async {
    try {
      final allLists = await _datasource.getActiveLists();
      ShoppingItemEntity? target;
      for (final list in allLists) {
        final items = await _datasource.getItemsForList(list.id);
        for (final item in items) {
          if (item.id == itemId) {
            target = item.toEntity();
            break;
          }
        }
        if (target != null) break;
      }
      if (target == null) return;

      final updated = target.copyWith(
        isPurchased: true,
        realPrice: realPrice ?? target.estimatedPrice,
        quantityBought: quantityBought ?? target.quantityToBuy,
        purchasedAt: DateTime.now(),
      );
      await _datasource.updateItem(updated.toCompanion());
      await _recalculateTotals(target.listId);
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Future<int> duplicateList(int listId) async {
    try {
      final original = await getListById(listId);
      if (original == null) throw const DatabaseException(message: 'Lista no encontrada');

      final newId = await createList(
        ShoppingListEntity(
          name: '${original.name} (copia)',
          type: original.type,
          budgetId: original.budgetId,
          status: 'active',
          estimatedTotal: original.estimatedTotal,
          realTotal: 0,
          targetDate: original.targetDate,
          createdAt: DateTime.now(),
        ),
      );

      for (final item in original.items) {
        await addItem(
          item.copyWith(
            id: null,
            listId: newId,
            isPurchased: false,
            realPrice: null,
            quantityBought: null,
            purchasedAt: null,
          ),
        );
      }
      return newId;
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Future<void> completeList(int listId) async {
    try {
      final list = await getListById(listId);
      if (list == null) return;
      await updateList(
        list.copyWith(
          status: 'completed',
          completedAt: DateTime.now(),
          realTotal: list.items
              .where((i) => i.isPurchased)
              .fold<double>(0.0, (sum, i) => sum + i.lineTotal),
        ),
      );
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Future<void> resetList(int listId) async {
    try {
      await _datasource.resetListItems(listId);
      final list = await getListById(listId);
      if (list == null) return;
      await updateList(list.copyWith(
        status: 'active',
        completedAt: null,
        realTotal: 0,
      ));
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Future<void> deleteList(int listId) async {
    try {
      await _datasource.deleteList(listId);
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Future<int> countActiveLists() => _datasource.countActiveLists();

  Future<void> _recalculateTotals(int listId) async {
    final list = await getListById(listId);
    if (list == null) return;
    final estimated = list.items.fold(
      0.0,
      (sum, i) => sum + i.estimatedPrice * i.quantityToBuy,
    );
    final real = list.items
        .where((i) => i.isPurchased)
        .fold(0.0, (sum, i) => sum + i.lineTotal);
    await updateList(
      list.copyWith(estimatedTotal: estimated, realTotal: real),
    );
  }

  @override
  Future<void> savePurchaseHistory(
    int listId,
    String listName,
    double totalAmount,
    List<PurchaseHistoryItemEntity> items,
  ) async {
    try {
      await _datasource.savePurchaseHistory(listId, listName, totalAmount, items);
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Future<List<PurchaseHistoryEntity>> getPurchaseHistory(int listId) async {
    try {
      final rows = await _datasource.getPurchaseHistoryByList(listId);
      return _mapPurchaseHistory(rows);
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Future<List<PurchaseHistoryEntity>> getAllPurchaseHistory() async {
    try {
      final rows = await _datasource.getAllPurchaseHistory();
      return _mapPurchaseHistory(rows);
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  Future<List<PurchaseHistoryEntity>> _mapPurchaseHistory(List<PurchaseHistoryData> rows) async {
    final result = <PurchaseHistoryEntity>[];
    for (final row in rows) {
      final items = await _datasource.getPurchaseHistoryItems(row.id);
      result.add(PurchaseHistoryEntity(
        id: row.id,
        listId: row.listId,
        listName: row.listName,
        totalAmount: row.totalAmount,
        purchasedAt: row.purchasedAt,
        items: items
            .map((i) => PurchaseHistoryItemEntity(
                  id: i.id,
                  purchaseHistoryId: i.purchaseHistoryId,
                  productName: i.productName,
                  category: i.category,
                  quantityBought: i.quantityBought,
                  realPrice: i.realPrice,
                  lineTotal: i.lineTotal,
                ))
            .toList(),
      ));
    }
    return result;
  }

  @override
  Future<void> deletePurchaseHistory(int historyId) async {
    try {
      await _datasource.deletePurchaseHistory(historyId);
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }
}
