import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/core/utils/currency_formatter.dart';
import 'package:smartcart/features/reports/domain/entities/report_entities.dart';

class MonthlyBarChart extends StatelessWidget {
  final List<MonthlyReportEntity> data;
  const MonthlyBarChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const Text('Sin datos');
    final maxY = data.map((d) => d.totalSpent).reduce((a, b) => a > b ? a : b);
    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          maxY: maxY == 0 ? 100 : maxY * 1.2,
          barGroups: List.generate(data.length, (i) {
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: data[i].totalSpent,
                  color: AppColors.primary,
                  width: 16,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            );
          }),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) {
                  final i = v.toInt();
                  if (i < 0 || i >= data.length) return const SizedBox.shrink();
                  return Text('${data[i].month}/${data[i].year % 100}', style: const TextStyle(fontSize: 10));
                },
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }
}

class CategoryDonutChart extends StatelessWidget {
  final List<CategoryBreakdownEntity> data;
  const CategoryDonutChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const Text('Sin datos');
    final colors = [
      AppColors.catMeat,
      AppColors.catDairy,
      AppColors.catGrains,
      AppColors.catCleaning,
      AppColors.catFruits,
      AppColors.catPersonal,
      AppColors.catOther,
    ];
    return Column(
      children: [
        SizedBox(
          height: 160,
          child: PieChart(
            PieChartData(
              sections: List.generate(data.length, (i) {
                return PieChartSectionData(
                  value: data[i].amount,
                  color: colors[i % colors.length],
                  title: '',
                  radius: 40,
                );
              }),
              centerSpaceRadius: 30,
            ),
          ),
        ),
        ...data.map(
          (d) => ListTile(
            dense: true,
            title: Text(d.category),
            trailing: Text(CurrencyFormatter.format(d.amount)),
          ),
        ),
      ],
    );
  }
}
