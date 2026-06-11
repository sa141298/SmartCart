import 'package:smartcart/features/shopping/domain/entities/purchase_history_item.dart';

class PurchaseHistoryEntity {
  final int? id;
  final int listId;
  final String listName;
  final double totalAmount;
  final DateTime purchasedAt;
  final List<PurchaseHistoryItemEntity> items;

  PurchaseHistoryEntity({
    this.id,
    required this.listId,
    required this.listName,
    required this.totalAmount,
    required this.purchasedAt,
    this.items = const [],
  });
}
