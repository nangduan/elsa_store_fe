import '../../../../core/network/json_reader.dart';
import 'product_variant_response.dart';

class ProductDetailResponse {
  final int? id;
  final String? imageUrl;
  final String? name;
  final String? description;
  final double? basePrice;
  final String? categoryName;
  final List<String> images;
  final List<ProductVariantResponse> productVariants;
  final double? salePrice;
  final int? discountPercent;
  final String? promotionName;

  /// Lúc khuyến mãi kết thúc; null = không giới hạn.
  final DateTime? promotionEndsAt;
  final bool? inStock;

  /// Chính sách giao hàng của cửa hàng (0 = miễn phí); `null` khi BE cũ chưa gửi.
  final double? shippingFee;
  final double? freeShippingThreshold;

  /// Cửa hàng đang tạm nghỉ bán: khách xem được nhưng không đặt được.
  final bool storePaused;
  final String? storePauseNote;
  final int? storeId;
  final String? storeName;

  /// Số món đã bán (đơn hoàn thành).
  final int soldCount;

  ProductDetailResponse({
    this.id,
    this.imageUrl,
    this.name,
    this.description,
    this.basePrice,
    this.categoryName,
    this.images = const [],
    this.productVariants = const [],
    this.salePrice,
    this.discountPercent,
    this.promotionName,
    this.promotionEndsAt,
    this.inStock,
    this.shippingFee,
    this.freeShippingThreshold,
    this.storePaused = false,
    this.storePauseNote,
    this.storeId,
    this.storeName,
    this.soldCount = 0,
  });

  factory ProductDetailResponse.fromJson(Map<String, dynamic> json) {
    return ProductDetailResponse(
      id: json.intOrNull('id'),
      imageUrl: json.strOrNull('imageUrl'),
      name: json.strOrNull('name'),
      description: json.strOrNull('description'),
      basePrice: json.doubleOrNull('basePrice'),
      categoryName: json.strOrNull('categoryName'),
      images: json.strings('images'),
      productVariants: json.listOf('productVariants', ProductVariantResponse.fromJson),
      salePrice: json.doubleOrNull('salePrice'),
      discountPercent: json.intOrNull('discountPercent'),
      promotionName: json.strOrNull('promotionName'),
      promotionEndsAt: json.dateTime('promotionEndsAt'),
      inStock: json.boolOrNull('inStock'),
      shippingFee: json.doubleOrNull('shippingFee'),
      freeShippingThreshold: json.doubleOrNull('freeShippingThreshold'),
      storePaused: json.flag('storePaused'),
      storePauseNote: json.strOrNull('storePauseNote'),
      storeId: json.intOrNull('storeId'),
      storeName: json.strOrNull('storeName'),
      soldCount: json.integer('soldCount'),
    );
  }
}
