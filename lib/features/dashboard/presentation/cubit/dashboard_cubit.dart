import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:smartcart/features/budget/domain/repositories/budget_repository.dart';
import 'package:smartcart/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:smartcart/features/inventory/domain/usecases/inventory_usecases.dart';
import 'package:smartcart/features/shopping/domain/repositories/shopping_repository.dart';

@injectable
class DashboardCubit extends Cubit<DashboardState> {
  final BudgetRepository _budgetRepo;
  final ShoppingRepository _shoppingRepo;
  final GetRestockSuggestions _restock;

  DashboardCubit(this._budgetRepo, this._shoppingRepo, this._restock)
      : super(DashboardLoading());

  Future<void> load() async {
    emit(DashboardLoading());
    try {
      final budgets = await _budgetRepo.getBudgets();
      final active = budgets.where((b) => b.status == 'active').toList();
      final budgetSummary = active.isNotEmpty
          ? await _budgetRepo.getBudgetSummary(active.first.id!)
          : null;
      final lists = await _shoppingRepo.getActiveLists();
      final restock = await _restock().first;

      if (!isClosed) {
        emit(DashboardLoaded(
          activeBudget: budgetSummary,
          recentLists: lists.take(3).toList(),
          restockAlerts: restock.take(5).toList(),
        ));
      }
    } catch (e) {
      if (!isClosed) emit(DashboardError(e.toString()));
    }
  }
}
