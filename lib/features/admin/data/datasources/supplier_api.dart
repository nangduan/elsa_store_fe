import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../../core/network/api_response.dart';
import '../models/supplier_request.dart';

part 'supplier_api.g.dart';

@RestApi()
abstract class SupplierApi {
  factory SupplierApi(Dio dio, {String? baseUrl}) =
      _SupplierApi;

  @GET('/suppliers')
  Future<ApiResponse> getSuppliers();

  @POST('/suppliers')
  Future<ApiResponse> createSupplier(@Body() SupplierRequest body);

  @PUT('/suppliers/{id}')
  Future<ApiResponse> updateSupplier(
    @Path('id') int id,
    @Body() SupplierRequest body,
  );

  @DELETE('/suppliers/{id}')
  Future<ApiResponse> deleteSupplier(@Path('id') int id);
}

@module
abstract class SupplierApiModule {
  @lazySingleton
  SupplierApi supplierApi(Dio dio) => SupplierApi(dio);
}
