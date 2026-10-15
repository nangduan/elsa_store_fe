import '../../../../core/network/json_reader.dart';

class OrderItemResponse {
  final int? productVariantId;
  final int? productId;
  final String? productName;
  final String? color;
  final String? size;
  final String? pathImage;
  final int? quantity;

  /// Đơn giá gốc trước khuyến mãi (trống ở đơn cũ).
  final double? originalUnitPrice;

  /// Đơn giá khách trả.
  final double? unitPrice;
  final double? discount;
  final double? lineTotal;

  OrderItemResponse({
    this.productVariantId,
    this.productId,
    this.productName,
    this.color,
    this.size,
    this.pathImage,
    this.quantity,
    this.originalUnitPrice,
    this.unitPrice,
    this.discount,
    this.lineTotal,
  });

  bool get hasDiscount =>
      originalUnitPrice != null && unitPrice != null && unitPrice! < originalUnitPrice!;

  /// "Đen / 42".
  String? get options {
    final parts = [color, size].where((part) => part != null && part.trim().isNotEmpty).toList();
    return parts.isEmpty ? null : parts.join(' / ');
  }

  factory OrderItemResponse.fromJson(Map<String, dynamic> json) {
    return OrderItemResponse(
      productVariantId: json.intOrNull('productVariantId'),
      productId: json.intOrNull('productId'),
      productName: json.strOrNull('productName'),
      color: json.strOrNull('color'),
      size: json.strOrNull('size'),
      pathImage: json.strOrNull('pathImage'),
      quantity: json.intOrNull('quantity'),
      originalUnitPrice: json.doubleOrNull('originalUnitPrice'),
      unitPrice: json.doubleOrNull('unitPrice'),
      discount: json.doubleOrNull('discount'),
      lineTotal: json.doubleOrNull('lineTotal'),
    );
  }
}
