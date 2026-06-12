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
      isDefault: isDefault,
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
      isDefault: Value(isDefault),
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
          ..where((t) => t.isDefault.equals(false) | t.estimatedPrice.isBiggerThan(const Constant(0.0)))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  Future<Product?> getProductById(int id) {
    return (_db.select(_db.products)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Stream<List<Product>> watchAllProducts() {
    return (_db.select(_db.products)
          ..where((t) => t.isDefault.equals(false) | t.estimatedPrice.isBiggerThan(const Constant(0.0)))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch();
  }

  Stream<List<Product>> watchDefaultProducts() {
    return (_db.select(_db.products)
          ..where((t) => t.isDefault.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch();
  }

  Future<int> countDefault() {
    return _db
        .customSelect('SELECT COUNT(*) as cnt FROM products WHERE is_default = 1')
        .getSingle()
        .then((row) => row.read<int>('cnt'));
  }

  Future<void> deleteAllDefaults() {
    return (_db.delete(_db.products)..where((t) => t.isDefault.equals(true))).go();
  }

  Future<void> batchInsertDefaults(List<ProductsCompanion> products) {
    return _db.batch((batch) {
      for (final p in products) {
        batch.insert(_db.products, p);
      }
    });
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
