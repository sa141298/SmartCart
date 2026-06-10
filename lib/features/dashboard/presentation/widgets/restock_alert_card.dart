import 'package:flutter/material.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/features/inventory/domain/entities/inventory_item.dart';

class RestockAlertCard extends StatelessWidget {
  final List<InventoryItemEntity> items;
  const RestockAlertCard({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.primary.withValues(alpha: 0.08),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: 20),
                const SizedBox(width: 8),
                Text('${items.length} productos con stock bajo'),
              ],
            ),
            const SizedBox(height: 8),
            ...items.map(
              (i) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text('• ${i.product.name} (${i.currentStock}/${i.product.minStock})'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
