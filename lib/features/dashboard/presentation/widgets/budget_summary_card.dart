import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/core/utils/currency_formatter.dart';
import 'package:smartcart/features/budget/domain/entities/budget_summary.dart';

class BudgetSummaryCard extends StatefulWidget {
  final BudgetSummary summary;
  const BudgetSummaryCard({super.key, required this.summary});

  @override
  State<BudgetSummaryCard> createState() => _BudgetSummaryCardState();
}

class _BudgetSummaryCardState extends State<BudgetSummaryCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;
    final color = summary.isOverBudget
        ? AppColors.danger
        : summary.isNearLimit
            ? AppColors.warning
            : AppColors.primary;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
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
                  Row(
                    children: [
                      Text(
                        '${summary.shoppingLists.length} lista(s) vinculada(s)',
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12),
                      ),
                      const Spacer(),
                      Icon(
                        _expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                        size: 20,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            const Divider(height: 1),
            ...summary.shoppingLists.map((list) => InkWell(
              onTap: () => context.push('/shopping/${list.id}'),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.shopping_cart_outlined, color: AppColors.primary),
                      onPressed: () => context.push('/shopping/${list.id}/compra',
                        extra: {
                          'budgetName': summary.budget.name,
                          'budgetTotal': summary.budget.totalAmount,
                          'budgetId': summary.budget.id,
                        },
                      ),
                      tooltip: 'Modo compra',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(list.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                          Text(
                            '${list.items.length} artículos · ${CurrencyFormatter.format(list.estimatedTotal)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      CurrencyFormatter.format(list.estimatedTotal),
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            )),
          ],
        ],
      ),
    );
  }
}
