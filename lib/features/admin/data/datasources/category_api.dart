import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../../core/network/api_response.dart';
import '../models/category_request.dart';

part 'category_api.g.dart';

@RestApi()
abstract class CategoryApi {
  factory CategoryApi(Dio dio, {String? baseUrl}) =
      _CategoryApi;

  @GET('/categories')
  Future<ApiResponse> getCategories();

  @POST('/categories')
  Future<ApiResponse> createCategory(@Body() CategoryRequest body);

  @PUT('/categories/{id}')
  Future<ApiResponse> updateCategory(
    @Path('id') int id,
    @Body() CategoryRequest body,
  );

  @DELETE('/categories/{id}')
  Future<ApiResponse> deleteCategory(@Path('id') int id);
}

@module
abstract class CategoryApiModule {
  @lazySingleton
  CategoryApi categoryApi(Dio dio) => CategoryApi(dio);
}
