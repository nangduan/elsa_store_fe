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
  Future<ReportBundle> bundle({
    required DateTime from,
    required DateTime to,
    required ReportGroupBy groupBy,
    int? storeId,
  }) async {
    final f = Fmt.apiDate(from);
    final t = Fmt.apiDate(to);
    final responses = await Future.wait([
      _api.summary(f, t, storeId),
      _api.revenue(f, t, groupBy.value, storeId),
      _api.topProducts(f, t, 10, storeId),
      _api.revenueByCategory(f, t, storeId),
      _api.topCustomers(f, t, 10, storeId),
      _api.staffPerformance(f, t, storeId),
      _api.cancellationRate(f, t, storeId),
      _api.lowStock(storeId),
      _api.breakdown(f, t, storeId),
    ]);
    return ReportBundle(
      summary: responses[0].parse(ReportModels.summary),
      series: responses[1].parse(ReportModels.series),
      topProducts: responses[2].parseList(ReportModels.productRevenue),
      categories: responses[3].parseList(ReportModels.categoryRevenue),
      topCustomers: responses[4].parseList(ReportModels.topCustomer),
      staff: responses[5].parseList(ReportModels.staff),
      cancellation: responses[6].parse(ReportModels.cancellation),
      lowStock: responses[7].parseList(ReportModels.lowStock),
      breakdown: responses[8].parse(ReportModels.breakdown),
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
