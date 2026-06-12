import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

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
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? colors.surfaceContainer : colors.surfaceContainerHighest,
      highlightColor: isDark ? colors.surfaceContainerHighest : colors.surface,
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: isDark ? colors.surfaceContainerHigh : colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
