import 'package:flutter/material.dart';
import 'package:smartcart/core/constants/app_constants.dart';

class UnitText extends StatelessWidget {
  final String unit;

  const UnitText({super.key, required this.unit});

  @override
  Widget build(BuildContext context) {
    final match = AppConstants.productUnits.cast<ProductUnit?>().firstWhere(
      (u) => u!.abbr == unit || u.name == unit,
      orElse: () => null,
    );

    if (match == null) return _chip(context, unit);

    final fullName = match.name;
    final abbr = match.abbr;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth > 0
            ? constraints.maxWidth
            : double.infinity;

        if (availableWidth >= double.infinity) {
          return _chip(context, fullName);
        }

        final style = Theme.of(context).textTheme.labelSmall ?? const TextStyle(fontSize: 11);
        final painter = TextPainter(
          text: TextSpan(text: fullName, style: style),
          maxLines: 1,
          textDirection: Directionality.of(context),
        )..layout(maxWidth: availableWidth);

        if (!painter.didExceedMaxLines) {
          return _chip(context, fullName);
        }

        return _chip(context, abbr);
      },
    );
  }

  Widget _chip(BuildContext context, String text) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: cs.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
