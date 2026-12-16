import '../../../../core/network/paged.dart';
import '../../data/models/category_response.dart';
import '../../data/models/product_response.dart';

abstract class HomeRepository {
  Future<List<CategoryResponse>> getCategories();

  Future<List<ProductResponse>> getProducts({int? categoryId});
  Future<Paged<ProductResponse>> getProductsPage({int? categoryId, required int page, required int size});
}
