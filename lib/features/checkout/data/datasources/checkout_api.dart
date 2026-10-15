import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../../core/network/api_response.dart';

part 'checkout_api.g.dart';

@RestApi()
abstract class CheckoutApi {
  factory CheckoutApi(Dio dio, {String? baseUrl}) = _CheckoutApi;

  /// Báo giá: khuyến mãi, mã giảm giá, tồn kho — không tạo đơn.
  @POST('/orders/quote')
  Future<ApiResponse> quote(@Body() Map<String, dynamic> body);

  @POST('/orders')
  Future<ApiResponse> placeOrder(@Body() Map<String, dynamic> body);

  @GET('/addresses/me')
  Future<ApiResponse> addresses();

  @POST('/addresses')
  Future<ApiResponse> createAddress(@Body() Map<String, dynamic> body);

  @PUT('/addresses/{id}')
  Future<ApiResponse> updateAddress(@Path('id') int id, @Body() Map<String, dynamic> body);

  @DELETE('/addresses/{id}')
  Future<ApiResponse> deleteAddress(@Path('id') int id);

  @GET('/promotions/coupons')
  Future<ApiResponse> coupons(@Query('storeId') int storeId);

  @GET('/payment/vn-pay')
  Future<ApiResponse> vnpayLink(@Query('orderId') int orderId, @Query('bankCode') String? bankCode);

  /// Gửi lại cho BE tham số VNPay trả về (BE kiểm chữ ký rồi cập nhật đơn).
  @GET('/payment/vn-pay-callback')
  Future<ApiResponse> confirmVnPay(@Queries() Map<String, dynamic> params);

  @GET('/orders/{id}')
  Future<ApiResponse> order(@Path('id') int id);
}

@module
abstract class CheckoutApiModule {
  @lazySingleton
  CheckoutApi checkoutApi(Dio dio) => CheckoutApi(dio);
}
