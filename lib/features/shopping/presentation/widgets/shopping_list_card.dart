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
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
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
                      if (v == 'compra') context.push('/shopping/${list.id}/compra');
                      if (v == 'delete') _confirmDelete(context);
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 'edit', child: ListTile(leading: Icon(Icons.edit_outlined), title: Text('Editar'), dense: true, contentPadding: EdgeInsets.zero)),
                      const PopupMenuItem(value: 'compra', child: ListTile(leading: Icon(Icons.shopping_cart_outlined, color: AppColors.primary), title: Text('Modo compra', style: TextStyle(color: AppColors.primary)), dense: true, contentPadding: EdgeInsets.zero)),
                      const PopupMenuItem(value: 'delete', child: ListTile(leading: Icon(Icons.delete_outline, color: AppColors.danger), title: Text('Eliminar', style: TextStyle(color: AppColors.danger)), dense: true, contentPadding: EdgeInsets.zero)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${list.purchasedCount}/${list.totalCount} items'),
                  Text(CurrencyFormatter.format(list.estimatedTotal)),
                ],
              ),
                if (list.targetDate != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Objetivo: ${DateFormatter.formatShort(list.targetDate!)}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
            ],
          ),
        ),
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
