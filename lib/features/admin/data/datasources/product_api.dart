import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/network/api_response.dart';
import '../models/product_request.dart';

class AdminProductApi {
  final Dio _dio;

  AdminProductApi(this._dio);

  /// Sản phẩm của cửa hàng người gọi (kể cả sản phẩm đang ẩn) — màn quản lý dành cho người của cửa hàng.
  Future<ApiResponse> getProducts() async {
    final response = await _dio.get('/products/mine');
    return _wrapResponse(response);
  }

  /// Bản phân trang (`GET /products/mine/page`): tìm theo tên / danh mục / mô tả trên máy chủ.
  Future<ApiResponse> getProductsPage({String? keyword, required int page, required int size}) async {
    final response = await _dio.get(
      '/products/mine/page',
      queryParameters: {
        if (keyword != null && keyword.trim().isNotEmpty) 'keyword': keyword.trim(),
        'page': page,
        'size': size,
      },
    );
    return _wrapResponse(response);
  }

  Future<ApiResponse> createProduct(ProductRequest body) async {
    final response = await _dio.post('/products', data: body.toJson());
    return _wrapResponse(response);
  }

  Future<ApiResponse> updateProduct(int id, ProductRequest body) async {
    final response = await _dio.put('/products/$id', data: body.toJson());
    return _wrapResponse(response);
  }

  Future<void> deleteProduct(int id) async {
    await _dio.delete('/products/$id');
  }

  ApiResponse _wrapResponse(Response response) {
    final data = response.data;
    if (data is Map<String, dynamic>) {
      return ApiResponse.fromJson(data);
    }
    return ApiResponse(success: true, code: 0, data: data);
  }
}

@module
abstract class AdminProductApiModule {
  @lazySingleton
  AdminProductApi adminProductApi(Dio dio) => AdminProductApi(dio);
}
