import '../../data/models/category_response.dart';
import '../../data/models/product_response.dart';

abstract class HomeRepository {
  Future<List<CategoryResponse>> getCategories();

  Future<List<ProductResponse>> getProducts({int? categoryId});
}
