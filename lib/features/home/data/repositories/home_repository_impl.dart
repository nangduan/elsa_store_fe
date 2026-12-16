import '../../../../core/network/paged.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/network/dio_client.dart';
import '../datasources/home_api.dart';
import '../models/category_response.dart';
import '../models/product_response.dart';
import '../../domain/repositories/home_repository.dart';

@LazySingleton(as: HomeRepository)
class HomeRepositoryImpl implements HomeRepository {
  final HomeApi apiService;
  final DioClient dioClient;

  HomeRepositoryImpl(this.apiService, this.dioClient);

  @override
  Future<List<CategoryResponse>> getCategories() async {
    try {
      final apiResp = await apiService.getCategories();
      final data = apiResp.data;

      if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map(CategoryResponse.fromJson)
            .toList();
      }

      return [];
    } on DioException catch (e) {
      throw dioClient.handleDioError(e);
    }
  }

  @override
  Future<Paged<ProductResponse>> getProductsPage({int? categoryId, required int page, required int size}) async {
    try {
      final apiResp = await apiService.getProductsPage(categoryId, page, size);
      final data = apiResp.data;
      return data is Map<String, dynamic> ? Paged.fromJson(data, ProductResponse.fromJson) : const Paged.empty();
    } on DioException catch (e) {
      throw dioClient.handleDioError(e);
    }
  }

  @override
  Future<List<ProductResponse>> getProducts({int? categoryId}) async {
    try {
      final apiResp = await apiService.getProducts(categoryId: categoryId);
      final data = apiResp.data;

      if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map(ProductResponse.fromJson)
            .toList();
      }

      return [];
    } on DioException catch (e) {
      throw dioClient.handleDioError(e);
    }
  }
}
