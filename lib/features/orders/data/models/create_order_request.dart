import 'create_order_item_request.dart';

/// Đặt hàng. Khách gửi [userId] của mình; nhân viên lập đơn tại quầy gửi [customerId] (bỏ trống = khách lẻ).
class CreateOrderRequest {
  final int? userId;
  final int? customerId;

  /// 0 hoặc trống = thanh toán khi nhận / tại quầy; khác 0 = thanh toán trực tuyến (chờ thanh toán).
  final int? paymentMethod;
  final List<CreateOrderItemRequest> items;

  CreateOrderRequest({
    this.userId,
    this.customerId,
    this.paymentMethod,
    required this.items,
  });

  Map<String, dynamic> toJson() {
    return {
      if (userId != null) 'userId': userId,
      if (customerId != null) 'customerId': customerId,
      if (paymentMethod != null) 'paymentMethod': paymentMethod,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}
