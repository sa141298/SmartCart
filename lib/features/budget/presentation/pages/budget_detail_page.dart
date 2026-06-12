import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartcart/core/di/injection.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/core/utils/currency_formatter.dart';
import 'package:smartcart/features/budget/presentation/cubit/budget_cubit.dart';
import 'package:smartcart/features/budget/presentation/cubit/budget_state.dart';
import 'package:smartcart/features/budget/presentation/widgets/budget_progress_ring.dart';
import 'package:smartcart/features/shopping/domain/repositories/shopping_repository.dart';
import 'package:smartcart/shared/widgets/sc_app_bar.dart';
import 'package:smartcart/shared/widgets/sc_error_widget.dart';
import 'package:smartcart/shared/widgets/sc_loading_widget.dart';

class BudgetDetailPage extends StatefulWidget {
  final int budgetId;
  const BudgetDetailPage({super.key, required this.budgetId});

  @override
  State<BudgetDetailPage> createState() => _BudgetDetailPageState();
}

class _BudgetDetailPageState extends State<BudgetDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<BudgetCubit>().loadDetail(widget.budgetId);
  }

  Future<void> _addList() async {
    final repo = getIt<ShoppingRepository>();
    final available = await repo.getActiveLists();
    final unassigned =
        available.where((l) => l.budgetId == null || l.budgetId == widget.budgetId).toList();

    if (!mounted) return;

    if (unassigned.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay listas disponibles para agregar')),
      );
      return;
    }

    final selected = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Seleccionar lista'),
        children: unassigned.map((l) => SimpleDialogOption(
          onPressed: () => Navigator.pop(ctx, l.id),
          child: ListTile(
            title: Text(l.name),
            subtitle: Text('${CurrencyFormatter.format(l.estimatedTotal)} · ${l.items.length} artículos'),
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
        )).toList(),
      ),
    );

    if (selected == null || !mounted) return;

    final list = unassigned.firstWhere((l) => l.id == selected);
    await repo.updateList(list.copyWith(budgetId: widget.budgetId));
    if (mounted) context.read<BudgetCubit>().loadDetail(widget.budgetId);
  }

  Future<void> _resetBudget() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Resetear presupuesto'),
        content: const Text(
          'Se resetearán todas las listas vinculadas: los artículos volverán a estado "sin comprar" y las listas se reactivarán.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Resetear')),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    final state = context.read<BudgetCubit>().state;
    if (state is! BudgetDetailLoaded) return;
    final repo = getIt<ShoppingRepository>();
    for (final list in state.summary.shoppingLists) {
      await repo.resetList(list.id!);
    }
    if (mounted) context.read<BudgetCubit>().loadDetail(widget.budgetId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ScAppBar(
        title: 'Detalle presupuesto',
        showBack: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Resetear presupuesto',
            onPressed: () => _resetBudget(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'budget_detail_add_list',
        onPressed: () => _addList(),
        icon: const Icon(Icons.add),
        label: const Text('Agregar lista'),
      ),
      body: BlocBuilder<BudgetCubit, BudgetState>(
        builder: (context, state) {
          if (state is BudgetLoading) return const ScLoadingWidget();
          if (state is BudgetError) {
            return ScErrorWidget(
              message: state.message,
              onRetry: () => context.read<BudgetCubit>().loadDetail(widget.budgetId),
            );
          }
          if (state is BudgetDetailLoaded) {
            final s = state.summary;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Center(child: BudgetProgressRing(progress: s.progressPercent)),
                const SizedBox(height: 16),
                Text(s.budget.name, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  'Planeado: ${CurrencyFormatter.format(s.plannedTotal)} / ${CurrencyFormatter.format(s.budget.totalAmount)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (s.remainingAmount >= 0)
                  Text(
                    'Disponible: ${CurrencyFormatter.format(s.remainingAmount)}',
                    style: const TextStyle(color: AppColors.success),
                  )
                else
                  Text(
                    'Excedido: ${CurrencyFormatter.format(-s.remainingAmount)}',
                    style: const TextStyle(color: AppColors.danger),
                  ),
                const SizedBox(height: 8),
                Text(
                  '${s.shoppingLists.length} lista(s) vinculada(s)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                if (s.shoppingLists.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'Agrega listas de compra a este presupuesto',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  )
                else
                  ...s.shoppingLists.map(
                    (l) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        onTap: () => context.push('/shopping/${l.id}'),
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(l.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium),
                                  ),
                                  Text(
                                    CurrencyFormatter.format(l.estimatedTotal),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              LinearProgressIndicator(
                                value: l.progress,
                                color: AppColors.primary,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${l.purchasedCount}/${l.totalCount} artículos',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          }
          return const ScLoadingWidget();
        },
      ),
    );
  }
}
