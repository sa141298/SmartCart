import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartcart/core/utils/currency_formatter.dart';
import 'package:smartcart/core/utils/date_formatter.dart';
import 'package:smartcart/features/shopping/domain/entities/purchase_history.dart';

class RecentPurchaseCard extends StatelessWidget {
  final PurchaseHistoryEntity purchase;

  const RecentPurchaseCard({super.key, required this.purchase});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Colors.green,
          child: Icon(Icons.check, color: Colors.white),
        ),
        title: Text(purchase.listName),
        subtitle: Text(DateFormatter.formatRelative(purchase.purchasedAt)),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              CurrencyFormatter.format(purchase.totalAmount),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            Text(
              '${purchase.items.length} artículos',
              style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ],
        ),
        onTap: () => context.push('/purchases/${purchase.id}', extra: purchase),
      ),
    );
  }
}
