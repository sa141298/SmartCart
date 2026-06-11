class PurchaseHistoryItemEntity {
  final int? id;
  final int? purchaseHistoryId;
  final String productName;
  final String category;
  final int quantityBought;
  final double realPrice;
  final double lineTotal;

  PurchaseHistoryItemEntity({
    this.id,
    this.purchaseHistoryId,
    required this.productName,
    required this.category,
    required this.quantityBought,
    required this.realPrice,
    required this.lineTotal,
  });
}
