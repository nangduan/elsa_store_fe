import '../../../home/data/models/product_response.dart';
import '../../data/models/product_detail_response.dart';
import '../../data/models/product_variant_response.dart';

abstract class ProductRepository {
  Future<ProductDetailResponse?> getProductDetail(int productId);
  Future<List<ProductVariantResponse>> getProductVariants(int productId);

  /// Sản phẩm tương tự cho trang chi tiết.
  Future<List<ProductResponse>> related(int productId, {int size = 8});
}
