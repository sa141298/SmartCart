import 'package:equatable/equatable.dart';
import 'package:smartcart/features/reports/domain/entities/report_entities.dart';

abstract class ReportsState extends Equatable {
  const ReportsState();
  @override
  List<Object?> get props => [];
}

class ReportsInitial extends ReportsState {}
class ReportsLoading extends ReportsState {}

class ReportsLoaded extends ReportsState {
  final List<MonthlyReportEntity> monthly;
  final List<CategoryBreakdownEntity> categories;
  const ReportsLoaded({required this.monthly, required this.categories});
  @override
  List<Object?> get props => [monthly, categories];
}

class ReportsError extends ReportsState {
  final String message;
  const ReportsError(this.message);
  @override
  List<Object?> get props => [message];
}
