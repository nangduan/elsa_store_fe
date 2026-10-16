import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../../core/network/api_response.dart';

part 'store_api.g.dart';

@RestApi()
abstract class StoreApi {
  factory StoreApi(Dio dio, {String? baseUrl}) = _StoreApi;

  /// Đăng ký công khai: tạo tài khoản STORE_OWNER và cửa hàng chờ ADMIN duyệt.
  @POST('/store-registrations')
  Future<ApiResponse> register(@Body() Map<String, dynamic> body);

  @GET('/store-registrations/me')
  Future<ApiResponse> myRegistration();

  @PUT('/store-registrations/me')
  Future<ApiResponse> resubmit(@Body() Map<String, dynamic> body);

  @GET('/store-registrations')
  Future<ApiResponse> registrations(
    @Query('status') String? status,
    @Query('page') int page,
    @Query('size') int size,
  );

  @GET('/store-registrations/{id}')
  Future<ApiResponse> registration(@Path('id') int id);

  @PUT('/store-registrations/{id}/approve')
  Future<ApiResponse> approve(@Path('id') int id);

  @PUT('/store-registrations/{id}/reject')
  Future<ApiResponse> reject(@Path('id') int id, @Body() Map<String, dynamic> body);

  @PUT('/store-registrations/{id}/suspend')
  Future<ApiResponse> suspend(@Path('id') int id, @Body() Map<String, dynamic> body);

  @PUT('/store-registrations/{id}/reinstate')
  Future<ApiResponse> reinstate(@Path('id') int id);

  @GET('/stores/me')
  Future<ApiResponse> myStore();

  /// Trang cửa hàng công khai (kèm điểm đánh giá, số sản phẩm, đã bán) — không cần đăng nhập.
  @GET('/stores/{id}')
  Future<ApiResponse> publicStore(@Path('id') int id);

  /// Khách theo dõi / bỏ theo dõi cửa hàng.
  @POST('/stores/{id}/follow')
  Future<ApiResponse> follow(@Path('id') int id);

  @DELETE('/stores/{id}/follow')
  Future<ApiResponse> unfollow(@Path('id') int id);

  @GET('/stores/following')
  Future<ApiResponse> following(@Query('page') int page, @Query('size') int size);

  @PUT('/stores/me')
  Future<ApiResponse> updateMyStore(@Body() Map<String, dynamic> body);

  /// `{paused, note}` — chủ / quản lý.
  @PUT('/stores/me/pause')
  Future<ApiResponse> updatePause(@Body() Map<String, dynamic> body);

  /// `{shippingFee, freeShippingThreshold}` — chủ / quản lý.
  @PUT('/stores/me/shipping')
  Future<ApiResponse> updateShipping(@Body() Map<String, dynamic> body);

  /// Ảnh đại diện (logo) cửa hàng — chủ / quản lý.
  @POST('/stores/me/image')
  @MultiPart()
  Future<ApiResponse> updateImage(@Part(name: 'file') List<MultipartFile> file);

  @DELETE('/stores/me/image')
  Future<ApiResponse> removeImage();
}

@module
abstract class StoreApiModule {
  @lazySingleton
  StoreApi storeApi(Dio dio) => StoreApi(dio);
}
