import 'package:equatable/equatable.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_item.dart';

class ShoppingListEntity extends Equatable {
  final int? id;
  final String name;
  final String type;
  final int? budgetId;
  final String status;
  final double estimatedTotal;
  final double realTotal;
  final DateTime? targetDate;
  final DateTime createdAt;
  final DateTime? completedAt;
  final List<ShoppingItemEntity> items;

  const ShoppingListEntity({
    this.id,
    required this.name,
    required this.type,
    this.budgetId,
    required this.status,
    required this.estimatedTotal,
    required this.realTotal,
    this.targetDate,
    required this.createdAt,
    this.completedAt,
    this.items = const [],
  });

  int get purchasedCount => items.where((i) => i.isPurchased).length;
  int get totalCount => items.length;
  double get progress =>
      totalCount == 0 ? 0 : purchasedCount / totalCount;

  ShoppingListEntity copyWith({
    int? id,
    String? name,
    String? type,
    int? budgetId,
    String? status,
    double? estimatedTotal,
    double? realTotal,
    DateTime? targetDate,
    DateTime? createdAt,
    DateTime? completedAt,
    List<ShoppingItemEntity>? items,
  }) {
    return ShoppingListEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      budgetId: budgetId ?? this.budgetId,
      status: status ?? this.status,
      estimatedTotal: estimatedTotal ?? this.estimatedTotal,
      realTotal: realTotal ?? this.realTotal,
      targetDate: targetDate ?? this.targetDate,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      items: items ?? this.items,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        type,
        budgetId,
        status,
        estimatedTotal,
        realTotal,
        targetDate,
        createdAt,
        completedAt,
        items,
      ];
}
