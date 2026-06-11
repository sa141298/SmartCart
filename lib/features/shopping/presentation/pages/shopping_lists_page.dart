import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/features/shopping/presentation/cubit/shopping_cubit.dart';
import 'package:smartcart/features/shopping/presentation/cubit/shopping_state.dart';
import 'package:smartcart/features/shopping/presentation/widgets/shopping_list_card.dart';
import 'package:smartcart/shared/widgets/sc_app_bar.dart';
import 'package:smartcart/shared/widgets/sc_empty_state.dart';
import 'package:smartcart/shared/widgets/sc_error_widget.dart';
import 'package:smartcart/shared/widgets/sc_loading_widget.dart';

class ShoppingListsPage extends StatefulWidget {
  const ShoppingListsPage({super.key});

  @override
  State<ShoppingListsPage> createState() => _ShoppingListsPageState();
}

class _ShoppingListsPageState extends State<ShoppingListsPage> {
  @override
  void initState() {
    super.initState();
    context.read<ShoppingCubit>().loadLists();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ScAppBar(title: 'Listas de compra'),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'shopping_lists_new',
        onPressed: () => context.push('/shopping/new'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nueva lista'),
      ),
      body: BlocConsumer<ShoppingCubit, ShoppingState>(
        listener: (context, state) {
          if (state is ShoppingLimitReached) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          if (state is ShoppingLoading) return const ScLoadingWidget();
          if (state is ShoppingError) {
            return ScErrorWidget(
              message: state.message,
              onRetry: () => context.read<ShoppingCubit>().loadLists(),
            );
          }
          if (state is ShoppingListsLoaded) {
            if (state.lists.isEmpty) {
              return ScEmptyState(
                icon: Icons.list_alt_outlined,
                title: 'Sin listas activas',
                subtitle: 'Crea tu primera lista de compras',
                actionLabel: 'Crear lista',
                onAction: () => context.push('/shopping/new'),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.lists.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) => ShoppingListCard(
                list: state.lists[i],
                onTap: () => context.push('/shopping/${state.lists[i].id}'),
              ),
            );
          }
          return const ScLoadingWidget();
        },
      ),
    );
  }
}
