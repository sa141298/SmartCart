import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/features/reports/presentation/cubit/reports_cubit.dart';
import 'package:smartcart/features/reports/presentation/cubit/reports_state.dart';
import 'package:smartcart/features/reports/presentation/widgets/category_donut_chart.dart';
import 'package:smartcart/features/reports/presentation/widgets/monthly_bar_chart.dart';
import 'package:smartcart/shared/widgets/sc_app_bar.dart';
import 'package:smartcart/shared/widgets/sc_error_widget.dart';
import 'package:smartcart/shared/widgets/sc_loading_widget.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  @override
  void initState() {
    super.initState();
    context.read<ReportsCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ScAppBar(title: 'Reportes'),
      body: BlocBuilder<ReportsCubit, ReportsState>(
        builder: (context, state) {
          if (state is ReportsLoading) return const ScLoadingWidget();
          if (state is ReportsError) {
            return ScErrorWidget(
              message: state.message,
              onRetry: () => context.read<ReportsCubit>().load(),
            );
          }
          if (state is ReportsLoaded) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Gasto mensual', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                MonthlyBarChart(data: state.monthly),
                const SizedBox(height: 24),
                Text('Por categoría', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                CategoryDonutChart(data: state.categories),
              ],
            );
          }
          return const ScLoadingWidget();
        },
      ),
    );
  }
}
