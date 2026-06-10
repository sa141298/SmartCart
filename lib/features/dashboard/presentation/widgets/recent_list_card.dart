import 'package:flutter/material.dart';
import 'package:smartcart/core/utils/currency_formatter.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_list.dart';

class RecentListCard extends StatelessWidget {
  final ShoppingListEntity list;
  final VoidCallback onTap;

  const RecentListCard({super.key, required this.list, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircularProgressIndicator(value: list.progress),
        title: Text(list.name),
        subtitle: Text('${list.purchasedCount}/${list.totalCount} items'),
        trailing: Text(CurrencyFormatter.format(list.estimatedTotal)),
        onTap: onTap,
      ),
    );
  }
}
