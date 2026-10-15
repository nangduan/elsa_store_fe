import 'package:injectable/injectable.dart';

import '../../../orders/data/models/order_response.dart';
import '../entities/checkout.dart';
import '../repositories/checkout_repository.dart';

@injectable
class QuoteCheckout {
  const QuoteCheckout(this._repository);

  final CheckoutRepository _repository;

  Future<Quote> call(List<CheckoutLine> lines, {String? couponCode, bool useCoins = false}) =>
      _repository.quote(lines, couponCode: couponCode, useCoins: useCoins);
}

@injectable
class PlaceOrder {
  const PlaceOrder(this._repository);

  final CheckoutRepository _repository;

  Future<OrderResponse> call({
    required List<CheckoutLine> lines,
    required ShippingAddress address,
    required PaymentMethod method,
    String? couponCode,
    String? note,
    bool fromCart = false,
    bool useCoins = false,
  }) =>
      _repository.placeOrder(
        lines: lines,
        address: address,
        method: method,
        couponCode: couponCode,
        note: note,
        fromCart: fromCart,
        useCoins: useCoins,
      );
}

@injectable
class GetAddresses {
  const GetAddresses(this._repository);

  final CheckoutRepository _repository;

  Future<List<ShippingAddress>> call() => _repository.addresses();
}

@injectable
class SaveAddress {
  const SaveAddress(this._repository);

  final CheckoutRepository _repository;

  Future<ShippingAddress> call(ShippingAddress address) => _repository.saveAddress(address);
}

@injectable
class DeleteAddress {
  const DeleteAddress(this._repository);

  final CheckoutRepository _repository;

  Future<void> call(int id) => _repository.deleteAddress(id);
}

@injectable
class GetCoupons {
  const GetCoupons(this._repository);

  final CheckoutRepository _repository;

  Future<List<Coupon>> call(int storeId) => _repository.coupons(storeId);
}

@injectable
class CreateVnPayLink {
  const CreateVnPayLink(this._repository);

  final CheckoutRepository _repository;

  Future<PaymentLink> call(int orderId) => _repository.vnpayLink(orderId);
}

@injectable
class ConfirmVnPay {
  const ConfirmVnPay(this._repository);

  final CheckoutRepository _repository;

  Future<PaymentResult> call(Map<String, String> params) => _repository.confirmVnPay(params);
}

@injectable
class GetPlacedOrder {
  const GetPlacedOrder(this._repository);

  final CheckoutRepository _repository;

  Future<OrderResponse> call(int id) => _repository.order(id);
}
