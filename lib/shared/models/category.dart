import 'package:flutter/material.dart';
import 'package:smartcart/core/theme/app_colors.dart';

enum ProductCategory {
  meat('meat', 'Carnes', AppColors.catMeat),
  dairy('dairy', 'Lácteos', AppColors.catDairy),
  grains('grains', 'Granos y cereales', AppColors.catGrains),
  cleaning('cleaning', 'Limpieza', AppColors.catCleaning),
  fruits('fruits', 'Frutas y verduras', AppColors.catFruits),
  personal('personal', 'Cuidado personal', AppColors.catPersonal),
  other('other', 'Otros', AppColors.catOther);

  const ProductCategory(this.value, this.displayName, this.color);

  final String value;
  final String displayName;
  final Color color;

  static ProductCategory fromString(String value) {
    return ProductCategory.values.firstWhere(
      (category) => category.value == value,
      orElse: () => ProductCategory.other,
    );
  }

  static List<ProductCategory> get all => ProductCategory.values;
}
