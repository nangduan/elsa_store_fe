import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../../core/network/api_response.dart';

part 'home_api.g.dart';

@RestApi()
abstract class HomeApi {
  factory HomeApi(Dio dio, {String? baseUrl}) = _HomeApi;

  @GET('/categories')
  Future<ApiResponse> getCategories();

  @GET('/products')
  Future<ApiResponse> getProducts({@Query('categoryId') int? categoryId});

  /// Bản phân trang của `GET /products` (cuộn tải thêm ở trang chủ).
  @GET('/products/page')
  Future<ApiResponse> getProductsPage(
    @Query('categoryId') int? categoryId,
    @Query('page') int page,
    @Query('size') int size,
  );
}

@module
abstract class HomeApiModule {
  @lazySingleton
  HomeApi homeApi(Dio dio) => HomeApi(dio);
}
