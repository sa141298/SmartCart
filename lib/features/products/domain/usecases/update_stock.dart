import 'package:injectable/injectable.dart';
import 'package:smartcart/features/products/domain/repositories/product_repository.dart';

@lazySingleton
class UpdateStock {
  final ProductRepository _repository;

  UpdateStock(this._repository);

  Future<void> call({required int productId, required int minStock}) async {
    final product = await _repository.getProductById(productId);
    if (product == null) {
      throw Exception('Producto no encontrado');
    }
    await _repository.updateProduct(
      product.copyWith(
        minStock: minStock,
        updatedAt: DateTime.now(),
      ),
    );
  }
}
