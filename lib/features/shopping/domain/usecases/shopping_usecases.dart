import 'package:injectable/injectable.dart';
import 'package:smartcart/features/shopping/domain/entities/purchase_history.dart';
import 'package:smartcart/features/shopping/domain/entities/purchase_history_item.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_item.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_list.dart';
import 'package:smartcart/features/shopping/domain/repositories/shopping_repository.dart';

@lazySingleton
class GetActiveLists {
  final ShoppingRepository _repository;
  GetActiveLists(this._repository);
  Stream<List<ShoppingListEntity>> call() => _repository.watchActiveLists();
}

@lazySingleton
class CreateShoppingList {
  final ShoppingRepository _repository;
  CreateShoppingList(this._repository);
  Future<int> call(ShoppingListEntity list) => _repository.createList(list);
}

@lazySingleton
class AddItemToList {
  final ShoppingRepository _repository;
  AddItemToList(this._repository);
  Future<int> call(ShoppingItemEntity item) => _repository.addItem(item);
}

@lazySingleton
class MarkItemPurchased {
  final ShoppingRepository _repository;
  MarkItemPurchased(this._repository);
  Future<void> call(int itemId, {double? realPrice, int? quantityBought}) =>
      _repository.markItemPurchased(itemId, realPrice: realPrice, quantityBought: quantityBought);
}

@lazySingleton
class DuplicateList {
  final ShoppingRepository _repository;
  DuplicateList(this._repository);
  Future<int> call(int listId) => _repository.duplicateList(listId);
}

@lazySingleton
class CompleteShoppingList {
  final ShoppingRepository _repository;
  CompleteShoppingList(this._repository);
  Future<void> call(int listId) => _repository.completeList(listId);
}

@lazySingleton
class UpdateShoppingList {
  final ShoppingRepository _repository;
  UpdateShoppingList(this._repository);
  Future<void> call(ShoppingListEntity list) => _repository.updateList(list);
}

@lazySingleton
class GetShoppingListById {
  final ShoppingRepository _repository;
  GetShoppingListById(this._repository);
  Stream<ShoppingListEntity?> call(int id) => _repository.watchListById(id);
}

@lazySingleton
class DeleteShoppingList {
  final ShoppingRepository _repository;
  DeleteShoppingList(this._repository);
  Future<void> call(int listId) => _repository.deleteList(listId);
}

@lazySingleton
class UpdateShoppingItem {
  final ShoppingRepository _repository;
  UpdateShoppingItem(this._repository);
  Future<void> call(ShoppingItemEntity item) => _repository.updateItem(item);
}

@lazySingleton
class DeleteShoppingItem {
  final ShoppingRepository _repository;
  DeleteShoppingItem(this._repository);
  Future<void> call(int itemId) => _repository.deleteItem(itemId);
}

@lazySingleton
class SavePurchaseHistory {
  final ShoppingRepository _repository;
  SavePurchaseHistory(this._repository);
  Future<void> call(int listId, String listName, double totalAmount, List<PurchaseHistoryItemEntity> items) =>
      _repository.savePurchaseHistory(listId, listName, totalAmount, items);
}

@lazySingleton
class GetPurchaseHistory {
  final ShoppingRepository _repository;
  GetPurchaseHistory(this._repository);
  Future<List<PurchaseHistoryEntity>> call(int listId) =>
      _repository.getPurchaseHistory(listId);
}

@lazySingleton
class GetAllPurchaseHistory {
  final ShoppingRepository _repository;
  GetAllPurchaseHistory(this._repository);
  Future<List<PurchaseHistoryEntity>> call() =>
      _repository.getAllPurchaseHistory();
}

@lazySingleton
class DeletePurchaseHistory {
  final ShoppingRepository _repository;
  DeletePurchaseHistory(this._repository);
  Future<void> call(int historyId) =>
      _repository.deletePurchaseHistory(historyId);
}
