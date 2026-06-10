import 'package:smartcart/features/inventory/domain/entities/inventory_item.dart';

abstract class InventoryRepository {
  Future<List<InventoryItemEntity>> getInventory();
  Stream<List<InventoryItemEntity>> watchInventory();
  Future<void> updateStock(int productId, int newStock);
}
