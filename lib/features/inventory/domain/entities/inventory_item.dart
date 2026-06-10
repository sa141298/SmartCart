import 'package:equatable/equatable.dart';
import 'package:smartcart/features/products/domain/entities/product.dart';

class InventoryItemEntity extends Equatable {
  final int? id;
  final Product product;
  final int currentStock;
  final DateTime lastUpdated;
  final DateTime? lastPurchased;

  const InventoryItemEntity({
    this.id,
    required this.product,
    required this.currentStock,
    required this.lastUpdated,
    this.lastPurchased,
  });

  bool get needsRestock => currentStock <= product.minStock;

  InventoryItemEntity copyWith({
    int? id,
    Product? product,
    int? currentStock,
    DateTime? lastUpdated,
    DateTime? lastPurchased,
  }) {
    return InventoryItemEntity(
      id: id ?? this.id,
      product: product ?? this.product,
      currentStock: currentStock ?? this.currentStock,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      lastPurchased: lastPurchased ?? this.lastPurchased,
    );
  }

  @override
  List<Object?> get props => [id, product, currentStock, lastUpdated, lastPurchased];
}
