import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../../core/network/api_response.dart';
import '../models/create_order_request.dart';

part 'order_api.g.dart';

@RestApi()
abstract class OrderApi {
  factory OrderApi(Dio dio, {String? baseUrl}) = _OrderApi;

  /// Khách: đơn của mình; nhân viên / quản lý / chủ: đơn của cửa hàng; ADMIN: mọi đơn. Có phân trang, lọc theo
  /// [status] (tên trạng thái) và [keyword] (mã đơn, tên / SĐT người nhận hoặc khách).
  @GET('/orders/page')
  Future<ApiResponse> page({
    @Query('status') String? status,
    @Query('keyword') String? keyword,
    @Query('page') required int page,
    @Query('size') required int size,
  });

  /// Số đơn theo từng trạng thái, kèm `ALL`.
  @GET('/orders/counts')
  Future<ApiResponse> counts();

  @GET('/orders/by-user/{userId}')
  Future<ApiResponse> getAllOrderByUser(@Path('userId') int userId);

  @GET('/orders/{id}')
  Future<ApiResponse> getOrder(@Path('id') int id);

  @POST('/orders')
  Future<ApiResponse> createOrder(@Body() CreateOrderRequest body);

  /// `status`: CHUA_XAC_NHAN, DA_XAC_NHAN, DANG_GIAO, HOAN_THANH, DA_HUY. `reason`: lý do huỷ (tuỳ chọn).
  /// `carrier` / `trackingCode`: đơn vị vận chuyển + mã vận đơn, chỉ gửi khi chuyển sang DANG_GIAO.
  @PUT('/orders/{id}/status')
  Future<ApiResponse> updateStatus(
    @Path('id') int id,
    @Query('status') String status, {
    @Query('reason') String? reason,
    @Query('carrier') String? carrier,
    @Query('trackingCode') String? trackingCode,
  });

  /// Sửa đơn vị vận chuyển / mã vận đơn của đơn đang giao: `{carrier, trackingCode}` (trống để xoá).
  @PUT('/orders/{id}/tracking')
  Future<ApiResponse> updateTracking(@Path('id') int id, @Body() Map<String, dynamic> body);

  /// `paymentStatus`: CHUA_THANH_TOAN, CHO_THANH_TOAN, DA_THANH_TOAN, THAT_BAI.
  @PUT('/orders/{id}/status')
  Future<ApiResponse> updatePaymentStatus(
    @Path('id') int id,
    @Query('paymentStatus') String paymentStatus,
  );

  /// Khách: thêm lại các món của đơn cũ vào giỏ; [replace] = xoá giỏ đang có hàng cửa hàng khác trước.
  @POST('/orders/{id}/reorder')
  Future<ApiResponse> reorder(@Path('id') int id, @Query('replace') bool replace);

  /// Ghi chú nội bộ `{note}` (người của cửa hàng; trống = xoá).
  @PUT('/orders/{id}/internal-note')
  Future<ApiResponse> updateInternalNote(@Path('id') int id, @Body() Map<String, dynamic> body);

  @DELETE('/orders/{id}')
  Future<ApiResponse> deleteOrder(@Path('id') int id);
}

@module
abstract class OrderApiModule {
  @lazySingleton
  OrderApi orderApi(Dio dio) => OrderApi(dio);
}
