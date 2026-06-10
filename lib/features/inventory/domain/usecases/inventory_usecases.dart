import 'package:injectable/injectable.dart';
import 'package:smartcart/features/inventory/domain/entities/inventory_item.dart';
import 'package:smartcart/features/inventory/domain/repositories/inventory_repository.dart';

@lazySingleton
class GetInventory {
  final InventoryRepository _repo;
  GetInventory(this._repo);
  Stream<List<InventoryItemEntity>> call() => _repo.watchInventory();
}

@lazySingleton
class UpdateInventoryStock {
  final InventoryRepository _repo;
  UpdateInventoryStock(this._repo);
  Future<void> call(int productId, int newStock) =>
      _repo.updateStock(productId, newStock);
}

@lazySingleton
class GetRestockSuggestions {
  final InventoryRepository _repo;
  GetRestockSuggestions(this._repo);

  Stream<List<InventoryItemEntity>> call() {
    return _repo.watchInventory().map(
          (items) => items.where((i) => i.needsRestock).toList()
            ..sort((a, b) => a.currentStock.compareTo(b.currentStock)),
        );
  }
}
