import 'package:flutter/material.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/shared/models/category.dart';

class CategoryChip extends StatelessWidget {
  final String category;
  final bool compact;
  final Color? chipColor;
  final String? chipLabel;

  const CategoryChip({
    super.key,
    required this.category,
    this.compact = false,
    this.chipColor,
    this.chipLabel,
  });

  Color get _color {
    if (chipColor != null) return chipColor!;
    switch (category) {
      case 'meat':
        return AppColors.catMeat;
      case 'dairy':
        return AppColors.catDairy;
      case 'grains':
        return AppColors.catGrains;
      case 'cleaning':
        return AppColors.catCleaning;
      case 'fruits':
        return AppColors.catFruits;
      case 'personal':
        return AppColors.catPersonal;
      default:
        return AppColors.catOther;
    }
  }

  String get _label {
    if (chipLabel != null) return chipLabel!;
    try {
      return ProductCategory.fromString(category).displayName;
    } catch (_) {
      return category;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _color.withValues(alpha: 0.4)),
      ),
      child: Text(
        _label,
        style: TextStyle(
          fontSize: compact ? 11 : 12,
          fontWeight: FontWeight.w600,
          color: _color,
        ),
      ),
    );
  }
}
