import 'package:injectable/injectable.dart';
import 'package:smartcart/features/reports/domain/entities/report_entities.dart';
import 'package:smartcart/features/reports/domain/repositories/reports_repository.dart';

@lazySingleton
class GetMonthlySpending {
  final ReportsRepository _repo;
  GetMonthlySpending(this._repo);
  Future<List<MonthlyReportEntity>> call({int months = 6}) =>
      _repo.getMonthlySpending(months: months);
}

@lazySingleton
class GetCategoryBreakdown {
  final ReportsRepository _repo;
  GetCategoryBreakdown(this._repo);
  Future<List<CategoryBreakdownEntity>> call() => _repo.getCategoryBreakdown();
}

@lazySingleton
class GetPriceHistory {
  final ReportsRepository _repo;
  GetPriceHistory(this._repo);
  Future<List<PriceHistoryEntity>> call(int productId) =>
      _repo.getPriceHistory(productId);
}
