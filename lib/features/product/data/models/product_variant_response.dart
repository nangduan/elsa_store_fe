import '../../../../core/network/json_reader.dart';

class ProductVariantResponse {
  final int? id;
  final String? imageUrl;
  final int? productId;
  final String? productName;
  final String? color;
  final String? size;
  final String? sku;
  final double? price;
  final int? status;

  /// Giá sau khuyến mãi tự động; trống nếu không được giảm.
  final double? salePrice;
  final String? promotionName;

  /// Lúc khuyến mãi kết thúc; null = không giới hạn.
  final DateTime? promotionEndsAt;

  /// Tồn kho hiện tại; `null` = cửa hàng không theo dõi kho biến thể này (vẫn mua được).
  final int? stock;

  ProductVariantResponse({
    this.id,
    this.imageUrl,
    this.productId,
    this.productName,
    this.color,
    this.size,
    this.sku,
    this.price,
    this.status,
    this.salePrice,
    this.promotionName,
    this.promotionEndsAt,
    this.stock,
  });

  bool get hasDiscount => salePrice != null && price != null && salePrice! < price!;

  double? get effectivePrice => hasDiscount ? salePrice : price;

  bool get soldOut => stock != null && stock! <= 0;

  factory ProductVariantResponse.fromJson(Map<String, dynamic> json) {
    return ProductVariantResponse(
      id: json.intOrNull('id'),
      imageUrl: json.strOrNull('imageUrl'),
      productId: json.intOrNull('productId'),
      productName: json.strOrNull('productName'),
      color: json.strOrNull('color'),
      size: json.strOrNull('size'),
      sku: json.strOrNull('sku'),
      price: json.doubleOrNull('price'),
      status: json.intOrNull('status'),
      salePrice: json.doubleOrNull('salePrice'),
      promotionName: json.strOrNull('promotionName'),
      promotionEndsAt: json.dateTime('promotionEndsAt'),
      stock: json.intOrNull('stock'),
    );
  }
}
