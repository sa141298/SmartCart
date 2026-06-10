import 'package:flutter/material.dart';
import 'package:smartcart/core/theme/app_colors.dart';

class BudgetProgressRing extends StatelessWidget {
  final double progress;
  const BudgetProgressRing({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final color = progress >= 1 ? AppColors.danger : AppColors.primary;
    return SizedBox(
      width: 120,
      height: 120,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress,
            strokeWidth: 10,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            color: color,
          ),
          Text('${(progress * 100).toInt()}%', style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
