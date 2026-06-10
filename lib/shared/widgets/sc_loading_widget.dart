import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smartcart/core/theme/app_colors.dart';

class ScLoadingWidget extends StatelessWidget {
  final int itemCount;

  const ScLoadingWidget({
    super.key,
    this.itemCount = 6,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: itemCount,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => const _ShimmerCard(),
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  const _ShimmerCard();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? AppColors.cardDark : AppColors.borderLight,
      highlightColor: isDark ? AppColors.surfaceDark : AppColors.backgroundLight,
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
