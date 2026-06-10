import 'package:injectable/injectable.dart';
import 'package:smartcart/features/products/domain/entities/product.dart';
import 'package:smartcart/features/products/domain/repositories/product_repository.dart';

@lazySingleton
class SaveProduct {
  final ProductRepository _repository;

  SaveProduct(this._repository);

  Future<int> call(Product product) => _repository.saveProduct(product);
}
