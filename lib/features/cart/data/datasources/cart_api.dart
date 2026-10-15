import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../../core/network/api_response.dart';
import '../models/add_cart_item_request.dart';
import '../models/update_cart_item_request.dart';

part 'cart_api.g.dart';

@RestApi()
abstract class CartApi {
  factory CartApi(Dio dio, {String? baseUrl}) = _CartApi;

  @GET('/cart')
  Future<ApiResponse> getCart(@Query('userId') int userId);

  @POST('/cart/items')
  Future<ApiResponse> addItem(
    @Query('userId') int userId,
    @Body() AddCartItemRequest body,
  );

  @PUT('/cart/items/{id}')
  Future<ApiResponse> updateItemQuantity(
    @Path('id') int itemId,
    @Query('userId') int userId,
    @Body() UpdateCartItemRequest body,
  );

  @DELETE('/cart/items/{id}')
  Future<ApiResponse> deleteItem(
    @Path('id') int itemId,
    @Query('userId') int userId,
  );
}

@module
abstract class CartApiModule {
  @lazySingleton
  CartApi cartApi(Dio dio) => CartApi(dio);
}
