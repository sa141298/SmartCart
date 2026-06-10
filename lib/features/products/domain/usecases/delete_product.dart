import 'package:injectable/injectable.dart';
import 'package:smartcart/features/products/domain/repositories/product_repository.dart';

@lazySingleton
class DeleteProduct {
  final ProductRepository _repository;

  DeleteProduct(this._repository);

  Future<void> call(int id) => _repository.deleteProduct(id);
}
