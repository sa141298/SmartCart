import 'package:smartcart/features/shopping/domain/entities/purchase_history.dart';
import 'package:smartcart/features/shopping/domain/entities/purchase_history_item.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_item.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_list.dart';

abstract class ShoppingRepository {
  Future<List<ShoppingListEntity>> getActiveLists();
  Stream<List<ShoppingListEntity>> watchActiveLists();
  Future<ShoppingListEntity?> getListById(int id);
  Stream<ShoppingListEntity?> watchListById(int id);
  Future<int> createList(ShoppingListEntity list);
  Future<void> updateList(ShoppingListEntity list);
  Future<int> addItem(ShoppingItemEntity item);
  Future<void> updateItem(ShoppingItemEntity item);
  Future<void> deleteItem(int id);
  Future<void> markItemPurchased(int itemId, {double? realPrice, int? quantityBought});
  Future<int> duplicateList(int listId);
  Future<void> completeList(int listId);
  Future<void> resetList(int listId);
  Future<void> deleteList(int listId);
  Future<int> countActiveLists();
  Future<void> savePurchaseHistory(int listId, String listName, double totalAmount, List<PurchaseHistoryItemEntity> items);
  Future<List<PurchaseHistoryEntity>> getPurchaseHistory(int listId);
  Future<List<PurchaseHistoryEntity>> getAllPurchaseHistory();
  Future<void> deletePurchaseHistory(int historyId);
}
