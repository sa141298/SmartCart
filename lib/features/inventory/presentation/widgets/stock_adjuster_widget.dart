import 'package:flutter/material.dart';
import 'package:smartcart/core/theme/app_colors.dart';

class StockAdjusterWidget extends StatelessWidget {
  final int stock;
  final int minStock;
  final ValueChanged<int> onChanged;

  const StockAdjusterWidget({
    super.key,
    required this.stock,
    required this.minStock,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: stock > 0 ? () => onChanged(stock - 1) : null,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        Text('$stock', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        IconButton(
          onPressed: () => onChanged(stock + 1),
          icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
        ),
        const Spacer(),
        Text('Mín: $minStock', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12)),
      ],
    );
  }
}
