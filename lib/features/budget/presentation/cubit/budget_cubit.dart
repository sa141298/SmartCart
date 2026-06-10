import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:smartcart/core/domain/free_version_guard.dart';
import 'package:smartcart/features/budget/domain/entities/budget.dart';
import 'package:smartcart/features/budget/domain/repositories/budget_repository.dart';
import 'package:smartcart/features/budget/domain/entities/budget_summary.dart';
import 'package:smartcart/features/budget/domain/usecases/budget_usecases.dart';
import 'package:smartcart/features/budget/presentation/cubit/budget_state.dart';

@injectable
class BudgetCubit extends Cubit<BudgetState> {
  final GetBudgets _getBudgets;
  final CreateBudget _createBudget;
  final GetBudgetSummary _getSummary;
  final FreeVersionGuard _guard;
  final BudgetRepository _repo;

  StreamSubscription<List<BudgetEntity>>? _listSub;
  StreamSubscription<BudgetSummary>? _detailSub;

  BudgetCubit(
    this._getBudgets,
    this._createBudget,
    this._getSummary,
    this._guard,
    this._repo,
  ) : super(BudgetLoading());

  void loadBudgets() {
    emit(BudgetLoading());
    _listSub?.cancel();
    _listSub = _getBudgets().listen(
      (b) {
        if (!isClosed) emit(BudgetsLoaded(b));
      },
      onError: (Object e) {
        if (!isClosed) emit(BudgetError(e.toString()));
      },
    );
  }

  void loadDetail(int id) {
    emit(BudgetLoading());
    _detailSub?.cancel();
    _detailSub = _getSummary(id).listen(
      (s) {
        if (!isClosed) emit(BudgetDetailLoaded(s));
      },
      onError: (Object e) {
        if (!isClosed) emit(BudgetError(e.toString()));
      },
    );
  }

  Future<bool> create(BudgetEntity budget) async {
    if (!await _guard.canCreateBudget(_repo)) {
      if (!isClosed) {
        emit(const BudgetLimitReached(
          'Límite alcanzado: máximo 1 presupuesto activo en la versión gratuita.',
        ));
      }
      return false;
    }
    try {
      await _createBudget(budget);
      return true;
    } catch (e) {
      if (!isClosed) emit(BudgetError(e.toString()));
      return false;
    }
  }

  @override
  Future<void> close() {
    _listSub?.cancel();
    _detailSub?.cancel();
    return super.close();
  }
}
