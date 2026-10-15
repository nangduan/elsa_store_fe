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

  Future<OrderResponse> updateStatus(int id, String status);

  Future<OrderResponse> updatePaymentStatus(int id, String paymentStatus);

  Future<void> deleteOrder(int id);
}
