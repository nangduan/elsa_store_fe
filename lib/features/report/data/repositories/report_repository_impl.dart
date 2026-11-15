import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/network/app_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/report.dart';
import '../../domain/repositories/report_repository.dart';
import '../datasources/report_api.dart';
import '../models/report_models.dart';

@LazySingleton(as: ReportRepository)
class ReportRepositoryImpl implements ReportRepository {
  ReportRepositoryImpl(this._api, this._dio);

  final ReportApi _api;
  final Dio _dio;

  @override
  Future<DashboardStats> dashboard({int? storeId}) async =>
      (await _api.dashboard(storeId)).parse(ReportModels.dashboard);

  @override
  Future<DashboardStats> setRevenueTarget(double? target) async =>
      (await _api.setRevenueTarget({'target': target})).parse(ReportModels.dashboard);

  @override
  Future<ReportBundle> bundle({
    required DateTime from,
    required DateTime to,
    required ReportGroupBy groupBy,
    int? storeId,
    bool storeRanking = false,
  }) async {
    final f = Fmt.apiDate(from);
    final t = Fmt.apiDate(to);
    final responses = await Future.wait([
      if (storeRanking) _api.storeRanking(f, t),
      _api.summary(f, t, storeId),
      _api.revenue(f, t, groupBy.value, storeId),
      _api.topProducts(f, t, 10, storeId),
      _api.revenueByCategory(f, t, storeId),
      _api.topCustomers(f, t, 10, storeId),
      _api.staffPerformance(f, t, storeId),
      _api.cancellationRate(f, t, storeId),
      _api.lowStock(storeId),
      _api.breakdown(f, t, storeId),
      _api.productViews(f, t, 10, storeId),
      _api.slowMovers(ReportBundle.slowMoverDays, 10, storeId),
      _api.salesByTime(f, t, storeId),
      _api.restockSuggestions(ReportBundle.restockDays, ReportBundle.restockCoverDays, 10, storeId),
      _api.customerMix(f, t, storeId),
    ]);
    final r = storeRanking ? responses.sublist(1) : responses;
    return ReportBundle(
      summary: r[0].parse(ReportModels.summary),
      series: r[1].parse(ReportModels.series),
      topProducts: r[2].parseList(ReportModels.productRevenue),
      categories: r[3].parseList(ReportModels.categoryRevenue),
      topCustomers: r[4].parseList(ReportModels.topCustomer),
      staff: r[5].parseList(ReportModels.staff),
      cancellation: r[6].parse(ReportModels.cancellation),
      lowStock: r[7].parseList(ReportModels.lowStock),
      breakdown: r[8].parse(ReportModels.breakdown),
      productViews: r[9].parseList(ReportModels.productView),
      slowMovers: r[10].parseList(ReportModels.slowMover),
      salesByTime: r[11].parse(ReportModels.salesByTime),
      restock: r[12].parseList(ReportModels.restock),
      customerMix: r[13].parse(ReportModels.customerMix),
      stores: storeRanking ? responses[0].parseList(ReportModels.storeRanking) : const [],
    );
  }

  @override
  Future<List<int>> exportExcel({
    required DateTime from,
    required DateTime to,
    int? storeId,
  }) async {
    try {
      final response = await _dio.get<List<int>>(
        '/reports/export',
        queryParameters: {
          'from': Fmt.apiDate(from),
          'to': Fmt.apiDate(to),
          if (storeId != null) 'storeId': storeId,
        },
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        throw const AppException('Không tạo được tệp báo cáo');
      }
      return bytes;
    } on DioException catch (error) {
      throw AppException.from(error);
    }
  }
}
