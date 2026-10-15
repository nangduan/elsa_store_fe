import '../../../../core/network/json_reader.dart';

class CartItemResponse {
  final int? id;
  final int? productVariantId;
  final int? productId;
  final String? productName;
  final String? color;
  final String? size;
  final String? sku;
  final String? imageUrl;

  /// Đơn giá hiện tại (đã trừ khuyến mãi theo sản phẩm).
  final double? unitPrice;

  /// Đơn giá gốc — khác [unitPrice] khi đang được giảm giá.
  final double? originalUnitPrice;
  final String? promotionName;
  final int? quantity;
  final double? lineTotal;

  /// Tồn kho hiện tại; `null` = không theo dõi kho.
  final int? availableStock;

  /// Sản phẩm đã ngừng bán / cửa hàng đóng.
  final bool unavailable;

  CartItemResponse({
    this.id,
    this.productVariantId,
    this.productId,
    this.productName,
    this.color,
    this.size,
    this.sku,
    this.imageUrl,
    this.unitPrice,
    this.originalUnitPrice,
    this.promotionName,
    this.quantity,
    this.lineTotal,
    this.availableStock,
    this.unavailable = false,
  });

  bool get hasDiscount =>
      originalUnitPrice != null && unitPrice != null && unitPrice! < originalUnitPrice!;

  /// Số lượng trong giỏ vượt tồn kho hiện tại.
  bool get exceedsStock => availableStock != null && (quantity ?? 0) > availableStock!;

  bool get soldOut => availableStock != null && availableStock! <= 0;

  /// Có thể đặt được ngay (còn bán, đủ hàng).
  bool get orderable => !unavailable && !exceedsStock;

  factory CartItemResponse.fromJson(Map<String, dynamic> json) {
    return CartItemResponse(
      id: json.intOrNull('id'),
      productVariantId: json.intOrNull('productVariantId'),
      productId: json.intOrNull('productId'),
      productName: json.strOrNull('productName'),
      color: json.strOrNull('color'),
      size: json.strOrNull('size'),
      sku: json.strOrNull('sku'),
      imageUrl: json.strOrNull('imageUrl'),
      unitPrice: json.doubleOrNull('unitPrice'),
      originalUnitPrice: json.doubleOrNull('originalUnitPrice'),
      promotionName: json.strOrNull('promotionName'),
      quantity: json.intOrNull('quantity'),
      lineTotal: json.doubleOrNull('lineTotal'),
      availableStock: json.intOrNull('availableStock'),
      unavailable: json.flag('unavailable'),
    );
  }
}
