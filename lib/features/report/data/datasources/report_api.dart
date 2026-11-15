import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../../core/network/api_response.dart';

part 'report_api.g.dart';

/// Báo cáo của cửa hàng (chủ / quản lý). Ngày gửi dạng `yyyy-MM-dd`; `statuses` bỏ trống = đơn hoàn thành.
@RestApi()
abstract class ReportApi {
  factory ReportApi(Dio dio, {String? baseUrl}) = _ReportApi;

  @GET('/reports/dashboard')
  Future<ApiResponse> dashboard(@Query('storeId') int? storeId);

  /// Mục tiêu doanh thu tháng: `{target}`; trống / 0 = bỏ. Trả tổng quan mới.
  @PUT('/reports/revenue-target')
  Future<ApiResponse> setRevenueTarget(@Body() Map<String, dynamic> body);

  /// Giờ vàng: đơn theo thứ và giờ đặt.
  @GET('/reports/sales-by-time')
  Future<ApiResponse> salesByTime(@Query('from') String from, @Query('to') String to, @Query('storeId') int? storeId);

  @GET('/reports/summary')
  Future<ApiResponse> summary(
    @Query('from') String from,
    @Query('to') String to,
    @Query('storeId') int? storeId,
  );

  @GET('/reports/revenue')
  Future<ApiResponse> revenue(
    @Query('from') String from,
    @Query('to') String to,
    @Query('groupBy') String groupBy,
    @Query('storeId') int? storeId,
  );

  @GET('/reports/top-products')
  Future<ApiResponse> topProducts(
    @Query('from') String from,
    @Query('to') String to,
    @Query('limit') int limit,
    @Query('storeId') int? storeId,
  );

  @GET('/reports/revenue-by-category')
  Future<ApiResponse> revenueByCategory(
    @Query('from') String from,
    @Query('to') String to,
    @Query('storeId') int? storeId,
  );

  @GET('/reports/top-customers')
  Future<ApiResponse> topCustomers(
    @Query('from') String from,
    @Query('to') String to,
    @Query('limit') int limit,
    @Query('storeId') int? storeId,
  );

  @GET('/reports/staff-performance')
  Future<ApiResponse> staffPerformance(
    @Query('from') String from,
    @Query('to') String to,
    @Query('storeId') int? storeId,
  );

  @GET('/reports/cancellation-rate')
  Future<ApiResponse> cancellationRate(
    @Query('from') String from,
    @Query('to') String to,
    @Query('storeId') int? storeId,
  );

  @GET('/reports/breakdown')
  Future<ApiResponse> breakdown(
    @Query('from') String from,
    @Query('to') String to,
    @Query('storeId') int? storeId,
  );

  @GET('/reports/low-stock')
  Future<ApiResponse> lowStock(@Query('storeId') int? storeId);

  /// Còn tồn kho mà `days` ngày không bán được, vốn tồn nhiều nhất trước.
  @GET('/reports/slow-movers')
  Future<ApiResponse> slowMovers(@Query('days') int days, @Query('limit') int limit, @Query('storeId') int? storeId);

  /// Khách mới / khách quay lại trong kỳ.
  @GET('/reports/customer-mix')
  Future<ApiResponse> customerMix(@Query('from') String from, @Query('to') String to, @Query('storeId') int? storeId);

  /// Gợi ý nhập hàng: phân loại sắp hết theo tốc độ bán, số nên nhập, tiền nhập ước tính.
  @GET('/reports/restock-suggestions')
  Future<ApiResponse> restockSuggestions(
    @Query('days') int days,
    @Query('cover') int cover,
    @Query('limit') int limit,
    @Query('storeId') int? storeId,
  );

  @GET('/reports/product-views')
  Future<ApiResponse> productViews(
    @Query('from') String from,
    @Query('to') String to,
    @Query('limit') int limit,
    @Query('storeId') int? storeId,
  );

  /// Chỉ ADMIN: xếp hạng cửa hàng theo doanh thu kỳ.
  @GET('/reports/stores')
  Future<ApiResponse> storeRanking(@Query('from') String from, @Query('to') String to);
}

@module
abstract class ReportApiModule {
  @lazySingleton
  ReportApi reportApi(Dio dio) => ReportApi(dio);
}
