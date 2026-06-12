import 'package:smartcart/features/products/domain/entities/product.dart';

abstract class ProductRepository {
  Future<List<Product>> getAllProducts();

  Future<Product?> getProductById(int id);

  Future<int> saveProduct(Product product);

  Future<void> updateProduct(Product product);

  Future<void> deleteProduct(int id);

  Stream<List<Product>> watchAllProducts();

  Stream<List<Product>> watchDefaultProducts();

  Future<void> seedDefaults();
}
