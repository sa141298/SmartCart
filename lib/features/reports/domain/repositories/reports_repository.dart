import 'package:smartcart/features/reports/domain/entities/report_entities.dart';

abstract class ReportsRepository {
  Future<List<MonthlyReportEntity>> getMonthlySpending({int months = 6});
  Future<List<CategoryBreakdownEntity>> getCategoryBreakdown();
  Future<List<PriceHistoryEntity>> getPriceHistory(int productId);
}
