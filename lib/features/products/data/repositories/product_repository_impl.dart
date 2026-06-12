import 'package:drift/drift.dart' show Value;
import 'package:injectable/injectable.dart';
import 'package:smartcart/core/database/database.dart' show ProductsCompanion;
import 'package:smartcart/core/error/exceptions.dart';
import 'package:smartcart/features/products/data/datasources/product_local_datasource.dart';
import 'package:smartcart/features/products/domain/entities/product.dart';
import 'package:smartcart/features/products/domain/repositories/product_repository.dart';
import 'package:smartcart/shared/models/default_products.dart';

@LazySingleton(as: ProductRepository)
class ProductRepositoryImpl implements ProductRepository {
  final ProductLocalDatasource _datasource;

  ProductRepositoryImpl(this._datasource);

  @override
  Future<List<Product>> getAllProducts() async {
    try {
      final rows = await _datasource.getAllProducts();
      return rows.map((r) => r.toEntity()).toList();
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Future<Product?> getProductById(int id) async {
    try {
      final row = await _datasource.getProductById(id);
      return row?.toEntity();
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Future<int> saveProduct(Product product) async {
    try {
      if (product.id == null) {
        return await _datasource.insertProduct(product);
      }
      await _datasource.updateProduct(product);
      return product.id!;
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Future<void> updateProduct(Product product) async {
    try {
      await _datasource.updateProduct(product);
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Future<void> deleteProduct(int id) async {
    try {
      await _datasource.deleteProduct(id);
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Stream<List<Product>> watchAllProducts() {
    return _datasource.watchAllProducts().map(
          (rows) => rows.map((r) => r.toEntity()).toList(),
        );
  }

  @override
  Stream<List<Product>> watchDefaultProducts() {
    return _datasource.watchDefaultProducts().map(
          (rows) => rows.map((r) => r.toEntity()).toList(),
        );
  }

  @override
  Future<void> seedDefaults() async {
    try {
      await _datasource.deleteAllDefaults();
      final products = _buildDefaultProducts();
      await _datasource.batchInsertDefaults(products);
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  List<ProductsCompanion> _buildDefaultProducts() {
    return DefaultProduct.all.map((def) {
      return ProductsCompanion(
        name: Value(def.name),
        category: Value(def.category),
        estimatedPrice: const Value(0.0),
        unit: Value(def.unit),
        minStock: const Value(1),
        isDefault: const Value(true),
        createdAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      );
    }).toList();
  }
}
