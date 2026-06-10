import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:smartcart/core/database/database.dart';
import 'package:smartcart/features/inventory/domain/entities/inventory_item.dart';
import 'package:smartcart/features/products/domain/entities/product.dart' as entity;

@lazySingleton
class InventoryLocalDatasource {
  final AppDatabase _db;
  InventoryLocalDatasource(this._db);

  Stream<List<({InventoryData inv, Product prod})>> watchInventoryWithProducts() {
    final query = _db.select(_db.inventory).join([
      innerJoin(_db.products, _db.products.id.equalsExp(_db.inventory.productId)),
    ]);
    return query.watch().map((rows) {
      return rows.map((row) {
        return (
          inv: row.readTable(_db.inventory),
          prod: row.readTable(_db.products),
        );
      }).toList();
    });
  }

  Future<void> upsertStock(int productId, int stock) async {
    final existing = await (_db.select(_db.inventory)
          ..where((t) => t.productId.equals(productId)))
        .getSingleOrNull();
    if (existing == null) {
      await _db.into(_db.inventory).insert(
            InventoryCompanion.insert(
              productId: productId,
              currentStock: Value(stock),
              lastUpdated: Value(DateTime.now()),
            ),
          );
    } else {
      await (_db.update(_db.inventory)..where((t) => t.id.equals(existing.id)))
          .write(
        InventoryCompanion(
          currentStock: Value(stock),
          lastUpdated: Value(DateTime.now()),
        ),
      );
    }
  }
}

extension ProductToEntity on Product {
  entity.Product toProductEntity() => entity.Product(
        id: id,
        name: name,
        category: category,
        brand: brand,
        estimatedPrice: estimatedPrice,
        unit: unit,
        notes: notes,
        imagePath: imagePath,
        minStock: minStock,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
}

InventoryItemEntity mapInventoryRow(InventoryData inv, Product prod) {
  return InventoryItemEntity(
    id: inv.id,
    product: prod.toProductEntity(),
    currentStock: inv.currentStock,
    lastUpdated: inv.lastUpdated,
    lastPurchased: inv.lastPurchased,
  );
}
