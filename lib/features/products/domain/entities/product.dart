import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final int? id;
  final String name;
  final String category;
  final String? brand;
  final double estimatedPrice;
  final String unit;
  final String? notes;
  final String? imagePath;
  final int minStock;
  final bool isDefault;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Product({
    this.id,
    required this.name,
    required this.category,
    this.brand,
    required this.estimatedPrice,
    required this.unit,
    this.notes,
    this.imagePath,
    required this.minStock,
    this.isDefault = false,
    required this.createdAt,
    required this.updatedAt,
  });

  Product copyWith({
    int? id,
    String? name,
    String? category,
    String? brand,
    double? estimatedPrice,
    String? unit,
    String? notes,
    String? imagePath,
    int? minStock,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      unit: unit ?? this.unit,
      notes: notes ?? this.notes,
      imagePath: imagePath ?? this.imagePath,
      minStock: minStock ?? this.minStock,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        category,
        brand,
        estimatedPrice,
        unit,
        notes,
        imagePath,
        minStock,
        isDefault,
        createdAt,
        updatedAt,
      ];
}
