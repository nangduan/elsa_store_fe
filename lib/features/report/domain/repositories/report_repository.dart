import '../entities/report.dart';

abstract interface class ReportRepository {
  Future<DashboardStats> dashboard({int? storeId});

  /// Đặt mục tiêu doanh thu tháng ([target] null = bỏ), trả tổng quan mới.
  Future<DashboardStats> setRevenueTarget(double? target);

  /// Tải mọi số liệu của kỳ [from]–[to] cùng lúc; [storeRanking] = kèm xếp hạng cửa hàng (ADMIN xem toàn sàn).
  Future<ReportBundle> bundle({
    required DateTime from,
    required DateTime to,
    required ReportGroupBy groupBy,
    int? storeId,
    bool storeRanking = false,
  });

  /// Tệp Excel nhiều sheet của kỳ báo cáo.
  Future<List<int>> exportExcel({
    required DateTime from,
    required DateTime to,
    int? storeId,
  });
}
