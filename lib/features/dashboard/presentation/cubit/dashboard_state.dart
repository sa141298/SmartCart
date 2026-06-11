import 'package:equatable/equatable.dart';
import 'package:smartcart/features/budget/domain/entities/budget_summary.dart';
import 'package:smartcart/features/inventory/domain/entities/inventory_item.dart';
import 'package:smartcart/features/shopping/domain/entities/purchase_history.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();
  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {}
class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final BudgetSummary? activeBudget;
  final List<PurchaseHistoryEntity> recentPurchases;
  final List<InventoryItemEntity> restockAlerts;

  const DashboardLoaded({
    this.activeBudget,
    required this.recentPurchases,
    required this.restockAlerts,
  });

  @override
  List<Object?> get props => [activeBudget, recentPurchases, restockAlerts];
}

class DashboardError extends DashboardState {
  final String message;
  const DashboardError(this.message);
  @override
  List<Object?> get props => [message];
}
