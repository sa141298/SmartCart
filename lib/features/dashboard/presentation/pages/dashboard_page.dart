import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/core/theme/cubit/theme_cubit.dart';
import 'package:smartcart/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:smartcart/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:smartcart/features/dashboard/presentation/widgets/budget_summary_card.dart';
import 'package:smartcart/features/dashboard/presentation/widgets/recent_purchase_card.dart';
import 'package:smartcart/features/dashboard/presentation/widgets/restock_alert_card.dart';
import 'package:smartcart/shared/widgets/sc_error_widget.dart';
import 'package:smartcart/shared/widgets/sc_loading_widget.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    context.read<DashboardCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SmartCart'),
        actions: [
          BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeMode) {
              return IconButton(
                icon: Icon(themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode),
                tooltip: 'Cambiar tema',
                onPressed: () => context.read<ThemeCubit>().toggle(),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Historial de compras',
            onPressed: () => context.push('/purchases'),
          ),
          IconButton(
            icon: const Icon(Icons.inventory_2_outlined),
            onPressed: () => context.push('/inventory'),
          ),
        ],
      ),
      body: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading) return const ScLoadingWidget();
          if (state is DashboardError) {
            return ScErrorWidget(
              message: state.message,
              onRetry: () => context.read<DashboardCubit>().load(),
            );
          }
          if (state is DashboardLoaded) {
            return RefreshIndicator(
              onRefresh: () => context.read<DashboardCubit>().load(),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (state.activeBudget != null)
                    BudgetSummaryCard(summary: state.activeBudget!),
                  if (state.activeBudget == null)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.account_balance_wallet, color: AppColors.primary),
                        title: const Text('Sin presupuesto activo'),
                        subtitle: const Text('Crea uno para controlar tus gastos'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.go('/budget'),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Text('Compras recientes', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (state.recentPurchases.isEmpty)
                    const Text('No hay compras registradas')
                  else
                    ...state.recentPurchases.map(
                      (p) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: RecentPurchaseCard(
                          purchase: p,
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Text('Reposición', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (state.restockAlerts.isEmpty)
                    const Text('Todo en stock')
                  else
                    RestockAlertCard(items: state.restockAlerts),
                ],
              ),
            );
          }
          return const ScLoadingWidget();
        },
      ),
    );
  }
}
