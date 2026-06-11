import 'dart:io';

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
  final String? imagePath;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ShoppingItemTile({
    super.key,
    required this.item,
    this.imagePath,
    required this.onEdit,
    required this.onDelete,
  });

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
    final total = item.estimatedPrice * item.quantityToBuy;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: _ItemImage(imagePath: imagePath),
        title: Text(item.productName),
        subtitle: Text(
          '${item.quantityToBuy} × ${item.unit} · ${CurrencyFormatter.format(item.estimatedPrice)} c/u · $catDisplayName',
          style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  CurrencyFormatter.format(total),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),

              ],
            ),
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'edit') onEdit();
                if (v == 'delete') onDelete();
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit', child: ListTile(leading: Icon(Icons.edit_outlined, size: 18), title: Text('Editar'), dense: true, contentPadding: EdgeInsets.zero)),
                const PopupMenuItem(value: 'delete', child: ListTile(leading: Icon(Icons.delete_outline, size: 18, color: AppColors.danger), title: Text('Eliminar', style: TextStyle(color: AppColors.danger)), dense: true, contentPadding: EdgeInsets.zero)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemImage extends StatelessWidget {
  final String? imagePath;
  const _ItemImage({this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: imagePath != null && File(imagePath!).existsSync()
          ? Image.file(File(imagePath!), fit: BoxFit.cover)
          : const Icon(Icons.shopping_basket_outlined, color: AppColors.primary, size: 22),
    );
  }
}
