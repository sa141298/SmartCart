import 'package:equatable/equatable.dart';

class MonthlyReportEntity extends Equatable {
  final int month;
  final int year;
  final double totalSpent;
  final int purchaseCount;

  const MonthlyReportEntity({
    required this.month,
    required this.year,
    required this.totalSpent,
    required this.purchaseCount,
  });

  @override
  List<Object?> get props => [month, year, totalSpent, purchaseCount];
}

class CategoryBreakdownEntity extends Equatable {
  final String category;
  final double amount;

  const CategoryBreakdownEntity({required this.category, required this.amount});

  @override
  List<Object?> get props => [category, amount];
}

class PriceHistoryEntity extends Equatable {
  final int productId;
  final String productName;
  final double price;
  final DateTime recordedAt;

  const PriceHistoryEntity({
    required this.productId,
    required this.productName,
    required this.price,
    required this.recordedAt,
  });

  @override
  List<Object?> get props => [productId, productName, price, recordedAt];
}
