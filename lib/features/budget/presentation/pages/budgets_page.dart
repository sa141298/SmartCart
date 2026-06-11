import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/features/budget/presentation/cubit/budget_cubit.dart';
import 'package:smartcart/features/budget/presentation/cubit/budget_state.dart';
import 'package:smartcart/features/budget/presentation/widgets/budget_card.dart';
import 'package:smartcart/shared/widgets/sc_app_bar.dart';
import 'package:smartcart/shared/widgets/sc_empty_state.dart';
import 'package:smartcart/shared/widgets/sc_error_widget.dart';
import 'package:smartcart/shared/widgets/sc_loading_widget.dart';

class BudgetsPage extends StatefulWidget {
  const BudgetsPage({super.key});

  @override
  State<BudgetsPage> createState() => _BudgetsPageState();
}

class _BudgetsPageState extends State<BudgetsPage> {
  @override
  void initState() {
    super.initState();
    context.read<BudgetCubit>().loadBudgets();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ScAppBar(title: 'Presupuestos'),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'budgets_new',
        onPressed: () => context.push('/budget/new'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo'),
      ),
      body: BlocConsumer<BudgetCubit, BudgetState>(
        listener: (context, state) {
          if (state is BudgetLimitReached) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          if (state is BudgetLoading) return const ScLoadingWidget();
          if (state is BudgetError) {
            return ScErrorWidget(
              message: state.message,
              onRetry: () => context.read<BudgetCubit>().loadBudgets(),
            );
          }
          if (state is BudgetsLoaded) {
            if (state.budgets.isEmpty) {
              return ScEmptyState(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Sin presupuestos',
                subtitle: 'Crea un presupuesto para controlar tus gastos',
                actionLabel: 'Crear presupuesto',
                onAction: () => context.push('/budget/new'),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.budgets.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) => BudgetCard(
                budget: state.budgets[i],
                onTap: () => context.push('/budget/${state.budgets[i].id}'),
              ),
            );
          }
          return const ScLoadingWidget();
        },
      ),
    );
  }
}
