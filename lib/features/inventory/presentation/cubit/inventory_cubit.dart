import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:smartcart/features/inventory/domain/usecases/inventory_usecases.dart';
import 'package:smartcart/features/inventory/presentation/cubit/inventory_state.dart';

@injectable
class InventoryCubit extends Cubit<InventoryState> {
  final GetInventory _getInventory;
  final UpdateInventoryStock _updateStock;
  StreamSubscription? _sub;

  InventoryCubit(this._getInventory, this._updateStock) : super(InventoryLoading());

  void load() {
    emit(InventoryLoading());
    _sub?.cancel();
    _sub = _getInventory().listen(
      (items) {
        if (!isClosed) emit(InventoryLoaded(items));
      },
      onError: (Object e) {
        if (!isClosed) emit(InventoryError(e.toString()));
      },
    );
  }

  Future<void> adjustStock(int productId, int newStock) async {
    try {
      await _updateStock(productId, newStock);
    } catch (e) {
      if (!isClosed) emit(InventoryError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
