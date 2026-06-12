import 'dart:async';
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

  StreamSubscription? _budgetSub;
  StreamSubscription? _listsSub;
  bool _isLoading = false;

  DashboardCubit(this._budgetRepo, this._shoppingRepo, this._restock)
      : super(DashboardLoading()) {
    _subscribe();
  }

  void _subscribe() {
    _budgetSub = _budgetRepo.watchBudgets().listen((_) => _onDataChanged());
    _listsSub = _shoppingRepo.watchActiveLists().listen((_) => _onDataChanged());
  }

  void _onDataChanged() {
    if (!_isLoading) load();
  }

  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    emit(DashboardLoading());
    try {
      final budgets = await _budgetRepo
          .getBudgets()
          .timeout(const Duration(seconds: 10), onTimeout: () => []);
      final active = budgets.where((b) => b.status == 'active').toList();
      final budgetSummary = active.isNotEmpty
          ? await _budgetRepo.getBudgetSummary(active.first.id!)
          : null;
      final purchases = await _shoppingRepo.getAllPurchaseHistory();
      final restock = await _restock()
          .first
          .timeout(const Duration(seconds: 10), onTimeout: () => []);

      if (!isClosed) {
        emit(DashboardLoaded(
          activeBudget: budgetSummary,
          recentPurchases: purchases.take(5).toList(),
          restockAlerts: restock.take(5).toList(),
        ));
      }
    } catch (e) {
      if (!isClosed) emit(DashboardError(e.toString()));
    } finally {
      _isLoading = false;
    }
  }

  @override
  Future<void> close() {
    _budgetSub?.cancel();
    _listsSub?.cancel();
    return super.close();
  }
}
