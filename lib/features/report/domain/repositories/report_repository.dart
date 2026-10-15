import '../entities/report.dart';

abstract interface class ReportRepository {
  Future<DashboardStats> dashboard({int? storeId});

  /// Tải mọi số liệu của kỳ [from]–[to] cùng lúc.
  Future<ReportBundle> bundle({
    required DateTime from,
    required DateTime to,
    required ReportGroupBy groupBy,
    int? storeId,
  });

  /// Tệp Excel nhiều sheet của kỳ báo cáo.
  Future<List<int>> exportExcel({
    required DateTime from,
    required DateTime to,
    int? storeId,
  });
}
