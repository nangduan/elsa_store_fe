import 'package:flutter_skeleton/core/text/text.dart';
import 'package:flutter_skeleton/features/checkout/data/models/checkout_models.dart';
import 'package:flutter_skeleton/features/orders/data/models/order_response.dart';
import 'package:flutter_skeleton/features/product/data/models/product_detail_response.dart';
import 'package:flutter_skeleton/features/store/data/models/store_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('báo giá có phí giao và số tiền còn thiếu để được miễn phí', () {
    final quote = QuoteModel.fromJson({
      'storeId': 1,
      'storeName': 'Elsa',
      'items': [],
      'originalSubtotal': 300000,
      'subtotal': 300000,
      'total': 330000,
      'shippingFee': 30000,
      'freeShippingThreshold': 500000,
      'amountToFreeShipping': 200000,
    });
    expect(quote.shippingFee, 30000);
    expect(quote.total, 330000);
    expect(quote.amountToFreeShipping, 200000);

    final old = QuoteModel.fromJson({'storeId': 1, 'storeName': 'Elsa', 'items': [], 'total': 300000});
    expect(old.shippingFee, 0, reason: 'BE cũ không gửi phí giao = miễn phí');
    expect(old.amountToFreeShipping, isNull);
  });

  test('cửa hàng giữ chính sách giao hàng khi lưu vào phiên', () {
    final store = StoreModel.fromJson({'id': 3, 'name': 'Elsa', 'shippingFee': 25000, 'freeShippingThreshold': 400000});
    expect(store.chargesShipping, isTrue);
    final restored = StoreModel.fromJson(StoreModel.toJson(store));
    expect(restored, store);

    final free = StoreModel.fromJson({'id': 4, 'name': 'Free'});
    expect(free.chargesShipping, isFalse);
    expect(free.freeShippingThreshold, isNull);
  });

  test('đơn và trang sản phẩm đọc phí giao; câu chính sách dễ hiểu', () {
    expect(OrderResponse.fromJson({'shippingFee': 30000, 'finalAmount': 330000}).shippingFee, 30000);
    expect(OrderResponse.fromJson({'finalAmount': 100000}).shippingFee, isNull, reason: 'đơn tại quầy');

    final detail = ProductDetailResponse.fromJson({'id': 1, 'shippingFee': 0, 'storePaused': true, 'storePauseNote': 'Nghỉ lễ'});
    expect(detail.shippingFee, 0);
    expect(detail.storePaused, isTrue);
    expect(detail.storePauseNote, 'Nghỉ lễ');
    expect(ProductDetailResponse.fromJson({'id': 2}).storePaused, isFalse);
    expect(CheckoutStrings.shippingPolicy(0, null), 'Miễn phí giao hàng');
    expect(CheckoutStrings.shippingPolicy(30000, null), startsWith('Phí giao 30.000'));
    expect(CheckoutStrings.shippingPolicy(30000, 500000), contains('miễn phí cho đơn từ 500.000'));
  });
}
