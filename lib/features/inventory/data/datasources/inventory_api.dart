import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../../core/network/api_response.dart';

part 'inventory_api.g.dart';

/// Kho hàng và phiếu nhập của cửa hàng (chỉ chủ / quản lý).
@RestApi()
abstract class InventoryApi {
  factory InventoryApi(Dio dio, {String? baseUrl}) = _InventoryApi;

  @GET('/inventories/stock')
  Future<ApiResponse> stock(
    @Query('keyword') String? keyword,
    @Query('filter') String filter,
    @Query('page') int page,
    @Query('size') int size,
  );

  @GET('/inventories/overview')
  Future<ApiResponse> overview();

  @PUT('/inventories/variants/{id}')
  Future<ApiResponse> adjust(@Path('id') int variantId, @Body() Map<String, dynamic> body);

  @DELETE('/inventories/variants/{id}')
  Future<ApiResponse> stopTracking(@Path('id') int variantId);

  @GET('/inventories/variants/{id}/movements')
  Future<ApiResponse> movements(@Path('id') int variantId, @Query('page') int page, @Query('size') int size);

  @GET('/purchase-orders')
  Future<ApiResponse> purchaseOrders(@Query('status') int? status);

  /// Bản phân trang của `GET /purchase-orders`.
  @GET('/purchase-orders/page')
  Future<ApiResponse> purchaseOrdersPage(
    @Query('status') int? status,
    @Query('page') int page,
    @Query('size') int size,
  );

  @GET('/purchase-orders/{id}')
  Future<ApiResponse> purchaseOrder(@Path('id') int id);

  @POST('/purchase-orders')
  Future<ApiResponse> createPurchaseOrder(@Body() Map<String, dynamic> body);

  @PUT('/purchase-orders/{id}')
  Future<ApiResponse> updatePurchaseOrder(@Path('id') int id, @Body() Map<String, dynamic> body);

  @POST('/purchase-orders/{id}/receive')
  Future<ApiResponse> receivePurchaseOrder(@Path('id') int id);

  @POST('/purchase-orders/{id}/cancel')
  Future<ApiResponse> cancelPurchaseOrder(@Path('id') int id);

  @DELETE('/purchase-orders/{id}')
  Future<ApiResponse> deletePurchaseOrder(@Path('id') int id);

  @GET('/suppliers')
  Future<ApiResponse> suppliers();
}

@module
abstract class InventoryApiModule {
  @lazySingleton
  InventoryApi inventoryApi(Dio dio) => InventoryApi(dio);
}
