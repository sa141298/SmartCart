import 'package:injectable/injectable.dart';
import 'package:smartcart/core/error/exceptions.dart';
import 'package:smartcart/features/reports/data/datasources/reports_local_datasource.dart';
import 'package:smartcart/features/reports/domain/entities/report_entities.dart';
import 'package:smartcart/features/reports/domain/repositories/reports_repository.dart';

@LazySingleton(as: ReportsRepository)
class ReportsRepositoryImpl implements ReportsRepository {
  final ReportsLocalDatasource _ds;
  ReportsRepositoryImpl(this._ds);

  @override
  Future<List<MonthlyReportEntity>> getMonthlySpending({int months = 6}) async {
    try {
      return _ds.getMonthlySpending(months: months);
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Future<List<CategoryBreakdownEntity>> getCategoryBreakdown() async {
    try {
      return _ds.getCategoryBreakdown();
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Future<List<PriceHistoryEntity>> getPriceHistory(int productId) async {
    try {
      return _ds.getPriceHistory(productId);
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }
}
