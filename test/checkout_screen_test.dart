import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/features/checkout/data/models/checkout_models.dart';
import 'package:flutter_skeleton/features/checkout/domain/entities/checkout.dart';
import 'package:flutter_skeleton/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:flutter_skeleton/features/checkout/domain/usecases/checkout_usecases.dart';
import 'package:flutter_skeleton/features/checkout/presentation/checkout_cubit.dart';
import 'package:flutter_skeleton/features/checkout/presentation/checkout_screen.dart';
import 'package:flutter_test/flutter_test.dart';

class _Checkout implements CheckoutRepository {
  _Checkout(this.quoteJson);

  final Map<String, dynamic> quoteJson;

  @override
  Future<Quote> quote(List<CheckoutLine> lines, {String? couponCode, bool useCoins = false}) async =>
      QuoteModel.fromJson({...quoteJson, if (useCoins) 'coinsUsed': 20000, if (useCoins) 'total': quoteJson['total'] - 20000});

  @override
  Future<List<ShippingAddress>> addresses() async =>
      const [ShippingAddress(id: 1, fullName: 'Nguyễn Văn A', phone: '0901234567', detail: '12 Lê Lợi', isDefault: true)];

  @override
  Future<List<Coupon>> coupons(int storeId) async => const [
        Coupon(code: 'CHIDEP', name: 'Chỉ cho dép', isPercent: true, value: 10, productIds: [99]),
        Coupon(code: 'DON500', name: 'Đơn lớn', isPercent: false, value: 50000, minOrderValue: 500000),
        Coupon(code: 'GIAY20', name: 'Giày giảm 20K', isPercent: false, value: 20000, productIds: [1]),
      ];

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<void> _pump(WidgetTester tester, Map<String, dynamic> quote) async {
  final repo = _Checkout(quote);
  getIt.registerFactory<CheckoutCubit>(() => CheckoutCubit(QuoteCheckout(repo), GetAddresses(repo), PlaceOrder(repo)));
  getIt.registerFactory<GetCoupons>(() => GetCoupons(repo));
  addTearDown(() async => getIt.reset());
  await tester.binding.setSurfaceSize(const Size(400, 1800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const MaterialApp(
    home: CheckoutScreen(lines: [CheckoutLine(variantId: 11, quantity: 1)]),
  ));
  await tester.pumpAndSettle();
}

Map<String, dynamic> _quote({required double shipping, double? missing}) => {
      'storeId': 3,
      'storeName': 'Elsa Q1',
      'items': [
        {
          'productVariantId': 11,
          'productId': 1,
          'productName': 'Giày chạy bộ',
          'color': 'Đen',
          'size': '42',
          'quantity': 1,
          'originalUnitPrice': 300000,
          'unitPrice': 300000,
          'discount': 0,
          'lineTotal': 300000,
        },
      ],
      'originalSubtotal': 300000,
      'subtotal': 300000,
      'productDiscount': 0,
      'orderDiscount': 0,
      'totalDiscount': 0,
      'shippingFee': shipping,
      'freeShippingThreshold': missing == null ? null : 500000,
      'amountToFreeShipping': missing,
      'total': 300000 + shipping,
    };

void main() {
  testWidgets('thanh toán: dòng phí giao, gợi ý mua thêm để miễn phí, tổng đã gồm phí giao', (tester) async {
    await _pump(tester, _quote(shipping: 30000, missing: 200000));
    expect(find.text('Phí giao hàng'), findsOneWidget);
    expect(find.textContaining('30.000'), findsWidgets);
    expect(find.textContaining('Mua thêm 200.000'), findsOneWidget);
    expect(find.textContaining('330.000'), findsWidgets);
    expect(find.text('12 Lê Lợi'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chọn mã: mã dùng được lên đầu; mã chưa dùng được làm mờ kèm lý do', (tester) async {
    await _pump(tester, _quote(shipping: 0));
    await tester.tap(find.text('Chọn mã'));
    await tester.pumpAndSettle();
    expect(find.text('Không áp dụng cho sản phẩm trong đơn'), findsOneWidget);
    expect(find.textContaining('Mua thêm 200.000'), findsOneWidget);
    final top = tester.getTopLeft(find.text('GIAY20')).dy;
    expect(top, lessThan(tester.getTopLeft(find.text('CHIDEP')).dy));
    expect(top, lessThan(tester.getTopLeft(find.text('DON500')).dy));
    await tester.tap(find.text('CHIDEP'));
    await tester.pumpAndSettle();
    expect(find.text('CHIDEP'), findsOneWidget, reason: 'mã bị khoá không chọn được, sheet vẫn mở');
    expect(tester.takeException(), isNull);
  });

  testWidgets('có xu: bật "Dùng xu" thì có dòng giảm và tổng giảm theo; nhắc xu sẽ nhận', (tester) async {
    await _pump(tester, {..._quote(shipping: 0), 'coinBalance': 25000, 'coinsUsable': 20000, 'coinsReward': 3000});
    expect(find.text('Dùng xu (có 25.000 xu)'), findsOneWidget);
    expect(find.textContaining('Nhận +3.000 xu'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Dùng 20.000 xu'), findsOneWidget);
    expect(find.textContaining('280.000'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chưa có xu thì không hiện ô dùng xu', (tester) async {
    await _pump(tester, _quote(shipping: 0));
    expect(find.textContaining('Dùng xu'), findsNothing);
  });

  testWidgets('thanh toán: miễn phí giao thì ghi "Miễn phí", không có gợi ý', (tester) async {
    await _pump(tester, _quote(shipping: 0));
    expect(find.text('Miễn phí'), findsOneWidget);
    expect(find.textContaining('Mua thêm'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
