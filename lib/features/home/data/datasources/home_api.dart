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
}

@module
abstract class HomeApiModule {
  @lazySingleton
  HomeApi homeApi(Dio dio) => HomeApi(dio);
}
