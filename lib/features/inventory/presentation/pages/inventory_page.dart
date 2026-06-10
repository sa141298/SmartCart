import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/features/inventory/presentation/cubit/inventory_cubit.dart';
import 'package:smartcart/features/inventory/presentation/cubit/inventory_state.dart';
import 'package:smartcart/features/inventory/presentation/widgets/inventory_item_card.dart';
import 'package:smartcart/shared/widgets/sc_app_bar.dart';
import 'package:smartcart/shared/widgets/sc_empty_state.dart';
import 'package:smartcart/shared/widgets/sc_error_widget.dart';
import 'package:smartcart/shared/widgets/sc_loading_widget.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  @override
  void initState() {
    super.initState();
    context.read<InventoryCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ScAppBar(title: 'Inventario'),
      body: BlocBuilder<InventoryCubit, InventoryState>(
        builder: (context, state) {
          if (state is InventoryLoading) return const ScLoadingWidget();
          if (state is InventoryError) {
            return ScErrorWidget(
              message: state.message,
              onRetry: () => context.read<InventoryCubit>().load(),
            );
          }
          if (state is InventoryLoaded) {
            if (state.items.isEmpty) {
              return const ScEmptyState(
                icon: Icons.inventory_2_outlined,
                title: 'Inventario vacío',
                subtitle: 'El stock se actualiza al registrar productos',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) => InventoryItemCard(item: state.items[i]),
            );
          }
          return const ScLoadingWidget();
        },
      ),
    );
  }
}
