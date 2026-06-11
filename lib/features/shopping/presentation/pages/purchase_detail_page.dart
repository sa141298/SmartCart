import 'package:flutter/material.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/core/utils/currency_formatter.dart';
import 'package:smartcart/core/utils/date_formatter.dart';
import 'package:smartcart/features/shopping/domain/entities/purchase_history.dart';
import 'package:smartcart/features/shopping/domain/entities/purchase_history_item.dart';
import 'package:smartcart/shared/models/category.dart';
import 'package:smartcart/shared/widgets/sc_app_bar.dart';

class PurchaseDetailPage extends StatelessWidget {
  final PurchaseHistoryEntity purchase;

  const PurchaseDetailPage({super.key, required this.purchase});

  @override
  Widget build(BuildContext context) {
    final grouped = <String, List<PurchaseHistoryItemEntity>>{};
    for (final item in purchase.items) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }

    final sections = grouped.entries.map((e) {
      final cat = ProductCategory.fromString(e.key);
      final subtotal = e.value.fold<double>(0, (s, i) => s + i.lineTotal);
      return _PurchaseCategorySection(cat: cat, items: e.value, subtotal: subtotal);
    }).toList()..sort((a, b) => b.subtotal.compareTo(a.subtotal));

    final flatList = <dynamic>[];
    for (final s in sections) {
      flatList.add(s);
      flatList.addAll(s.items);
    }

    return Scaffold(
      appBar: ScAppBar(title: purchase.listName, showBack: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            DateFormatter.formatDateTime(purchase.purchasedAt),
            style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          Text(
            '${purchase.items.length} artículos · Total ${CurrencyFormatter.format(purchase.totalAmount)}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
          ),
          const Divider(height: 24),
          for (final entry in flatList)
            if (entry is _PurchaseCategorySection)
              _CategoryHeader(section: entry)
            else
              _ItemRow(item: entry as PurchaseHistoryItemEntity),
        ],
      ),
    );
  }
}

class _PurchaseCategorySection {
  final ProductCategory cat;
  final List<PurchaseHistoryItemEntity> items;
  final double subtotal;
  _PurchaseCategorySection({required this.cat, required this.items, required this.subtotal});
}

class _CategoryHeader extends StatelessWidget {
  final _PurchaseCategorySection section;
  const _CategoryHeader({required this.section});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Row(
        children: [
          Icon(section.cat.icon, size: 18, color: section.cat.color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              '${section.cat.displayName} (${section.items.length})',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ),
          Text(
            CurrencyFormatter.format(section.subtotal),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final PurchaseHistoryItemEntity item;
  const _ItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(item.productName, style: const TextStyle(fontSize: 14)),
          ),
          Text(
            '${item.quantityBought} × ${CurrencyFormatter.format(item.realPrice)}',
            style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 80,
            child: Text(
              CurrencyFormatter.format(item.lineTotal),
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
