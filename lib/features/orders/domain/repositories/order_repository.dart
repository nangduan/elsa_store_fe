import '../../data/models/create_order_item_request.dart';
import '../../data/models/order_response.dart';

abstract class OrderRepository {
  Future<List<OrderResponse>> getAllOrder();

  Future<OrderResponse> getOrder(int id);

  /// Nhân viên lập đơn tại quầy; [customerId] trống = khách lẻ.
  Future<OrderResponse> createCounterOrder({
    int? customerId,
    required List<CreateOrderItemRequest> items,
    int? paymentMethod,
  });

  /// [reason]: lý do huỷ, gửi kèm thông báo cho khách / cửa hàng.
  Future<OrderResponse> updateStatus(int id, String status, {String? reason});

  Future<OrderResponse> updatePaymentStatus(int id, String paymentStatus);

  Future<void> deleteOrder(int id);
}
