import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:smartcart/features/reports/domain/usecases/reports_usecases.dart';
import 'package:smartcart/features/reports/presentation/cubit/reports_state.dart';

@injectable
class ReportsCubit extends Cubit<ReportsState> {
  final GetMonthlySpending _monthly;
  final GetCategoryBreakdown _breakdown;

  ReportsCubit(this._monthly, this._breakdown) : super(ReportsLoading());

  Future<void> load() async {
    emit(ReportsLoading());
    try {
      final monthly = await _monthly();
      final categories = await _breakdown();
      if (!isClosed) emit(ReportsLoaded(monthly: monthly, categories: categories));
    } catch (e) {
      if (!isClosed) emit(ReportsError(e.toString()));
    }
  }
}
