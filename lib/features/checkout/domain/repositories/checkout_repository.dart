import '../../../orders/data/models/order_response.dart';
import '../entities/checkout.dart';

abstract interface class CheckoutRepository {
  Future<Quote> quote(List<CheckoutLine> lines, {String? couponCode});

  Future<OrderResponse> placeOrder({
    required List<CheckoutLine> lines,
    required ShippingAddress address,
    required PaymentMethod method,
    String? couponCode,
    String? note,
    bool fromCart = false,
  });

  Future<List<ShippingAddress>> addresses();

  Future<ShippingAddress> saveAddress(ShippingAddress address);

  Future<void> deleteAddress(int id);

  Future<List<Coupon>> coupons(int storeId);

  Future<PaymentLink> vnpayLink(int orderId);

  Future<PaymentResult> confirmVnPay(Map<String, String> params);

  Future<OrderResponse> order(int id);
}
