import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_cubit.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_state.dart';
import 'package:smartcart/shared/widgets/sc_app_bar.dart';
import 'package:smartcart/shared/widgets/sc_loading_widget.dart';
import 'package:smartcart/shared/widgets/sc_confirmation_dialog.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  @override
  void initState() {
    super.initState();
    context.read<CategoryCubit>().load();
  }

  void _confirmDelete(int id, String name) {
    showDialog(
      context: context,
      builder: (_) => ScConfirmationDialog(
        title: 'Eliminar categoría',
        message: '¿Eliminar "$name"? Los productos con esta categoría se marcarán como "Otros".',
        confirmLabel: 'Eliminar',
        confirmColor: AppColors.danger,
        onConfirm: () => context.read<CategoryCubit>().delete(id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ScAppBar(title: 'Categorías', showBack: true),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'categories_new',
        onPressed: () => context.push('/categories/new'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nueva'),
      ),
      body: BlocBuilder<CategoryCubit, CategoryState>(
        builder: (context, state) {
          if (state is CategoryLoading) return const ScLoadingWidget();
          if (state is CategoryError) {
            return Center(
              child: Text(state.message, style: const TextStyle(color: AppColors.danger)),
            );
          }
          if (state is CategoriesLoaded) {
            if (state.categories.isEmpty) {
              return const Center(child: Text('No hay categorías'));
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.categories.length,
              separatorBuilder: (_, __) => const SizedBox(height: 4),
              itemBuilder: (context, i) {
                final cat = state.categories[i];
                final color = Color(cat.colorValue);
                return Card(
                  child: ListTile(
                    leading: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.label, color: color, size: 18),
                    ),
                    title: Text(cat.displayName),
                    subtitle: Text('${cat.name} · Orden: ${cat.sortOrder}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () => context.push('/categories/${cat.id}'),
                        ),
                        if (cat.name != 'other')
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.danger),
                            onPressed: () => _confirmDelete(cat.id!, cat.displayName),
                          ),
                      ],
                    ),
                  ),
                );
              },
            );
          }
          return const ScLoadingWidget();
        },
      ),
    );
  }
}
