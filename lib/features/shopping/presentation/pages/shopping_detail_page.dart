import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartcart/core/di/injection.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/core/utils/currency_formatter.dart';
import 'package:smartcart/features/categories/domain/entities/category.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_cubit.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_state.dart';
import 'package:smartcart/features/products/domain/repositories/product_repository.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_item.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_list.dart';
import 'package:smartcart/features/shopping/presentation/cubit/shopping_cubit.dart';
import 'package:smartcart/features/shopping/presentation/cubit/shopping_state.dart';
import 'package:smartcart/features/shopping/presentation/pages/add_items_page.dart';
import 'package:smartcart/features/shopping/presentation/widgets/add_item_bottom_sheet.dart';
import 'package:smartcart/features/shopping/presentation/widgets/shopping_item_tile.dart';
import 'package:smartcart/shared/models/category.dart';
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
    final cubit = context.read<ShoppingCubit>();
    final st = cubit.state;
    if (st is! ShoppingDetailLoaded || st.list.id != widget.listId) {
      cubit.loadDetail(widget.listId);
    }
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
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            tooltip: 'Modo compra',
            onPressed: () => context.push('/shopping/${widget.listId}/compra'),
          ),
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Historial de compras',
            onPressed: () => context.push('/shopping/${widget.listId}/history'),
          ),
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
        child: const Icon(Icons.add),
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
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddItemsPage(
          listId: widget.listId,
          shoppingCubit: cubit,
        ),
      ),
    );
  }
}

class _CategorySection {
  final String categoryName;
  final String displayName;
  final Color color;
  final List<ShoppingItemEntity> items;
  _CategorySection({required this.categoryName, required this.displayName, required this.color, required this.items});
  double get subtotal => items.fold(0, (sum, i) => sum + i.estimatedPrice * i.quantityToBuy);
}

class _DetailBody extends StatefulWidget {
  final ShoppingListEntity list;
  final Map<int, String?> productImages;
  const _DetailBody({required this.list, required this.productImages});

  @override
  State<_DetailBody> createState() => _DetailBodyState();
}

class _DetailBodyState extends State<_DetailBody> {
  final Set<String> _collapsed = {};
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleCollapse(String categoryName) {
    setState(() {
      if (_collapsed.contains(categoryName)) {
        _collapsed.remove(categoryName);
      } else {
        _collapsed.add(categoryName);
      }
    });
  }

  void _editItem(BuildContext context, int listId, ShoppingItemEntity item) {
    final cubit = context.read<ShoppingCubit>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AddItemBottomSheet(
        listId: listId,
        shoppingCubit: cubit,
        existingItem: item,
      ),
    );
  }

  void _deleteItem(BuildContext context, ShoppingItemEntity item) {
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
    final list = widget.list;
    final productImages = widget.productImages;

    if (list.items.isEmpty) {
      return Column(
        children: [
          _HeaderSummary(list: list),
          const Expanded(child: Center(child: Text('Agrega items a esta lista'))),
        ],
      );
    }

    final categories = context.select<CategoryCubit, List<CategoryEntity>>(
      (c) => c.state is CategoriesLoaded ? (c.state as CategoriesLoaded).categories : [],
    );
    final catMap = {for (final c in categories) c.name: c};

    final grouped = <String, List<ShoppingItemEntity>>{};
    for (final item in list.items) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }

    final sections = grouped.entries.map((e) {
      final cat = catMap[e.key];
      return _CategorySection(
        categoryName: e.key,
        displayName: cat?.displayName ?? ProductCategory.fromString(e.key).displayName,
        color: cat != null ? Color(cat.colorValue) : AppColors.primary,
        items: e.value,
      );
    }).toList()
      ..sort((a, b) => b.subtotal.compareTo(a.subtotal));

    final flatList = <dynamic>[];
    final query = _searchQuery.toLowerCase().trim();
    for (final section in sections) {
      final filtered = query.isEmpty
          ? section.items
          : section.items.where((i) => i.productName.toLowerCase().contains(query)).toList();
      if (filtered.isEmpty) continue;
      flatList.add(section);
      if (!_collapsed.contains(section.categoryName)) {
        flatList.addAll(query.isEmpty ? section.items : filtered);
      }
    }

    return Column(
      children: [
        _HeaderSummary(list: list),
        if (list.items.length > 5)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar artículo...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
          ),
        if (flatList.isEmpty)
          const Expanded(child: Center(child: Text('No se encontraron artículos')))
        else
          Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: flatList.length,
            itemBuilder: (context, i) {
              if (flatList[i] is _CategorySection) {
                final s = flatList[i] as _CategorySection;
                return _CategoryHeader(
                  section: s,
                  isCollapsed: _collapsed.contains(s.categoryName),
                  onTap: () => _toggleCollapse(s.categoryName),
                );
              }
              final item = flatList[i] as ShoppingItemEntity;
              return ShoppingItemTile(
                item: item,
                imagePath: productImages[item.productId],
                onEdit: () => _editItem(context, list.id!, item),
                onDelete: () => _deleteItem(context, item),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HeaderSummary extends StatelessWidget {
  final ShoppingListEntity list;
  const _HeaderSummary({required this.list});

  @override
  Widget build(BuildContext context) {
    return Padding(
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
    );
  }
}

class _CategoryHeader extends StatelessWidget {
  final _CategorySection section;
  final bool isCollapsed;
  final VoidCallback onTap;
  const _CategoryHeader({required this.section, required this.isCollapsed, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 4),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 20,
              decoration: BoxDecoration(
                color: section.color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${section.displayName} (${section.items.length})',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
            ),
            Text(
              CurrencyFormatter.format(section.subtotal),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              isCollapsed ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_up,
              size: 20,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
