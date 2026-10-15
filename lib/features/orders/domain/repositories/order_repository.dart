import '../../../../core/network/paged.dart';
import '../../data/models/create_order_item_request.dart';
import '../../data/models/order_response.dart';

abstract class OrderRepository {
  Future<Paged<OrderResponse>> page({String? status, String? keyword, required int page, required int size});

  /// Khoá là tên trạng thái của BE, `ALL` = tổng.
  Future<Map<String, int>> counts();

  /// Tệp Excel các đơn khớp bộ lọc ([from], [to] là ngày đặt, `null` = không giới hạn) — chủ / quản lý, ADMIN.
  Future<List<int>> exportExcel({String? status, String? keyword, DateTime? from, DateTime? to});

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
