import 'package:equatable/equatable.dart';

import '../../../core/utils/image_file_picker.dart';

/// Số ảnh tối đa trong bộ ảnh của một sản phẩm (BE chặn cùng giới hạn).
const maxProductImages = 10;

/// Một ảnh trong bộ ảnh sản phẩm; [cover] = ảnh đại diện (hiện ở danh sách, giỏ, đơn).
class ProductImage extends Equatable {
  const ProductImage({required this.id, required this.url, this.cover = false});

  final int id;
  final String url;
  final bool cover;

  @override
  List<Object?> get props => [id, url, cover];
}

abstract class ProductImageRepository {
  Future<List<ProductImage>> images(int productId);

  /// Tải ảnh lên rồi trả bộ ảnh mới.
  Future<List<ProductImage>> upload(int productId, List<PickedImage> files);

  Future<List<ProductImage>> setCover(int productId, int imageId);

  Future<List<ProductImage>> delete(int productId, int imageId);

  /// Đổi ảnh của một phân loại; trả đường dẫn ảnh mới.
  Future<String> uploadVariantImage(int variantId, PickedImage file);
}
