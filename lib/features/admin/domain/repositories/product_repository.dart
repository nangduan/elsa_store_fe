import '../../../../core/network/paged.dart';
import '../../data/models/product_request.dart';
import '../../data/models/product_response.dart';

abstract class ProductRepository {
  Future<List<ProductResponse>> getProducts();
  Future<Paged<ProductResponse>> getProductsPage({String? keyword, required int page, required int size});
  Future<ProductResponse?> createProduct(ProductRequest request);
  Future<ProductResponse?> updateProduct(int id, ProductRequest request);
  Future<void> deleteProduct(int id);
}
