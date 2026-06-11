import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/core/utils/currency_formatter.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_list.dart';
import 'package:smartcart/features/shopping/presentation/cubit/shopping_cubit.dart';
import 'package:smartcart/features/shopping/presentation/cubit/shopping_state.dart';
import 'package:smartcart/features/shopping/presentation/widgets/add_item_bottom_sheet.dart';
import 'package:smartcart/features/shopping/presentation/widgets/shopping_item_tile.dart';
import 'package:smartcart/shared/widgets/sc_app_bar.dart';
import 'package:smartcart/shared/widgets/sc_confirmation_dialog.dart';
import 'package:smartcart/shared/widgets/sc_error_widget.dart';
import 'package:smartcart/shared/widgets/sc_loading_widget.dart';

class ShoppingDetailPage extends StatefulWidget {
  final int listId;
  const ShoppingDetailPage({super.key, required this.listId});

  @override
  State<ShoppingDetailPage> createState() => _ShoppingDetailPageState();
}

class _ShoppingDetailPageState extends State<ShoppingDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<ShoppingCubit>().loadDetail(widget.listId);
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (_) => ScConfirmationDialog(
        title: 'Eliminar lista',
        message: '¿Eliminar esta lista y todos sus artículos?',
        confirmLabel: 'Eliminar',
        confirmColor: AppColors.danger,
        onConfirm: () {
          context.read<ShoppingCubit>().deleteList(widget.listId);
          context.pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ScAppBar(
        title: 'Detalle de lista',
        showBack: true,
        actions: [
          BlocBuilder<ShoppingCubit, ShoppingState>(
            builder: (context, state) {
              if (state is! ShoppingDetailLoaded) return const SizedBox.shrink();
              return PopupMenuButton<String>(
                onSelected: (value) {
                  final cubit = context.read<ShoppingCubit>();
                  if (value == 'edit') context.push('/shopping/${widget.listId}/edit');
                  if (value == 'duplicate') cubit.duplicate(widget.listId);
                  if (value == 'complete') {
                    cubit.complete(widget.listId).then((_) {
                      if (context.mounted) context.pop();
                    });
                  }
                  if (value == 'delete') _confirmDelete();
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'edit', child: ListTile(leading: Icon(Icons.edit_outlined), title: Text('Editar'), dense: true, contentPadding: EdgeInsets.zero)),
                  const PopupMenuItem(value: 'duplicate', child: ListTile(leading: Icon(Icons.copy_outlined), title: Text('Duplicar'), dense: true, contentPadding: EdgeInsets.zero)),
                  const PopupMenuItem(value: 'complete', child: ListTile(leading: Icon(Icons.check_circle_outline), title: Text('Completar'), dense: true, contentPadding: EdgeInsets.zero)),
                  const PopupMenuItem(value: 'delete', child: ListTile(leading: Icon(Icons.delete_outline, color: AppColors.danger), title: Text('Eliminar', style: TextStyle(color: AppColors.danger)), dense: true, contentPadding: EdgeInsets.zero)),
                ],
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'shopping_detail_add_item',
        onPressed: () => _showAddItem(context),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: BlocBuilder<ShoppingCubit, ShoppingState>(
        builder: (context, state) {
          if (state is ShoppingLoading) return const ScLoadingWidget();
          if (state is ShoppingError) {
            return ScErrorWidget(
              message: state.message,
              onRetry: () => context.read<ShoppingCubit>().loadDetail(widget.listId),
            );
          }
          if (state is ShoppingDetailLoaded) {
            return _DetailBody(list: state.list);
          }
          return const ScLoadingWidget();
        },
      ),
    );
  }

  void _showAddItem(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AddItemBottomSheet(listId: widget.listId),
    );
  }
}

class _DetailBody extends StatelessWidget {
  final ShoppingListEntity list;
  const _DetailBody({required this.list});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(list.name, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: list.progress, color: AppColors.primary),
              const SizedBox(height: 8),
              Text(
                '${list.purchasedCount}/${list.totalCount} items · Est: ${CurrencyFormatter.format(list.estimatedTotal)}',
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        Expanded(
          child: list.items.isEmpty
              ? const Center(child: Text('Agrega items a esta lista'))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: list.items.length,
                  itemBuilder: (context, i) => ShoppingItemTile(
                    item: list.items[i],
                    onToggle: () => context.read<ShoppingCubit>().markPurchased(
                          list.items[i].id!,
                          realPrice: list.items[i].estimatedPrice,
                        ),
                  ),
                ),
        ),
      ],
    );
  }
}
