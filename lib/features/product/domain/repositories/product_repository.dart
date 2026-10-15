import '../../data/models/product_detail_response.dart';
import '../../data/models/product_variant_response.dart';

abstract class ProductRepository {
  Future<ProductDetailResponse?> getProductDetail(int productId);
  Future<List<ProductVariantResponse>> getProductVariants(int productId);
}
