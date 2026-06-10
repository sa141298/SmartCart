import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:smartcart/core/database/database.dart';
import 'package:smartcart/features/products/domain/entities/product.dart' as entity;

// --- MAPEO DRIFT → DOMINIO ---
extension ProductRowMapper on Product {
  entity.Product toEntity() {
    return entity.Product(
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
}

// --- MAPEO DOMINIO → DRIFT ---
extension ProductEntityMapper on entity.Product {
  ProductsCompanion toCompanion() {
    return ProductsCompanion(
      id: id == null ? const Value.absent() : Value(id!),
      name: Value(name),
      category: Value(category),
      brand: Value(brand),
      estimatedPrice: Value(estimatedPrice),
      unit: Value(unit),
      notes: Value(notes),
      imagePath: Value(imagePath),
      minStock: Value(minStock),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }
}

@lazySingleton
class ProductLocalDatasource {
  final AppDatabase _db;

  ProductLocalDatasource(this._db);

  // --- CONSULTAS ---
  Future<List<Product>> getAllProducts() {
    return (_db.select(_db.products)
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  Future<Product?> getProductById(int id) {
    return (_db.select(_db.products)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Stream<List<Product>> watchAllProducts() {
    return (_db.select(_db.products)
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch();
  }

  // --- ESCRITURA ---
  Future<int> insertProduct(entity.Product product) {
    return _db.into(_db.products).insert(product.toCompanion());
  }

  Future<void> updateProduct(entity.Product product) {
    return (_db.update(_db.products)..where((t) => t.id.equals(product.id!)))
        .write(product.toCompanion());
  }

  Future<void> deleteProduct(int id) {
    return (_db.delete(_db.products)..where((t) => t.id.equals(id))).go();
  }
}
