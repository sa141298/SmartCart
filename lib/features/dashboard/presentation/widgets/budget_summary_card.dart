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
    final color = summary.isConsumedOverBudget
        ? AppColors.danger
        : summary.isConsumedNearLimit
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
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: SizedBox(
                      height: 18,
                      child: Stack(
                        children: [
                          LinearProgressIndicator(
                            value: summary.progressPercent,
                            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                            color: Colors.amber.withValues(alpha: 0.55),
                            minHeight: 18,
                          ),
                          LinearProgressIndicator(
                            value: summary.consumedPercent,
                            backgroundColor: Colors.transparent,
                            color: color,
                            minHeight: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _LegendDot(
                        color: color,
                        label: 'Consumido: ${CurrencyFormatter.format(summary.consumedTotal)}',
                      ),
                      _LegendDot(
                        color: Colors.amber.shade700,
                        label: 'Esperado: ${CurrencyFormatter.format(summary.plannedTotal)}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Presupuesto: ${CurrencyFormatter.format(summary.budget.totalAmount)}',
                        style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                      Text(
                        'Restante: ${CurrencyFormatter.format(summary.remainingFromConsumed)}',
                        style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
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
                          Row(
                            children: [
                              Flexible(child: Text(list.name, style: const TextStyle(fontWeight: FontWeight.w500))),
                              if (list.progress >= 1.0) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.success.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'Completada',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.success,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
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

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 13)),
      ],
    );
  }
}
