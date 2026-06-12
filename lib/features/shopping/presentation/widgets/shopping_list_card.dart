import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/core/utils/currency_formatter.dart';
import 'package:smartcart/core/utils/date_formatter.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_list.dart';
import 'package:smartcart/features/shopping/presentation/cubit/shopping_cubit.dart';
import 'package:smartcart/shared/widgets/sc_confirmation_dialog.dart';

class ShoppingListCard extends StatelessWidget {
  final ShoppingListEntity list;
  final VoidCallback onTap;

  const ShoppingListCard({super.key, required this.list, required this.onTap});

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => ScConfirmationDialog(
        title: 'Eliminar lista',
        message: '¿Eliminar "${list.name}" y todos sus artículos?',
        confirmLabel: 'Eliminar',
        confirmColor: AppColors.danger,
        onConfirm: () {
          context.read<ShoppingCubit>().deleteList(list.id!);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(list.name, style: Theme.of(context).textTheme.titleMedium),
                      ),
                      _TypeChip(type: list.type),
                      PopupMenuButton<String>(
                        onSelected: (v) {
                          if (v == 'edit') context.push('/shopping/${list.id}/edit');
                          if (v == 'delete') _confirmDelete(context);
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(value: 'edit', child: ListTile(leading: Icon(Icons.edit_outlined), title: Text('Editar'), dense: true, contentPadding: EdgeInsets.zero)),
                          const PopupMenuItem(value: 'delete', child: ListTile(leading: Icon(Icons.delete_outline, color: AppColors.danger), title: Text('Eliminar', style: TextStyle(color: AppColors.danger)), dense: true, contentPadding: EdgeInsets.zero)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(Icons.receipt_long_outlined, size: 14, color: cs.onSurfaceVariant),
                      const SizedBox(width: 4),
                      Text(
                        '${list.purchasedCount}/${list.totalCount} items',
                        style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        CurrencyFormatter.format(list.estimatedTotal),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                    ],
                  ),
                  if (list.targetDate != null) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 12, color: cs.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Text(
                          DateFormatter.formatShort(list.targetDate!),
                          style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          InkWell(
            onTap: () => context.push('/shopping/${list.id}/compra'),
            child: Container(
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: 0.08),
                border: Border(top: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.5))),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 22, color: cs.primary),
                  const SizedBox(width: 10),
                  Text(
                    'Modo compra',
                    style: TextStyle(
                      color: cs.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.arrow_forward_ios, size: 14, color: cs.primary),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String type;
  const _TypeChip({required this.type});

  @override
  Widget build(BuildContext context) {
    final label = switch (type) {
      'biweekly' => 'Quincenal',
      'monthly' => 'Mensual',
      _ => 'Ocasional',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: Theme.of(context).colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }
}
