import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/features/categories/domain/entities/category.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_cubit.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_state.dart';
import 'package:smartcart/features/products/domain/entities/product.dart';
import 'package:smartcart/features/products/presentation/cubit/products_cubit.dart';
import 'package:smartcart/features/products/presentation/cubit/products_state.dart';
import 'package:smartcart/features/products/presentation/widgets/category_filter_row.dart';
import 'package:smartcart/features/products/presentation/widgets/product_card.dart';
import 'package:smartcart/shared/widgets/sc_app_bar.dart';
import 'package:smartcart/shared/widgets/sc_confirmation_dialog.dart';
import 'package:smartcart/shared/widgets/sc_empty_state.dart';
import 'package:smartcart/shared/widgets/sc_error_widget.dart';
import 'package:smartcart/shared/widgets/sc_loading_widget.dart';
import 'package:smartcart/shared/widgets/sc_text_field.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<ProductsCubit>().loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ScAppBar(
        title: 'Productos',
        actions: [
          IconButton(
            icon: const Icon(Icons.category_outlined),
            tooltip: 'Gestionar categorías',
            onPressed: () => context.push('/categories'),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/products/new'),
          ),
        ],
      ),
      body: Column(
        children: [
          // --- Buscador ---
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: ScTextField(
              controller: _searchController,
              hint: 'Buscar producto...',
              prefix: const Icon(Icons.search, size: 20),
              onChanged: (q) => context.read<ProductsCubit>().search(q),
            ),
          ),

          // --- Filtros de categoría ---
          BlocSelector<ProductsCubit, ProductsState, String?>(
            selector: (state) =>
                state is ProductsLoaded ? state.selectedCategory : null,
            builder: (context, selected) {
              return BlocSelector<CategoryCubit, CategoryState, List<CategoryEntity>>(
                selector: (state) => state is CategoriesLoaded ? state.categories : [],
                builder: (context, categories) {
                  return CategoryFilterRow(
                    selected: selected,
                    onSelected: (cat) =>
                        context.read<ProductsCubit>().filterByCategory(cat),
                    categories: categories,
                  );
                },
              );
            },
          ),

          // --- Lista de productos ---
          Expanded(
            child: BlocBuilder<ProductsCubit, ProductsState>(
              builder: (context, state) {
                if (state is ProductsLoading) {
                  return const ScLoadingWidget();
                }
                if (state is ProductsError) {
                  return ScErrorWidget(
                    message: state.message,
                    onRetry: () =>
                        context.read<ProductsCubit>().loadProducts(),
                  );
                }
                if (state is ProductsLoaded) {
                  final products = state.filtered;
                  if (products.isEmpty) {
                    return ScEmptyState(
                      icon: Icons.shopping_basket_outlined,
                      title: 'Sin productos',
                      subtitle: state.searchQuery.isNotEmpty ||
                              state.selectedCategory != null
                          ? 'No hay productos que coincidan con tu búsqueda'
                          : 'Agrega tu primer producto con el botón +',
                      actionLabel: state.searchQuery.isEmpty &&
                              state.selectedCategory == null
                          ? 'Agregar producto'
                          : null,
                      onAction: state.searchQuery.isEmpty &&
                              state.selectedCategory == null
                          ? () => context.push('/products/new')
                          : null,
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: products.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) => ProductCard(
                      product: products[i],
                      onTap: () =>
                          context.push('/products/${products[i].id}'),
                      onDelete: () => _confirmDelete(products[i]),
                    ),
                  );
                }
                return const ScLoadingWidget();
              },
            ),
          ),
        ],
      ),

      // --- FAB ---
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'products_add',
        onPressed: () => context.push('/products/new'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
    );
  }

  void _confirmDelete(Product product) {
    showDialog<void>(
      context: context,
      builder: (_) => ScConfirmationDialog(
        title: 'Eliminar producto',
        message:
            '¿Eliminar "${product.name}"? Esta acción no se puede deshacer.',
        confirmLabel: 'Eliminar',
        confirmColor: AppColors.danger,
        onConfirm: () {
          context.pop();
          context.read<ProductsCubit>().deleteProduct(product.id!);
        },
      ),
    );
  }
}
