import 'package:flutter/material.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/core/utils/currency_formatter.dart';
import 'package:smartcart/features/budget/domain/entities/budget_summary.dart';

class BudgetSummaryCard extends StatelessWidget {
  final BudgetSummary summary;
  const BudgetSummaryCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final color = summary.isOverBudget
        ? AppColors.danger
        : summary.isNearLimit
            ? AppColors.warning
            : AppColors.primary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Presupuesto activo', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            Text(summary.budget.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: summary.progressPercent, color: color),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Planeado: ${CurrencyFormatter.format(summary.plannedTotal)}'),
                Text('Restante: ${CurrencyFormatter.format(summary.remainingAmount)}'),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${summary.shoppingLists.length} lista(s) vinculada(s)',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
