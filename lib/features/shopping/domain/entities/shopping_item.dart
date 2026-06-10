import 'package:equatable/equatable.dart';

class ShoppingItemEntity extends Equatable {
  final int? id;
  final int listId;
  final int? productId;
  final String productName;
  final String category;
  final double estimatedPrice;
  final double? realPrice;
  final int quantityToBuy;
  final int? quantityBought;
  final String unit;
  final bool isPurchased;
  final bool isNeeded;
  final String? notes;
  final DateTime? purchasedAt;

  const ShoppingItemEntity({
    this.id,
    required this.listId,
    this.productId,
    required this.productName,
    required this.category,
    required this.estimatedPrice,
    this.realPrice,
    required this.quantityToBuy,
    this.quantityBought,
    required this.unit,
    required this.isPurchased,
    required this.isNeeded,
    this.notes,
    this.purchasedAt,
  });

  double get lineTotal =>
      (realPrice ?? estimatedPrice) * (quantityBought ?? quantityToBuy);

  ShoppingItemEntity copyWith({
    int? id,
    int? listId,
    int? productId,
    String? productName,
    String? category,
    double? estimatedPrice,
    double? realPrice,
    int? quantityToBuy,
    int? quantityBought,
    String? unit,
    bool? isPurchased,
    bool? isNeeded,
    String? notes,
    DateTime? purchasedAt,
  }) {
    return ShoppingItemEntity(
      id: id ?? this.id,
      listId: listId ?? this.listId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      category: category ?? this.category,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      realPrice: realPrice ?? this.realPrice,
      quantityToBuy: quantityToBuy ?? this.quantityToBuy,
      quantityBought: quantityBought ?? this.quantityBought,
      unit: unit ?? this.unit,
      isPurchased: isPurchased ?? this.isPurchased,
      isNeeded: isNeeded ?? this.isNeeded,
      notes: notes ?? this.notes,
      purchasedAt: purchasedAt ?? this.purchasedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        listId,
        productId,
        productName,
        category,
        estimatedPrice,
        realPrice,
        quantityToBuy,
        quantityBought,
        unit,
        isPurchased,
        isNeeded,
        notes,
        purchasedAt,
      ];
}
