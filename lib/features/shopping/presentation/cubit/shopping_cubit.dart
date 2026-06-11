import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:smartcart/core/domain/free_version_guard.dart';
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
    this._guard,
    this._repository,
  ) : super(ShoppingLoading());

  void loadLists() {
    emit(ShoppingLoading());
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
    _detailSub?.cancel();
    _detailSub = _getListById(listId).listen(
      (list) {
        if (!isClosed && list != null) emit(ShoppingDetailLoaded(list));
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

  Future<void> markPurchased(int itemId, {double? realPrice}) async {
    try {
      await _markPurchased(itemId, realPrice: realPrice);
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

  @override
  Future<void> close() {
    _listsSub?.cancel();
    _detailSub?.cancel();
    return super.close();
  }
}
