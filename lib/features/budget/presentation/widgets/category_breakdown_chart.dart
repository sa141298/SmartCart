import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_cubit.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_state.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_item.dart';
import 'package:smartcart/shared/models/category.dart';

class CategoryBreakdownChart extends StatelessWidget {
  final List<ShoppingItemEntity> items;
  const CategoryBreakdownChart({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Text('Sin artículos registrados aún');
    }
    final catLookup = context.select<CategoryCubit, Map<String, Color>>((c) {
      if (c.state is CategoriesLoaded) {
        return {
          for (final cat in (c.state as CategoriesLoaded).categories)
            cat.name: Color(cat.colorValue),
        };
      }
      return {};
    });
    final byCategory = <String, double>{};
    for (final e in items) {
      final cat = e.category;
      byCategory[cat] =
          (byCategory[cat] ?? 0) + (e.estimatedPrice * e.quantityToBuy);
    }
    final sections = byCategory.entries.map((e) {
      final color = catLookup[e.key] ?? ProductCategory.fromString(e.key).color;
      return PieChartSectionData(
        value: e.value,
        color: color,
        title: '',
        radius: 40,
      );
    }).toList();

    return SizedBox(
      height: 160,
      child: PieChart(PieChartData(sections: sections, centerSpaceRadius: 30)),
    );
  }
}
