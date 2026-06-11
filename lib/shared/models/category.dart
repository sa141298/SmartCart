import 'package:flutter/material.dart';
import 'package:smartcart/core/theme/app_colors.dart';

enum ProductCategory {
  meat('meat', 'Carnes', AppColors.catMeat, Icons.restaurant),
  dairy('dairy', 'Lácteos', AppColors.catDairy, Icons.local_drink),
  grains('grains', 'Granos y cereales', AppColors.catGrains, Icons.grass),
  cleaning('cleaning', 'Limpieza', AppColors.catCleaning, Icons.cleaning_services),
  fruits('fruits', 'Frutas y verduras', AppColors.catFruits, Icons.spa),
  personal('personal', 'Cuidado personal', AppColors.catPersonal, Icons.face),
  other('other', 'Otros', AppColors.catOther, Icons.category);

  const ProductCategory(this.value, this.displayName, this.color, this.icon);

  final String value;
  final String displayName;
  final Color color;
  final IconData icon;

  static ProductCategory fromString(String value) {
    return ProductCategory.values.firstWhere(
      (category) => category.value == value,
      orElse: () => ProductCategory.other,
    );
  }

  static List<ProductCategory> get all => ProductCategory.values;
}
