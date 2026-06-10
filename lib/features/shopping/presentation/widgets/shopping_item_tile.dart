import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/core/utils/currency_formatter.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_cubit.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_state.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_item.dart';
import 'package:smartcart/shared/models/category.dart';

class ShoppingItemTile extends StatelessWidget {
  final ShoppingItemEntity item;
  final VoidCallback onToggle;

  const ShoppingItemTile({super.key, required this.item, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final catName = item.category;
    final catDisplayName = context.select<CategoryCubit, String>((c) {
      if (c.state is CategoriesLoaded) {
        final cat = (c.state as CategoriesLoaded).categories.where((e) => e.name == catName).firstOrNull;
        return cat?.displayName ?? ProductCategory.fromString(catName).displayName;
      }
      return ProductCategory.fromString(catName).displayName;
    });
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Checkbox(
          value: item.isPurchased,
          activeColor: AppColors.primary,
          onChanged: (_) => onToggle(),
        ),
        title: Text(
          item.productName,
          style: item.isPurchased
              ? const TextStyle(decoration: TextDecoration.lineThrough)
              : null,
        ),
        subtitle: Text('${item.quantityToBuy} ${item.unit} · $catDisplayName'),
        trailing: Text(CurrencyFormatter.format(item.estimatedPrice)),
      ),
    );
  }
}
