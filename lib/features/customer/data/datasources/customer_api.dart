import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../../core/network/api_response.dart';

part 'customer_api.g.dart';

@RestApi()
abstract class CustomerApi {
  factory CustomerApi(Dio dio, {String? baseUrl}) = _CustomerApi;

  /// Khách của cửa hàng người gọi.
  @GET('/customers')
  Future<ApiResponse> customers();

  /// Tra cứu khách theo số điện thoại (khi lập đơn tại quầy).
  /// Bản phân trang của `GET /customers`: tìm theo tên / số điện thoại / email trên máy chủ.
  @GET('/customers/page')
  Future<ApiResponse> page(@Query('keyword') String? keyword, @Query('page') int page, @Query('size') int size);

  @GET('/customers/search')
  Future<ApiResponse> search(@Query('phone') String phone);

  /// Phân nhóm khách (chủ / quản lý); [segment] trống = mọi nhóm.
  @GET('/customers/segments')
  Future<ApiResponse> segments(@Query('segment') String? segment);

  /// Gửi ưu đãi `{message, promotionId?}` cho mọi khách có tài khoản trong nhóm (chủ / quản lý).
  @POST('/customers/segments/{segment}/offers')
  Future<ApiResponse> sendOffer(@Path('segment') String segment, @Body() Map<String, dynamic> body);

  /// Tệp Excel danh sách khách theo nhóm ([segment] trống = mọi nhóm).
  @GET('/customers/segments/export')
  @DioResponseType(ResponseType.bytes)
  Future<HttpResponse<List<int>>> exportSegments(@Query('segment') String? segment);

  /// 20 lần gửi ưu đãi gần nhất.
  @GET('/customers/segments/offers')
  Future<ApiResponse> offerHistory();

  @POST('/customers')
  Future<ApiResponse> create(@Body() Map<String, dynamic> body);

  @PUT('/customers/{id}')
  Future<ApiResponse> update(@Path('id') int id, @Body() Map<String, dynamic> body);

  @DELETE('/customers/{id}')
  Future<ApiResponse> delete(@Path('id') int id);
}

@module
abstract class CustomerApiModule {
  @lazySingleton
  CustomerApi customerApi(Dio dio) => CustomerApi(dio);
}
