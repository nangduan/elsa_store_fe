import 'package:injectable/injectable.dart';

import '../../../orders/data/models/order_response.dart';
import '../../domain/entities/checkout.dart';
import '../../domain/repositories/checkout_repository.dart';
import '../datasources/checkout_api.dart';
import '../models/checkout_models.dart';

@LazySingleton(as: CheckoutRepository)
class CheckoutRepositoryImpl implements CheckoutRepository {
  CheckoutRepositoryImpl(this._api);

  final CheckoutApi _api;

  @override
  Future<Quote> quote(List<CheckoutLine> lines, {String? couponCode, bool useCoins = false}) async =>
      (await _api.quote({
        'items': lines.map((line) => line.toJson()).toList(),
        if (couponCode != null && couponCode.trim().isNotEmpty) 'couponCode': couponCode.trim(),
        if (useCoins) 'useCoins': true,
      }))
          .parse(QuoteModel.fromJson);

  @override
  Future<OrderResponse> placeOrder({
    required List<CheckoutLine> lines,
    required ShippingAddress address,
    required PaymentMethod method,
    String? couponCode,
    String? note,
    bool fromCart = false,
    bool useCoins = false,
  }) async =>
      (await _api.placeOrder({
        if (address.id != null) 'addressId': address.id,
        'receiverName': address.fullName.trim(),
        'receiverPhone': address.phone.trim(),
        'shippingAddress': address.fullAddress,
        'paymentMethod': method.code,
        if (couponCode != null && couponCode.trim().isNotEmpty) 'couponCode': couponCode.trim(),
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
        'fromCart': fromCart,
        if (useCoins) 'useCoins': true,
        'items': lines.map((line) => line.toJson()).toList(),
      }))
          .parse(OrderResponse.fromJson);

  @override
  Future<List<ShippingAddress>> addresses() async =>
      (await _api.addresses()).parseList(AddressModel.fromJson);

  @override
  Future<ShippingAddress> saveAddress(ShippingAddress address) async {
    final body = AddressModel.toJson(address);
    final response = address.id == null
        ? await _api.createAddress(body)
        : await _api.updateAddress(address.id!, body);
    return response.parse(AddressModel.fromJson);
  }

  @override
  Future<void> deleteAddress(int id) async => (await _api.deleteAddress(id)).ensureSuccess();

  @override
  Future<List<Coupon>> coupons(int storeId) async =>
      (await _api.coupons(storeId)).parseList(CouponModel.fromJson);

  @override
  Future<PaymentLink> vnpayLink(int orderId) async =>
      (await _api.vnpayLink(orderId, null)).parse(PaymentModels.link);

  @override
  Future<PaymentResult> confirmVnPay(Map<String, String> params) async =>
      (await _api.confirmVnPay(params)).parse(PaymentModels.result);

  @override
  Future<OrderResponse> order(int id) async => (await _api.order(id)).parse(OrderResponse.fromJson);
}
