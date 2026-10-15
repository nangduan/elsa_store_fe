import '../../../../core/network/json_reader.dart';
import 'cart_item_response.dart';

class CartResponse {
  final int? cartId;
  final int? userId;
  final List<CartItemResponse> items;
  final double? totalAmount;

  /// Giỏ chỉ chứa sản phẩm của một cửa hàng.
  final int? storeId;
  final String? storeName;

  CartResponse({
    this.cartId,
    this.userId,
    this.items = const [],
    this.totalAmount,
    this.storeId,
    this.storeName,
  });

  bool get isEmpty => items.isEmpty;

  /// Còn món hết hàng / ngừng bán / vượt tồn kho — phải sửa trước khi đặt.
  bool get hasProblems => items.any((item) => !item.orderable);

  factory CartResponse.fromJson(Map<String, dynamic> json) {
    return CartResponse(
      cartId: json.intOrNull('cartId'),
      userId: json.intOrNull('userId'),
      items: json.listOf('items', CartItemResponse.fromJson),
      totalAmount: json.doubleOrNull('totalAmount'),
      storeId: json.intOrNull('storeId'),
      storeName: json.strOrNull('storeName'),
    );
  }
}
