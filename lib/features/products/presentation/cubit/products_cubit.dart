import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:smartcart/features/products/domain/entities/product.dart';
import 'package:smartcart/features/products/domain/repositories/product_repository.dart';
import 'package:smartcart/features/products/domain/usecases/delete_product.dart';
import 'package:smartcart/features/products/domain/usecases/get_all_products.dart';
import 'package:smartcart/features/products/domain/usecases/save_product.dart';
import 'package:smartcart/features/products/domain/usecases/update_stock.dart';
import 'package:smartcart/features/products/presentation/cubit/products_state.dart';

@injectable
class ProductsCubit extends Cubit<ProductsState> {
  final GetAllProducts _getAllProducts;
  final SaveProduct _saveProduct;
  final DeleteProduct _deleteProduct;
  final UpdateStock _updateStock;
  final ProductRepository _repository;

  StreamSubscription<List<Product>>? _subscription;

  ProductsCubit(
    this._getAllProducts,
    this._saveProduct,
    this._deleteProduct,
    this._updateStock,
    this._repository,
  ) : super(ProductsLoading());

  void loadProducts() {
    emit(ProductsLoading());
    _seedIfNeeded();
    _subscription?.cancel();
    _subscription = _getAllProducts().listen(
      (products) {
        if (isClosed) return;
        final current = state;
        if (current is ProductsLoaded) {
          emit(current.copyWith(products: products));
        } else {
          emit(ProductsLoaded(products: products));
        }
      },
      onError: (Object e) {
        if (!isClosed) emit(ProductsError(e.toString()));
      },
    );
  }

  void filterByCategory(String? category) {
    final current = state;
    if (current is ProductsLoaded) {
      emit(
        current.copyWith(
          selectedCategory: category,
          clearCategory: category == null,
        ),
      );
    }
  }

  void search(String query) {
    final current = state;
    if (current is ProductsLoaded) {
      emit(current.copyWith(searchQuery: query));
    }
  }

  Future<void> saveProduct(Product product) async {
    try {
      await _saveProduct(product);
    } catch (e) {
      if (!isClosed) emit(ProductsError(e.toString()));
    }
  }

  Future<void> deleteProduct(int id) async {
    try {
      await _deleteProduct(id);
    } catch (e) {
      if (!isClosed) emit(ProductsError(e.toString()));
    }
  }

  Future<void> updateStock({required int productId, required int minStock}) async {
    try {
      await _updateStock(productId: productId, minStock: minStock);
    } catch (e) {
      if (!isClosed) emit(ProductsError(e.toString()));
    }
  }

  Future<void> _seedIfNeeded() async {
    try {
      await _repository.seedDefaults();
    } catch (_) {
      // Silently fail; user-created products already exist
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
