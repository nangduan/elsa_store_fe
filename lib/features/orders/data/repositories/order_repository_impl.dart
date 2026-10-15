import 'package:injectable/injectable.dart';

import '../../../../core/network/paged.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_api.dart';
import '../models/create_order_item_request.dart';
import '../models/create_order_request.dart';
import '../models/order_response.dart';

@LazySingleton(as: OrderRepository)
class OrderRepositoryImpl implements OrderRepository {
  OrderRepositoryImpl(this._api);

  final OrderApi _api;

  @override
  Future<Paged<OrderResponse>> page({String? status, String? keyword, required int page, required int size}) async =>
      (await _api.page(status: status, keyword: keyword, page: page, size: size)).parsePage(OrderResponse.fromJson);

  @override
  Future<Map<String, int>> counts() async =>
      (await _api.counts()).json.map((key, value) => MapEntry(key, value is num ? value.toInt() : 0));

  @override
  Future<OrderResponse> getOrder(int id) async =>
      (await _api.getOrder(id)).parse(OrderResponse.fromJson);

  @override
  Future<OrderResponse> createCounterOrder({
    int? customerId,
    required List<CreateOrderItemRequest> items,
    int? paymentMethod,
  }) async =>
      (await _api.createOrder(
        CreateOrderRequest(customerId: customerId, paymentMethod: paymentMethod, items: items),
      ))
          .parse(OrderResponse.fromJson);

  @override
  Future<OrderResponse> updateStatus(int id, String status, {String? reason}) async =>
      (await _api.updateStatus(id, status, reason: reason)).parse(OrderResponse.fromJson);

  @override
  Future<OrderResponse> updatePaymentStatus(int id, String paymentStatus) async =>
      (await _api.updatePaymentStatus(id, paymentStatus)).parse(OrderResponse.fromJson);

  @override
  Future<void> deleteOrder(int id) async => (await _api.deleteOrder(id)).ensureSuccess();
}
