import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartcart/core/di/injection.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/core/utils/currency_formatter.dart';
import 'package:smartcart/features/products/domain/repositories/product_repository.dart';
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
  Map<int, String?> _productImages = {};

  @override
  void initState() {
    super.initState();
    context.read<ShoppingCubit>().loadDetail(widget.listId);
    _loadProductImages();
  }

  Future<void> _loadProductImages() async {
    try {
      final products = await getIt<ProductRepository>().getAllProducts();
      if (mounted) {
        setState(() {
          _productImages = {for (final p in products) if (p.id != null) p.id!: p.imagePath};
        });
      }
    } catch (_) {}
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
            return _DetailBody(
              list: state.list,
              productImages: _productImages,
            );
          }
          return const ScLoadingWidget();
        },
      ),
    );
  }

  void _showAddItem(BuildContext context) {
    final cubit = context.read<ShoppingCubit>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AddItemBottomSheet(
        listId: widget.listId,
        shoppingCubit: cubit,
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  final ShoppingListEntity list;
  final Map<int, String?> productImages;
  const _DetailBody({required this.list, required this.productImages});

  void _editItem(BuildContext context, ShoppingListEntity list, int index) {
    final cubit = context.read<ShoppingCubit>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AddItemBottomSheet(
        listId: list.id!,
        shoppingCubit: cubit,
        existingItem: list.items[index],
      ),
    );
  }

  void _deleteItem(BuildContext context, ShoppingListEntity list, int index) {
    final item = list.items[index];
    showDialog(
      context: context,
      builder: (_) => ScConfirmationDialog(
        title: 'Eliminar item',
        message: '¿Eliminar "${item.productName}" de la lista?',
        confirmLabel: 'Eliminar',
        confirmColor: AppColors.danger,
        onConfirm: () => context.read<ShoppingCubit>().deleteItem(item.id!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(list.name, style: Theme.of(context).textTheme.titleLarge),
                  ),
                  Text(
                    CurrencyFormatter.format(list.estimatedTotal),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${list.items.length} artículos',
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
                    imagePath: productImages[list.items[i].productId],
                    onEdit: () => _editItem(context, list, i),
                    onDelete: () => _deleteItem(context, list, i),
                  ),
                ),
        ),
      ],
    );
  }
}
