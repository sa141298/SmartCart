import 'package:equatable/equatable.dart';
import 'package:smartcart/features/budget/domain/entities/budget.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_list.dart';

class BudgetSummary extends Equatable {
  final BudgetEntity budget;
  final List<ShoppingListEntity> shoppingLists;

  const BudgetSummary({required this.budget, this.shoppingLists = const []});

  double get plannedTotal =>
      shoppingLists.fold(0.0, (sum, l) => sum + l.estimatedTotal);
  double get consumedTotal =>
      shoppingLists.fold(0.0, (sum, l) => sum + l.realTotal);
  double get remainingAmount => budget.totalAmount - plannedTotal;
  double get remainingFromConsumed => budget.totalAmount - consumedTotal;
  double get progressPercent =>
      budget.totalAmount == 0
          ? 0
          : (plannedTotal / budget.totalAmount).clamp(0.0, 1.0);
  double get consumedPercent =>
      budget.totalAmount == 0
          ? 0
          : (consumedTotal / budget.totalAmount).clamp(0.0, 1.0);
  bool get isOverBudget => plannedTotal > budget.totalAmount;
  bool get isNearLimit => progressPercent >= 0.8;
  bool get isConsumedOverBudget => consumedTotal > budget.totalAmount;
  bool get isConsumedNearLimit => consumedPercent >= 0.8;

  @override
  List<Object?> get props => [budget, shoppingLists];
}
