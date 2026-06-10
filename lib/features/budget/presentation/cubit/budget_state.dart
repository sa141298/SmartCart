import 'package:equatable/equatable.dart';
import 'package:smartcart/features/budget/domain/entities/budget.dart';
import 'package:smartcart/features/budget/domain/entities/budget_summary.dart';

abstract class BudgetState extends Equatable {
  const BudgetState();
  @override
  List<Object?> get props => [];
}

class BudgetInitial extends BudgetState {}
class BudgetLoading extends BudgetState {}

class BudgetsLoaded extends BudgetState {
  final List<BudgetEntity> budgets;
  const BudgetsLoaded(this.budgets);
  @override
  List<Object?> get props => [budgets];
}

class BudgetDetailLoaded extends BudgetState {
  final BudgetSummary summary;
  const BudgetDetailLoaded(this.summary);
  @override
  List<Object?> get props => [summary];
}

class BudgetLimitReached extends BudgetState {
  final String message;
  const BudgetLimitReached(this.message);
  @override
  List<Object?> get props => [message];
}

class BudgetError extends BudgetState {
  final String message;
  const BudgetError(this.message);
  @override
  List<Object?> get props => [message];
}
