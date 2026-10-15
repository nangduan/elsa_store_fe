import '../../../../core/network/json_reader.dart';

class ProductResponse {
  final int? id;
  final String? imageUrl;
  final String? name;
  final String? description;
  final double? basePrice;
  final String? categoryName;
  final int? categoryId;

  /// Cửa hàng bán sản phẩm — để khách nhắn tin với đúng cửa hàng từ trang sản phẩm.
  final int? storeId;
  final String? storeName;

  /// Chính sách giao hàng của cửa hàng — chỉ có ở API chi tiết sản phẩm.
  final double? shippingFee;
  final double? freeShippingThreshold;

  /// Giá sau khuyến mãi tự động; trống nếu không được giảm.
  final double? salePrice;
  final int? discountPercent;
  final String? promotionName;

  /// `false` = mọi biến thể đều hết hàng; `null` = cửa hàng chưa theo dõi kho.
  final bool? inStock;

  /// Điểm đánh giá trung bình (một chữ số thập phân); `null` khi chưa có đánh giá.
  final double? ratingAverage;
  final int ratingCount;

  ProductResponse({
    this.id,
    this.imageUrl,
    this.name,
    this.description,
    this.basePrice,
    this.categoryName,
    this.categoryId,
    this.storeId,
    this.storeName,
    this.shippingFee,
    this.freeShippingThreshold,
    this.salePrice,
    this.discountPercent,
    this.promotionName,
    this.inStock,
    this.ratingAverage,
    this.ratingCount = 0,
  });

  bool get hasDiscount => salePrice != null && basePrice != null && salePrice! < basePrice!;

  /// Giá khách trả.
  double? get effectivePrice => hasDiscount ? salePrice : basePrice;

  bool get soldOut => inStock == false;

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    return ProductResponse(
      id: json.intOrNull('id'),
      imageUrl: json.strOrNull('imageUrl'),
      name: json.strOrNull('name'),
      description: json.strOrNull('description'),
      basePrice: json.doubleOrNull('basePrice'),
      categoryName: json.strOrNull('categoryName'),
      categoryId: json.intOrNull('categoryId'),
      storeId: json.intOrNull('storeId'),
      storeName: json.strOrNull('storeName'),
      shippingFee: json.doubleOrNull('shippingFee'),
      freeShippingThreshold: json.doubleOrNull('freeShippingThreshold'),
      salePrice: json.doubleOrNull('salePrice'),
      discountPercent: json.intOrNull('discountPercent'),
      promotionName: json.strOrNull('promotionName'),
      inStock: json.boolOrNull('inStock'),
      ratingAverage: json.doubleOrNull('ratingAverage'),
      ratingCount: json.integer('ratingCount'),
    );
  }
}
