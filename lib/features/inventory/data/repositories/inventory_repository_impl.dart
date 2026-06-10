import 'package:injectable/injectable.dart';
import 'package:smartcart/core/error/exceptions.dart';
import 'package:smartcart/features/inventory/data/datasources/inventory_local_datasource.dart';
import 'package:smartcart/features/inventory/domain/entities/inventory_item.dart';
import 'package:smartcart/features/inventory/domain/repositories/inventory_repository.dart';

@LazySingleton(as: InventoryRepository)
class InventoryRepositoryImpl implements InventoryRepository {
  final InventoryLocalDatasource _ds;
  InventoryRepositoryImpl(this._ds);

  @override
  Future<List<InventoryItemEntity>> getInventory() async {
    try {
      final rows = await _ds.watchInventoryWithProducts().first;
      return rows.map((r) => mapInventoryRow(r.inv, r.prod)).toList();
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Stream<List<InventoryItemEntity>> watchInventory() {
    return _ds.watchInventoryWithProducts().map(
          (rows) => rows.map((r) => mapInventoryRow(r.inv, r.prod)).toList(),
        );
  }

  @override
  Future<void> updateStock(int productId, int newStock) async {
    try {
      await _ds.upsertStock(productId, newStock);
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }
}
