import 'package:injectable/injectable.dart';

import '../entities/report.dart';
import '../repositories/report_repository.dart';

@injectable
class GetDashboard {
  const GetDashboard(this._repository);

  final ReportRepository _repository;

  Future<DashboardStats> call({int? storeId}) => _repository.dashboard(storeId: storeId);
}

@injectable
class SetRevenueTarget {
  const SetRevenueTarget(this._repository);

  final ReportRepository _repository;

  Future<DashboardStats> call(double? target) => _repository.setRevenueTarget(target);
}

@injectable
class GetReportBundle {
  const GetReportBundle(this._repository);

  final ReportRepository _repository;

  Future<ReportBundle> call({
    required DateTime from,
    required DateTime to,
    required ReportGroupBy groupBy,
    int? storeId,
    bool storeRanking = false,
  }) =>
      _repository.bundle(from: from, to: to, groupBy: groupBy, storeId: storeId, storeRanking: storeRanking);
}

@injectable
class ExportReport {
  const ExportReport(this._repository);

  final ReportRepository _repository;

  Future<List<int>> call({required DateTime from, required DateTime to, int? storeId}) =>
      _repository.exportExcel(from: from, to: to, storeId: storeId);
}
