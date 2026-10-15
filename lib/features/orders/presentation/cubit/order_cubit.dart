import 'package:injectable/injectable.dart';

import '../../../../core/bloc/load_state.dart';
import '../../data/models/order_response.dart';
import '../../domain/usecases/get_orders_use_case.dart';

/// Danh sách đơn theo vai trò (BE tự lọc): khách thấy đơn của mình, cửa hàng thấy đơn của cửa hàng, ADMIN thấy tất cả.
@injectable
class OrderCubit extends LoadCubit<List<OrderResponse>> {
  OrderCubit(this._getOrders);

  final GetOrdersUseCase _getOrders;

  @override
  Future<void> load() => guard(_fetch);

  /// Tải lại ngầm (khi có thông báo mới): giữ nguyên danh sách đang hiện, bỏ qua lỗi.
  Future<void> refresh() async {
    try {
      final orders = await _fetch();
      if (!isClosed) emit(state.toSuccess(orders));
    } catch (_) {
      // Lần tải có chủ đích sau đó sẽ báo lỗi nếu cần.
    }
  }

  /// Thay một đơn vừa cập nhật (đổi trạng thái…) mà không tải lại cả danh sách.
  void replace(OrderResponse order) {
    final current = state.data;
    if (current == null) return;
    emit(state.toSuccess([for (final item in current) item.id == order.id ? order : item]));
  }

  void remove(int id) {
    final current = state.data;
    if (current == null) return;
    emit(state.toSuccess([for (final item in current) if (item.id != id) item]));
  }

  Future<List<OrderResponse>> _fetch() async {
    final orders = List<OrderResponse>.from(await _getOrders());
    orders.sort((a, b) => _dateOf(b).compareTo(_dateOf(a)));
    return orders;
  }

  static DateTime _dateOf(OrderResponse order) =>
      DateTime.tryParse(order.orderDate ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
}
