import 'package:flutter_skeleton/core/network/app_exception.dart';
import 'package:flutter_skeleton/features/cart/data/models/cart_item_response.dart';
import 'package:flutter_skeleton/features/cart/data/models/cart_response.dart';
import 'package:flutter_skeleton/features/checkout/data/models/checkout_models.dart';
import 'package:flutter_skeleton/features/checkout/domain/entities/checkout.dart';
import 'package:flutter_skeleton/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:flutter_skeleton/features/checkout/domain/usecases/checkout_usecases.dart';
import 'package:flutter_skeleton/features/checkout/presentation/checkout_cubit.dart';
import 'package:flutter_skeleton/features/checkout/presentation/payment/vnpay_flow.dart';
import 'package:flutter_skeleton/features/home/data/models/product_response.dart';
import 'package:flutter_skeleton/features/orders/data/models/order_response.dart';
import 'package:flutter_test/flutter_test.dart';

Quote _quote({String? coupon, double orderDiscount = 0, bool stockProblem = false, int coinsUsed = 0}) => Quote(
      storeId: 1,
      storeName: 'Store A',
      lines: const [
        QuoteLine(
          variantId: 100,
          productId: 10,
          productName: 'Giay',
          quantity: 1,
          originalUnitPrice: 1800000,
          unitPrice: 1440000,
          discount: 360000,
          lineTotal: 1440000,
        ),
      ],
      originalSubtotal: 1800000,
      subtotal: 1440000,
      productDiscount: 360000,
      orderDiscount: orderDiscount,
      couponCode: coupon,
      totalDiscount: 360000 + orderDiscount,
      total: 1440000 - orderDiscount - coinsUsed,
      stockProblem: stockProblem,
      coinBalance: 30000,
      coinsUsable: 30000,
      coinsUsed: coinsUsed,
      coinsReward: (1440000 - orderDiscount - coinsUsed) ~/ 100,
    );

const _home = ShippingAddress(id: 5, fullName: 'Nguyen Van A', phone: '0901234567', detail: '12 Le Loi', isDefault: true);

class _FakeRepository implements CheckoutRepository {
  final placed = <Map<String, Object?>>[];
  final couponsTried = <String?>[];
  List<ShippingAddress> addressBook = const [_home];

  @override
  Future<Quote> quote(List<CheckoutLine> lines, {String? couponCode, bool useCoins = false}) async {
    couponsTried.add(couponCode);
    if (couponCode == 'NOPE') throw const AppException('Mã giảm giá không tồn tại.');
    final coins = useCoins ? 30000 : 0;
    if (couponCode == 'GIAM50K') return _quote(coupon: 'GIAM50K', orderDiscount: 50000, coinsUsed: coins);
    return _quote(coinsUsed: coins);
  }

  @override
  Future<OrderResponse> placeOrder({
    required List<CheckoutLine> lines,
    required ShippingAddress address,
    required PaymentMethod method,
    String? couponCode,
    String? note,
    bool fromCart = false,
    bool useCoins = false,
  }) async {
    placed.add({
      'address': address.id,
      'method': method,
      'coupon': couponCode,
      'note': note,
      'fromCart': fromCart,
      if (useCoins) 'useCoins': true,
    });
    return OrderResponse(id: 900, code: 'ORD-261014-ABCDEF', finalAmount: 1390000, paymentMethod: method.name.toUpperCase());
  }

  @override
  Future<List<ShippingAddress>> addresses() async => addressBook;

  @override
  Future<ShippingAddress> saveAddress(ShippingAddress address) async => address;

  @override
  Future<void> deleteAddress(int id) async {}

  @override
  Future<List<Coupon>> coupons(int storeId) async => const [];

  @override
  Future<PaymentLink> vnpayLink(int orderId) async => PaymentLink(orderId: orderId, url: 'https://sandbox.vnpayment.vn/x');

  @override
  Future<PaymentResult> confirmVnPay(Map<String, String> params) async =>
      const PaymentResult(orderId: 900, paid: true);

  @override
  Future<OrderResponse> order(int id) async => OrderResponse(id: id);
}

CheckoutCubit _cubit(_FakeRepository repo, {bool fromCart = false}) => CheckoutCubit(
      QuoteCheckout(repo),
      GetAddresses(repo),
      PlaceOrder(repo),
    ).init(const [CheckoutLine(variantId: 100, quantity: 1)], fromCart: fromCart);

void main() {
  group('Báo giá và model', () {
    test('đọc báo giá BE gửi về', () {
      final quote = QuoteModel.fromJson({
        'storeId': 1,
        'storeName': 'Store A',
        'items': [
          {
            'productVariantId': 100,
            'productId': 10,
            'productName': 'Giay',
            'color': 'Den',
            'size': '42',
            'quantity': 2,
            'originalUnitPrice': 1800000.0,
            'unitPrice': 1440000.0,
            'discount': 720000.0,
            'lineTotal': 2880000.0,
            'availableStock': 1,
            'insufficientStock': true,
          },
        ],
        'originalSubtotal': 3600000,
        'subtotal': 2880000,
        'productDiscount': 720000,
        'orderDiscount': 0,
        'totalDiscount': 720000,
        'total': 2880000,
        'stockProblem': true,
      });
      expect(quote.lines.single.options, 'Den / 42');
      expect(quote.lines.single.hasDiscount, isTrue);
      expect(quote.lines.single.insufficientStock, isTrue);
      expect(quote.stockProblem, isTrue);
      expect(quote.itemCount, 2);
    });

    test('địa chỉ đầy đủ bỏ phần trống', () {
      const a = ShippingAddress(fullName: 'A', phone: '1', detail: '12 Le Loi', ward: ' ', district: 'Quan 1', province: 'TP HCM');
      expect(a.fullAddress, '12 Le Loi, Quan 1, TP HCM');
      expect(AddressModel.toJson(a)['detail'], '12 Le Loi');
    });

    test('mã giảm giá: loại 2 là phần trăm', () {
      final coupon = CouponModel.fromJson({'couponCode': 'SALE10', 'name': 'Giam 10%', 'type': 2, 'value': 10, 'endDate': '2026-12-31'});
      expect(coupon.isPercent, isTrue);
      expect(coupon.endDate, DateTime(2026, 12, 31));
    });

    test('sản phẩm: giá khuyến mãi và hết hàng', () {
      final p = ProductResponse.fromJson({'basePrice': 1800000, 'salePrice': 1440000, 'discountPercent': 20, 'inStock': false});
      expect(p.hasDiscount, isTrue);
      expect(p.effectivePrice, 1440000);
      expect(p.soldOut, isTrue);
      expect(ProductResponse.fromJson({'basePrice': 100}).soldOut, isFalse, reason: 'chưa theo dõi kho thì vẫn bán');
    });

    test('giỏ hàng báo món vượt tồn kho / ngừng bán', () {
      final cart = CartResponse.fromJson({
        'items': [
          {'id': 1, 'quantity': 3, 'availableStock': 2, 'unitPrice': 10, 'originalUnitPrice': 12},
          {'id': 2, 'quantity': 1, 'unavailable': true},
          {'id': 3, 'quantity': 1},
        ],
      });
      expect(cart.items[0].exceedsStock, isTrue);
      expect(cart.items[0].hasDiscount, isTrue);
      expect(cart.items[1].orderable, isFalse);
      expect(cart.items[2].orderable, isTrue);
      expect(cart.hasProblems, isTrue);
      expect(CartItemResponse.fromJson({'quantity': 1, 'availableStock': 0}).soldOut, isTrue);
    });

    test('đơn hàng: nút theo danh sách BE cho phép, VNPay chưa trả thì trả lại được', () {
      final order = OrderResponse.fromJson({
        'id': 1,
        'status': 'CHUA_XAC_NHAN',
        'paymentStatus': 'THAT_BAI',
        'paymentMethod': 'VNPAY',
        'finalAmount': 150000,
        'discountAmount': 50000,
        'allowedNextStatuses': ['DA_HUY'],
        'items': [
          {'productName': 'Ao', 'unitPrice': 100000, 'originalUnitPrice': 150000, 'color': 'Den'},
        ],
      });
      expect(order.allows('DA_HUY'), isTrue);
      expect(order.allows('HOAN_THANH'), isFalse);
      expect(order.canPayOnline, isTrue);
      expect(order.hasDiscount, isTrue);
      expect(order.items.single.hasDiscount, isTrue);
      expect(order.items.single.options, 'Den');
      expect(OrderResponse.fromJson({'status': 'DA_HUY'}).allows('DA_HUY'), isNull, reason: 'BE cũ: màn tự quyết');
    });

    test('nhận diện địa chỉ kết quả VNPay theo đường dẫn', () {
      expect(VnPayFlow.isCallback(Uri.parse('http://10.0.2.2:8080/elsa-store/api/payment/vn-pay-callback?vnp_TxnRef=1-2')), isTrue);
      expect(VnPayFlow.isCallback(Uri.parse('https://sandbox.vnpayment.vn/paymentv2/vpcpay.html')), isFalse);
    });
  });

  group('CheckoutCubit', () {
    test('tải báo giá và chọn sẵn địa chỉ mặc định', () async {
      final repo = _FakeRepository();
      final cubit = _cubit(repo);
      await cubit.load();
      expect(cubit.state.quote.data?.total, 1440000);
      expect(cubit.state.address?.id, 5);
      expect(cubit.state.canPlace, isTrue);
      await cubit.close();
    });

    test('mã sai giữ nguyên báo giá cũ và hiện lý do; mã đúng áp vào', () async {
      final repo = _FakeRepository();
      final cubit = _cubit(repo);
      await cubit.load();

      expect(await cubit.applyCoupon('NOPE'), isFalse);
      expect(cubit.state.couponError, 'Mã giảm giá không tồn tại.');
      expect(cubit.state.quote.data?.total, 1440000);

      expect(await cubit.applyCoupon('GIAM50K'), isTrue);
      expect(cubit.state.couponError, isNull);
      expect(cubit.state.couponCode, 'GIAM50K');
      expect(cubit.state.quote.data?.total, 1390000);

      // Báo giá lại (ví dụ sau khi đổi địa chỉ) vẫn giữ mã đang áp.
      await cubit.refreshQuote();
      expect(repo.couponsTried.last, 'GIAM50K');

      await cubit.removeCoupon();
      expect(cubit.state.couponCode, isNull);
      await cubit.close();
    });

    test('không có địa chỉ thì không đặt được', () async {
      final repo = _FakeRepository()..addressBook = const [];
      final cubit = _cubit(repo);
      await cubit.load();
      expect(cubit.state.canPlace, isFalse);
      final result = await cubit.place();
      expect(result.isSuccess, isFalse);
      expect(repo.placed, isEmpty);
      await cubit.close();
    });

    test('đặt hàng gửi đúng địa chỉ, cách trả, mã, ghi chú, nguồn giỏ hàng', () async {
      final repo = _FakeRepository();
      final cubit = _cubit(repo, fromCart: true);
      await cubit.load();
      await cubit.applyCoupon('GIAM50K');
      cubit.selectMethod(PaymentMethod.vnpay);
      final result = await cubit.place(note: 'Giao gio hanh chinh');
      expect(result.isSuccess, isTrue);
      expect(result.value?.code, 'ORD-261014-ABCDEF');
      expect(repo.placed.single, {
        'address': 5,
        'method': PaymentMethod.vnpay,
        'coupon': 'GIAM50K',
        'note': 'Giao gio hanh chinh',
        'fromCart': true,
      });
      await cubit.close();
    });

    test('dùng xu: báo giá lại, giữ khi đổi mã, gửi khi đặt; tắt thì thôi', () async {
      final repo = _FakeRepository();
      final cubit = _cubit(repo);
      await cubit.load();
      expect(cubit.state.quote.data?.coinsUsed, 0);

      await cubit.setUseCoins(true);
      expect(cubit.state.quote.data?.total, 1410000);
      await cubit.applyCoupon('GIAM50K');
      expect(cubit.state.quote.data?.total, 1360000, reason: 'đổi mã vẫn giữ xu');
      await cubit.place();
      expect(repo.placed.last['useCoins'], isTrue);

      await cubit.setUseCoins(false);
      expect(cubit.state.quote.data?.coinsUsed, 0);
      await cubit.place();
      expect(repo.placed.last.containsKey('useCoins'), isFalse);
      expect(QuoteModel.fromJson({'coinBalance': 5, 'coinsUsable': 3, 'coinsUsed': 3, 'coinsReward': 9}).coinsReward, 9);
      await cubit.close();
    });

    test('vượt tồn kho thì không đặt được', () async {
      final repo = _FakeRepository();
      final cubit = _cubit(repo);
      await cubit.load();
      cubit.emit(cubit.state.copyWith(quote: cubit.state.quote.toSuccess(_quote(stockProblem: true))));
      expect(cubit.state.canPlace, isFalse);
      await cubit.close();
    });
  });
}
