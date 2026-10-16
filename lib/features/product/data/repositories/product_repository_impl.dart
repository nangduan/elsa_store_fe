import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/network/dio_client.dart';
import '../../../home/data/models/product_response.dart';
import '../datasources/product_api.dart';
import '../models/product_detail_response.dart';
import '../models/product_variant_response.dart';
import '../../domain/repositories/product_repository.dart';

@LazySingleton(as: ProductRepository)
class ProductRepositoryImpl implements ProductRepository {
  final ProductApi apiService;
  final DioClient dioClient;

  ProductRepositoryImpl(this.apiService, this.dioClient);

  @override
  Future<ProductDetailResponse?> getProductDetail(int productId) async {
    try {
      final apiResp = await apiService.getProductDetail(productId);
      final data = apiResp.data;

      if (data is Map<String, dynamic>) {
        return ProductDetailResponse.fromJson(data);
      }

      return null;
    } on DioException catch (e) {
      throw dioClient.handleDioError(e);
    }
  }

  @override
  Future<List<ProductVariantResponse>> getProductVariants(int productId) async {
    try {
      final apiResp = await apiService.getProductVariants(productId);
      final data = apiResp.data;

      if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map(ProductVariantResponse.fromJson)
            .toList();
      }

      return [];
    } on DioException catch (e) {
      throw dioClient.handleDioError(e);
    }
  }

  @override
  Future<List<ProductResponse>> related(int productId, {int size = 8}) async {
    try {
      return (await apiService.related(productId, size)).parseList(ProductResponse.fromJson);
    } on DioException catch (e) {
      throw dioClient.handleDioError(e);
    }
  }

  @override
  Future<List<ProductResponse>> boughtTogether(int productId, {int size = 8}) async {
    try {
      return (await apiService.boughtTogether(productId, size)).parseList(ProductResponse.fromJson);
    } on DioException catch (e) {
      throw dioClient.handleDioError(e);
    }
  }
}
