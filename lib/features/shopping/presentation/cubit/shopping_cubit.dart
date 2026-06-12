import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:smartcart/core/domain/free_version_guard.dart';
import 'package:smartcart/features/shopping/domain/entities/purchase_history.dart';
import 'package:smartcart/features/shopping/domain/entities/purchase_history_item.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_item.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_list.dart';
import 'package:smartcart/features/shopping/domain/repositories/shopping_repository.dart';
import 'package:smartcart/features/shopping/domain/usecases/shopping_usecases.dart';
import 'package:smartcart/features/shopping/presentation/cubit/shopping_state.dart';

@injectable
class ShoppingCubit extends Cubit<ShoppingState> {
  final GetActiveLists _getActiveLists;
  final GetShoppingListById _getListById;
  final CreateShoppingList _createList;
  final UpdateShoppingList _updateList;
  final AddItemToList _addItem;
  final MarkItemPurchased _markPurchased;
  final DuplicateList _duplicateList;
  final CompleteShoppingList _completeList;
  final DeleteShoppingList _deleteList;
  final UpdateShoppingItem _updateItem;
  final DeleteShoppingItem _deleteItem;
  final SavePurchaseHistory _savePurchaseHistory;
  final GetPurchaseHistory _getPurchaseHistory;
  final GetAllPurchaseHistory _getAllPurchaseHistory;
  final DeletePurchaseHistory _deletePurchaseHistory;
  final FreeVersionGuard _guard;
  final ShoppingRepository _repository;

  StreamSubscription<List<ShoppingListEntity>>? _listsSub;
  StreamSubscription<ShoppingListEntity?>? _detailSub;

  ShoppingCubit(
    this._getActiveLists,
    this._getListById,
    this._createList,
    this._updateList,
    this._addItem,
    this._markPurchased,
    this._duplicateList,
    this._completeList,
    this._deleteList,
    this._updateItem,
    this._deleteItem,
    this._savePurchaseHistory,
    this._getPurchaseHistory,
    this._getAllPurchaseHistory,
    this._deletePurchaseHistory,
    this._guard,
    this._repository,
  ) : super(ShoppingLoading());

  void loadLists() {
    emit(ShoppingLoading());
    _detailSub?.cancel();
    _listsSub?.cancel();
    _listsSub = _getActiveLists().listen(
      (lists) {
        if (!isClosed) emit(ShoppingListsLoaded(lists));
      },
      onError: (Object e) {
        if (!isClosed) emit(ShoppingError(e.toString()));
      },
    );
  }

  void loadDetail(int listId) {
    emit(ShoppingLoading());
    _listsSub?.cancel();
    _detailSub?.cancel();
    _detailSub = _getListById(listId).listen(
      (list) {
        if (!isClosed) {
          if (list != null) {
            emit(ShoppingDetailLoaded(list));
          } else {
            emit(const ShoppingError('Lista no encontrada'));
          }
        }
      },
      onError: (Object e) {
        if (!isClosed) emit(ShoppingError(e.toString()));
      },
    );
  }

  Future<bool> createList(ShoppingListEntity list) async {
    final canCreate = await _guard.canCreateList(_repository);
    if (!canCreate) {
      if (!isClosed) {
        emit(const ShoppingLimitReached(
          'Límite alcanzado: máximo 3 listas activas en la versión gratuita.',
        ));
      }
      return false;
    }
    try {
      await _createList(list);
      return true;
    } catch (e) {
      if (!isClosed) emit(ShoppingError(e.toString()));
      return false;
    }
  }

  Future<bool> updateList(ShoppingListEntity list) async {
    try {
      await _updateList(list);
      return true;
    } catch (e) {
      if (!isClosed) emit(ShoppingError(e.toString()));
      return false;
    }
  }

  Future<void> addItem(ShoppingItemEntity item) async {
    try {
      await _addItem(item);
    } catch (e) {
      if (!isClosed) emit(ShoppingError(e.toString()));
    }
  }

  Future<void> markPurchased(int itemId, {double? realPrice, int? quantityBought}) async {
    try {
      await _markPurchased(itemId, realPrice: realPrice, quantityBought: quantityBought);
    } catch (e) {
      if (!isClosed) emit(ShoppingError(e.toString()));
    }
  }

  Future<void> duplicate(int listId) async {
    try {
      await _duplicateList(listId);
    } catch (e) {
      if (!isClosed) emit(ShoppingError(e.toString()));
    }
  }

  Future<void> complete(int listId) async {
    try {
      await _completeList(listId);
    } catch (e) {
      if (!isClosed) emit(ShoppingError(e.toString()));
    }
  }

  Future<void> deleteList(int listId) async {
    try {
      await _deleteList(listId);
    } catch (e) {
      if (!isClosed) emit(ShoppingError(e.toString()));
    }
  }

  Future<void> updateItem(ShoppingItemEntity item) async {
    try {
      await _updateItem(item);
    } catch (e) {
      if (!isClosed) emit(ShoppingError(e.toString()));
    }
  }

  Future<void> deleteItem(int itemId) async {
    try {
      await _deleteItem(itemId);
    } catch (e) {
      if (!isClosed) emit(ShoppingError(e.toString()));
    }
  }

  Future<void> savePurchaseHistory(int listId, String listName, double totalAmount, List<PurchaseHistoryItemEntity> items) async {
    try {
      await _savePurchaseHistory(listId, listName, totalAmount, items);
    } catch (e) {
      if (!isClosed) emit(ShoppingError(e.toString()));
    }
  }

  Future<List<PurchaseHistoryEntity>> getPurchaseHistory(int listId) async {
    try {
      return await _getPurchaseHistory(listId);
    } catch (e) {
      if (!isClosed) emit(ShoppingError(e.toString()));
      return [];
    }
  }

  Future<List<PurchaseHistoryEntity>> getAllPurchaseHistory() async {
    try {
      return await _getAllPurchaseHistory();
    } catch (e) {
      if (!isClosed) emit(ShoppingError(e.toString()));
      return [];
    }
  }

  Future<void> deletePurchaseHistory(int historyId) async {
    try {
      await _deletePurchaseHistory(historyId);
    } catch (e) {
      if (!isClosed) emit(ShoppingError(e.toString()));
    }
  }

  Future<void> upsertListItem({
    required int listId,
    required int? productId,
    required String productName,
    required String category,
    required double estimatedPrice,
    required String unit,
    required int quantity,
  }) async {
    try {
      final state = this.state;
      if (state is! ShoppingDetailLoaded) return;

      final existing = state.list.items.cast<ShoppingItemEntity?>().firstWhere(
        (item) => item!.productId != null && item.productId == productId,
        orElse: () => null,
      );

      if (quantity <= 0 && existing != null) {
        await _deleteItem(existing.id!);
      } else if (existing != null) {
        await _updateItem(existing.copyWith(
          quantityToBuy: quantity,
          estimatedPrice: estimatedPrice,
          unit: unit,
        ));
      } else if (quantity > 0 && productId != null) {
        final item = ShoppingItemEntity(
          listId: listId,
          productId: productId,
          productName: productName,
          category: category,
          estimatedPrice: estimatedPrice,
          quantityToBuy: quantity,
          unit: unit,
          isPurchased: false,
          isNeeded: true,
        );
        await _addItem(item);
      }
    } catch (e) {
      if (!isClosed) emit(ShoppingError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _listsSub?.cancel();
    _detailSub?.cancel();
    return super.close();
  }
}
