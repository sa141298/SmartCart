import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_cubit.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_state.dart';
import 'package:smartcart/features/inventory/domain/entities/inventory_item.dart';
import 'package:smartcart/features/inventory/presentation/cubit/inventory_cubit.dart';
import 'package:smartcart/features/inventory/presentation/widgets/stock_adjuster_widget.dart';
import 'package:smartcart/shared/models/category.dart';

class InventoryItemCard extends StatelessWidget {
  final InventoryItemEntity item;
  const InventoryItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final catName = item.product.category;
    final catDisplayName = context.select<CategoryCubit, String>((c) {
      if (c.state is CategoriesLoaded) {
        final cat = (c.state as CategoriesLoaded).categories.where((e) => e.name == catName).firstOrNull;
        return cat?.displayName ?? ProductCategory.fromString(catName).displayName;
      }
      return ProductCategory.fromString(catName).displayName;
    });
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: item.needsRestock ? AppColors.danger : AppColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(item.product.name, style: Theme.of(context).textTheme.titleMedium),
                ),
                Text(catDisplayName, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 12),
            StockAdjusterWidget(
              stock: item.currentStock,
              minStock: item.product.minStock,
              onChanged: (v) => context.read<InventoryCubit>().adjustStock(item.product.id!, v),
            ),
          ],
        ),
      ),
    );
  }
}
