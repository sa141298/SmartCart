import 'package:equatable/equatable.dart';

class CategoryEntity extends Equatable {
  final int? id;
  final String name;
  final String displayName;
  final int colorValue;
  final int sortOrder;

  const CategoryEntity({
    this.id,
    required this.name,
    required this.displayName,
    required this.colorValue,
    this.sortOrder = 0,
  });

  CategoryEntity copyWith({
    int? id,
    String? name,
    String? displayName,
    int? colorValue,
    int? sortOrder,
  }) {
    return CategoryEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      displayName: displayName ?? this.displayName,
      colorValue: colorValue ?? this.colorValue,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  List<Object?> get props => [id, name, displayName, colorValue, sortOrder];
}
