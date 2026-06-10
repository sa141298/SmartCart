import 'package:injectable/injectable.dart';
import 'package:smartcart/features/products/domain/entities/product.dart';
import 'package:smartcart/features/products/domain/repositories/product_repository.dart';

@lazySingleton
class GetAllProducts {
  final ProductRepository _repository;

  GetAllProducts(this._repository);

  Stream<List<Product>> call() => _repository.watchAllProducts();
}
