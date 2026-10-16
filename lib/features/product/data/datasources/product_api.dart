import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../../core/network/api_response.dart';

part 'product_api.g.dart';

@RestApi()
abstract class ProductApi {
  factory ProductApi(Dio dio, {String? baseUrl}) = _ProductApi;

  @GET('/products/{id}')
  Future<ApiResponse> getProductDetail(@Path('id') int id);

  @GET('/product-variants')
  Future<ApiResponse> getProductVariants(@Query('productId') int productId);

  /// Sản phẩm tương tự (cùng danh mục, thiếu thì cùng cửa hàng) — công khai.
  @GET('/products/{id}/related')
  Future<ApiResponse> related(@Path('id') int id, @Query('size') int size);

  @GET('/products/{id}/bought-together')
  Future<ApiResponse> boughtTogether(@Path('id') int id, @Query('size') int size);
}

@module
abstract class ProductApiModule {
  @lazySingleton
  ProductApi productApi(Dio dio) => ProductApi(dio);
}
