import 'package:equatable/equatable.dart';
import 'package:smartcart/features/products/domain/entities/product.dart';

abstract class ProductsState extends Equatable {
  const ProductsState();

  @override
  List<Object?> get props => [];
}

class ProductsInitial extends ProductsState {}

class ProductsLoading extends ProductsState {}

class ProductsLoaded extends ProductsState {
  final List<Product> products;
  final String? selectedCategory;
  final String searchQuery;

  const ProductsLoaded({
    required this.products,
    this.selectedCategory,
    this.searchQuery = '',
  });

  List<Product> get filtered {
    var result = products;
    if (selectedCategory != null) {
      result = result.where((p) => p.category == selectedCategory).toList();
    }
    if (searchQuery.isNotEmpty) {
      result = result
          .where(
            (p) => p.name.toLowerCase().contains(searchQuery.toLowerCase()),
          )
          .toList();
    }
    return result;
  }

  ProductsLoaded copyWith({
    List<Product>? products,
    String? selectedCategory,
    String? searchQuery,
    bool clearCategory = false,
  }) {
    return ProductsLoaded(
      products: products ?? this.products,
      selectedCategory:
          clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [products, selectedCategory, searchQuery];
}

class ProductsError extends ProductsState {
  final String message;

  const ProductsError(this.message);

  @override
  List<Object?> get props => [message];
}
