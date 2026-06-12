import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:smartcart/core/database/database.dart';
import 'package:smartcart/features/shopping/domain/entities/purchase_history_item.dart'
    as entity_item;
import 'package:smartcart/features/shopping/domain/entities/shopping_item.dart'
    as entity;
import 'package:smartcart/features/shopping/domain/entities/shopping_list.dart'
    as entity;

extension ShoppingListRowMapper on ShoppingList {
  entity.ShoppingListEntity toEntity({List<entity.ShoppingItemEntity> items = const []}) {
    return entity.ShoppingListEntity(
      id: id,
      name: name,
      type: type,
      budgetId: budgetId,
      status: status,
      estimatedTotal: estimatedTotal,
      realTotal: realTotal,
      targetDate: targetDate,
      createdAt: createdAt,
      completedAt: completedAt,
      items: items,
    );
  }
}

extension ShoppingItemRowMapper on ShoppingItem {
  entity.ShoppingItemEntity toEntity() {
    return entity.ShoppingItemEntity(
      id: id,
      listId: listId,
      productId: productId,
      productName: productName,
      category: category,
      estimatedPrice: estimatedPrice,
      realPrice: realPrice,
      quantityToBuy: quantityToBuy,
      quantityBought: quantityBought,
      unit: unit,
      isPurchased: isPurchased,
      isNeeded: isNeeded,
      notes: notes,
      purchasedAt: purchasedAt,
    );
  }
}

extension ShoppingListEntityMapper on entity.ShoppingListEntity {
  ShoppingListsCompanion toCompanion() {
    return ShoppingListsCompanion(
      id: id == null ? const Value.absent() : Value(id!),
      name: Value(name),
      type: Value(type),
      budgetId: Value(budgetId),
      status: Value(status),
      estimatedTotal: Value(estimatedTotal),
      realTotal: Value(realTotal),
      targetDate: Value(targetDate),
      createdAt: Value(createdAt),
      completedAt: Value(completedAt),
    );
  }
}

extension ShoppingItemEntityMapper on entity.ShoppingItemEntity {
  ShoppingItemsCompanion toCompanion() {
    return ShoppingItemsCompanion(
      id: id == null ? const Value.absent() : Value(id!),
      listId: Value(listId),
      productId: Value(productId),
      productName: Value(productName),
      category: Value(category),
      estimatedPrice: Value(estimatedPrice),
      realPrice: Value(realPrice),
      quantityToBuy: Value(quantityToBuy),
      quantityBought: Value(quantityBought),
      unit: Value(unit),
      isPurchased: Value(isPurchased),
      isNeeded: Value(isNeeded),
      notes: Value(notes),
      purchasedAt: Value(purchasedAt),
    );
  }
}

@lazySingleton
class ShoppingLocalDatasource {
  final AppDatabase _db;

  ShoppingLocalDatasource(this._db);

  Future<List<ShoppingList>> getActiveLists() {
    return (_db.select(_db.shoppingLists)
          ..where((t) => t.status.equals('active'))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  Stream<List<ShoppingList>> watchActiveLists() {
    return (_db.select(_db.shoppingLists)
          ..where((t) => t.status.equals('active'))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<ShoppingList?> getListById(int id) {
    return (_db.select(_db.shoppingLists)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Stream<ShoppingList?> watchListById(int id) {
    return (_db.select(_db.shoppingLists)..where((t) => t.id.equals(id)))
        .watchSingleOrNull();
  }

  Future<List<ShoppingItem>> getItemsForList(int listId) {
    return (_db.select(_db.shoppingItems)
          ..where((t) => t.listId.equals(listId))
          ..orderBy([(t) => OrderingTerm.asc(t.isPurchased)]))
        .get();
  }

  Stream<List<ShoppingItem>> watchItemsForList(int listId) {
    return (_db.select(_db.shoppingItems)
          ..where((t) => t.listId.equals(listId))
          ..orderBy([(t) => OrderingTerm.asc(t.isPurchased)]))
        .watch();
  }

  Future<int> insertList(ShoppingListsCompanion companion) {
    return _db.into(_db.shoppingLists).insert(companion);
  }

  Future<void> updateList(ShoppingListsCompanion companion) {
    return _db.update(_db.shoppingLists).replace(companion);
  }

  Future<int> insertItem(ShoppingItemsCompanion companion) {
    return _db.into(_db.shoppingItems).insert(companion);
  }

  Future<void> updateItem(ShoppingItemsCompanion companion) {
    return _db.update(_db.shoppingItems).replace(companion);
  }

  Future<ShoppingItem?> getItemById(int id) {
    return (_db.select(_db.shoppingItems)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> deleteItem(int id) {
    return (_db.delete(_db.shoppingItems)..where((t) => t.id.equals(id))).go();
  }

  Future<void> resetListItems(int listId) {
    return (_db.update(_db.shoppingItems)..where((t) => t.listId.equals(listId)))
        .write(const ShoppingItemsCompanion(
          isPurchased: Value(false),
          realPrice: Value(null),
          quantityBought: Value(null),
          purchasedAt: Value(null),
        ));
  }

  Future<void> deleteList(int id) async {
    await (_db.delete(_db.shoppingItems)..where((t) => t.listId.equals(id))).go();
    await (_db.delete(_db.shoppingLists)..where((t) => t.id.equals(id))).go();
  }

  Future<int> countActiveLists() async {
    final count = _db.shoppingLists.id.count();
    final query = _db.selectOnly(_db.shoppingLists)
      ..addColumns([count])
      ..where(_db.shoppingLists.status.equals('active'));
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  Future<void> savePurchaseHistory(
    int listId,
    String listName,
    double totalAmount,
    List<entity_item.PurchaseHistoryItemEntity> items,
  ) async {
    await _db.transaction(() async {
      final historyId = await _db.into(_db.purchaseHistory).insert(
        PurchaseHistoryCompanion.insert(
          listId: listId,
          listName: listName,
          totalAmount: totalAmount,
        ),
      );
      for (final item in items) {
        await _db.into(_db.purchaseHistoryItems).insert(
          PurchaseHistoryItemsCompanion.insert(
            purchaseHistoryId: historyId,
            productName: item.productName,
            category: item.category,
            quantityBought: item.quantityBought,
            realPrice: item.realPrice,
            lineTotal: item.lineTotal,
          ),
        );
      }
    });
  }

  Future<List<PurchaseHistoryData>> getPurchaseHistoryByList(int listId) {
    return (_db.select(_db.purchaseHistory)
          ..where((t) => t.listId.equals(listId))
          ..orderBy([(t) => OrderingTerm.desc(t.purchasedAt)]))
        .get();
  }

  Future<List<PurchaseHistoryData>> getAllPurchaseHistory() {
    return (_db.select(_db.purchaseHistory)
          ..orderBy([(t) => OrderingTerm.desc(t.purchasedAt)]))
        .get();
  }

  Future<List<PurchaseHistoryItem>> getPurchaseHistoryItems(int historyId) {
    return (_db.select(_db.purchaseHistoryItems)
          ..where((t) => t.purchaseHistoryId.equals(historyId)))
        .get();
  }

  Future<void> deletePurchaseHistory(int historyId) async {
    await _db.transaction(() async {
      await (_db.delete(_db.purchaseHistoryItems)
            ..where((t) => t.purchaseHistoryId.equals(historyId)))
          .go();
      await (_db.delete(_db.purchaseHistory)
            ..where((t) => t.id.equals(historyId)))
          .go();
    });
  }
}
