import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/utils/file_saver.dart';
import '../../../core/utils/formatters.dart';
import '../domain/entities/report.dart';
import '../domain/usecases/report_usecases.dart';

/// Kỳ báo cáo chọn nhanh.
enum ReportPreset {
  last7('7 ngày'),
  last30('30 ngày'),
  thisMonth('Tháng này'),
  thisYear('Năm nay'),
  custom('Tuỳ chọn');

  const ReportPreset(this.label);

  final String label;
}

class ReportRange {
  const ReportRange(this.from, this.to);

  final DateTime from;
  final DateTime to;

  int get days => to.difference(from).inDays + 1;

  static ReportRange of(ReportPreset preset, [DateTime? now]) {
    final today = _day(now ?? DateTime.now());
    return switch (preset) {
      ReportPreset.last7 => ReportRange(today.subtract(const Duration(days: 6)), today),
      ReportPreset.last30 => ReportRange(today.subtract(const Duration(days: 29)), today),
      ReportPreset.thisMonth => ReportRange(DateTime(today.year, today.month), today),
      ReportPreset.thisYear => ReportRange(DateTime(today.year), today),
      ReportPreset.custom => ReportRange(today.subtract(const Duration(days: 29)), today),
    };
  }

  static DateTime _day(DateTime value) => DateTime(value.year, value.month, value.day);
}

/// Số liệu báo cáo của một kỳ: đổi kỳ / mốc gộp thì tải lại; xuất Excel cho cùng kỳ.
@injectable
class ReportsCubit extends LoadCubit<ReportBundle> {
  ReportsCubit(this._bundle, this._export);

  final GetReportBundle _bundle;
  final ExportReport _export;

  int? storeId;

  /// ADMIN xem toàn sàn: kèm bảng xếp hạng cửa hàng.
  bool storeRanking = false;
  ReportPreset preset = ReportPreset.last30;
  ReportRange range = ReportRange.of(ReportPreset.last30);
  ReportGroupBy groupBy = ReportGroupBy.day;

  ReportsCubit init({int? storeId, bool storeRanking = false}) {
    this.storeId = storeId;
    this.storeRanking = storeRanking && storeId == null;
    return this;
  }

  @override
  Future<void> load() => guard(
        () => _bundle(
          from: range.from,
          to: range.to,
          groupBy: groupBy,
          storeId: storeId,
          storeRanking: storeRanking,
        ),
      );

  Future<void> selectPreset(ReportPreset value) {
    preset = value;
    range = ReportRange.of(value);
    groupBy = switch (value) {
      ReportPreset.thisYear => ReportGroupBy.month,
      _ => ReportGroupBy.day,
    };
    return load();
  }

  Future<void> selectRange(DateTime from, DateTime to) {
    preset = ReportPreset.custom;
    range = ReportRange(from, to);
    groupBy = range.days > 92 ? ReportGroupBy.month : ReportGroupBy.day;
    return load();
  }

  Future<void> selectGroupBy(ReportGroupBy value) {
    if (value == groupBy) return Future.value();
    groupBy = value;
    return load();
  }

  /// Tạo và lưu tệp Excel; trả tên tệp đã lưu, `null` khi người dùng huỷ.
  Future<String?> exportExcel() async {
    final bytes = await _export(from: range.from, to: range.to, storeId: storeId);
    final name = 'bao-cao-${Fmt.apiDate(range.from)}_${Fmt.apiDate(range.to)}.xlsx';
    final saved = await FileSaver.save(bytes: bytes, fileName: name);
    return saved ? name : null;
  }
}
