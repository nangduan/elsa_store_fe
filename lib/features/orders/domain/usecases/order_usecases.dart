import 'package:injectable/injectable.dart';

import '../../data/models/create_order_item_request.dart';
import '../../data/models/order_response.dart';
import '../repositories/order_repository.dart';

@injectable
class GetOrderUseCase {
  const GetOrderUseCase(this._repository);

  final OrderRepository _repository;

  Future<OrderResponse> call(int id) => _repository.getOrder(id);
}

/// Nhân viên / quản lý / chủ lập đơn tại quầy.
@injectable
class CreateCounterOrderUseCase {
  const CreateCounterOrderUseCase(this._repository);

  final OrderRepository _repository;

  Future<OrderResponse> call({
    int? customerId,
    required List<CreateOrderItemRequest> items,
    int? paymentMethod,
  }) =>
      _repository.createCounterOrder(customerId: customerId, items: items, paymentMethod: paymentMethod);
}

@injectable
class UpdateOrderStatusUseCase {
  const UpdateOrderStatusUseCase(this._repository);

  final OrderRepository _repository;

  Future<OrderResponse> call(int id, String status, {String? reason, String? carrier, String? trackingCode}) =>
      _repository.updateStatus(id, status, reason: reason, carrier: carrier, trackingCode: trackingCode);
}

@injectable
class UpdateOrderTrackingUseCase {
  const UpdateOrderTrackingUseCase(this._repository);

  final OrderRepository _repository;

  Future<OrderResponse> call(int id, {String? carrier, String? trackingCode}) =>
      _repository.updateTracking(id, carrier: carrier, trackingCode: trackingCode);
}

@injectable
class UpdateOrderPaymentUseCase {
  const UpdateOrderPaymentUseCase(this._repository);

  final OrderRepository _repository;

  Future<OrderResponse> call(int id, String paymentStatus) =>
      _repository.updatePaymentStatus(id, paymentStatus);
}

@injectable
class DeleteOrderUseCase {
  const DeleteOrderUseCase(this._repository);

  final OrderRepository _repository;

  Future<void> call(int id) => _repository.deleteOrder(id);
}
