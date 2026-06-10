import 'package:equatable/equatable.dart';

class BudgetEntity extends Equatable {
  final int? id;
  final String name;
  final double totalAmount;
  final String period;
  final DateTime startDate;
  final DateTime endDate;
  final String status;
  final DateTime createdAt;

  const BudgetEntity({
    this.id,
    required this.name,
    required this.totalAmount,
    required this.period,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.createdAt,
  });

  BudgetEntity copyWith({
    int? id,
    String? name,
    double? totalAmount,
    String? period,
    DateTime? startDate,
    DateTime? endDate,
    String? status,
    DateTime? createdAt,
  }) {
    return BudgetEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      totalAmount: totalAmount ?? this.totalAmount,
      period: period ?? this.period,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props =>
      [id, name, totalAmount, period, startDate, endDate, status, createdAt];
}
