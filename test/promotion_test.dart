import 'package:flutter_skeleton/features/promotion/data/promotion_data.dart';
import 'package:flutter_skeleton/features/promotion/domain/entities/promotion.dart';
import 'package:flutter_skeleton/features/promotion/domain/repositories/promotion_repository.dart';
import 'package:flutter_skeleton/features/promotion/presentation/promotion_cubits.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepository implements PromotionRepository {
  final saved = <(Map<String, dynamic>, int?)>[];
  List<Promotion> items = [];

  @override
  Future<List<Promotion>> promotions() async => items;

  @override
  Future<Promotion> save(PromotionDraft draft, {int? id}) async {
    saved.add((draft.toJson(), id));
    return Promotion(id: id ?? 1, name: draft.name, kind: draft.kind, value: draft.value, enabled: draft.enabled);
  }

  @override
  Future<void> delete(int id) async => items.removeWhere((p) => p.id == id);

  @override
  Future<List<ProductOption>> products() async => const [ProductOption(id: 10, name: 'Giay')];
}

PromotionDraft _draft({
  PromotionScope scope = PromotionScope.products,
  PromotionKind kind = PromotionKind.percent,
  double value = 20,
  String coupon = '',
  Set<int> products = const {10, 11},
  double? minOrder,
}) =>
    PromotionDraft(
      name: ' Sale giay ',
      description: '  ',
      kind: kind,
      value: value,
      scope: scope,
      couponCode: coupon,
      productIds: products,
      minOrderValue: minOrder,
      startDate: DateTime(2026, 10, 1),
      endDate: DateTime(2026, 10, 31),
    );

void main() {
  group('Đọc khuyến mãi từ BE', () {
    test('suy ra kiểu áp dụng từ mã và sản phẩm', () {
      final coupon = PromotionModels.promotion({'id': 1, 'type': 1, 'value': 50000, 'couponCode': 'GIAM50K', 'status': 1});
      expect(coupon.scope, PromotionScope.coupon);
      expect(coupon.kind, PromotionKind.amount);
      final products = PromotionModels.promotion({'id': 2, 'type': 2, 'value': 20, 'productIds': [10, 11], 'status': 1});
      expect(products.scope, PromotionScope.products);
      expect(products.productIds, [10, 11]);
      final order = PromotionModels.promotion({'id': 3, 'type': 2, 'value': 10, 'productIds': [], 'status': 0});
      expect(order.scope, PromotionScope.order);
      expect(order.enabled, isFalse);
      expect(PromotionModels.promotion({'id': 4}).enabled, isTrue, reason: 'BE cũ không gửi status = đang bật');
    });

    test('tình trạng theo ngày và công tắc', () {
      final now = DateTime(2026, 10, 14, 23, 30);
      Promotion p({DateTime? start, DateTime? end, bool enabled = true}) =>
          Promotion(id: 1, name: 'x', kind: PromotionKind.percent, value: 1, enabled: enabled, startDate: start, endDate: end);
      expect(p().phase(now), PromotionPhase.running);
      expect(p(end: DateTime(2026, 10, 14)).phase(now), PromotionPhase.running, reason: 'cả ngày kết thúc vẫn chạy');
      expect(p(end: DateTime(2026, 10, 13)).phase(now), PromotionPhase.ended);
      expect(p(start: DateTime(2026, 10, 15)).phase(now), PromotionPhase.upcoming);
      expect(p(enabled: false).phase(now), PromotionPhase.paused);
      expect(p().periodLabel, 'Không giới hạn thời gian');
      expect(p(start: DateTime(2026, 10, 1)).periodLabel, 'Từ 01/10/2026');
    });
  });

  group('Form khuyến mãi', () {
    test('báo lỗi tiếng Việt trước khi gửi', () {
      expect(_draft().error, isNull);
      expect(_draft(value: 0).error, 'Mức giảm phải lớn hơn 0');
      expect(_draft(value: 120).error, 'Giảm theo phần trăm tối đa 100%');
      expect(_draft(kind: PromotionKind.amount, value: 120).error, isNull);
      expect(_draft(products: {}).error, 'Chọn ít nhất một sản phẩm được giảm giá');
      expect(_draft(scope: PromotionScope.coupon, coupon: 'ab').error, contains('3–30 ký tự'));
      expect(_draft(scope: PromotionScope.coupon, coupon: 'giam50k', products: {}).error, isNull);
      expect(
        PromotionDraft(
          name: 'x',
          kind: PromotionKind.amount,
          value: 1,
          scope: PromotionScope.order,
          startDate: DateTime(2026, 10, 2),
          endDate: DateTime(2026, 10, 1),
        ).error,
        'Ngày kết thúc phải sau ngày bắt đầu',
      );
    });

    test('gửi lên đúng theo kiểu áp dụng', () {
      final products = _draft(minOrder: 100000).toJson();
      expect(products['name'], 'Sale giay');
      expect(products['description'], isNull);
      expect(products['couponCode'], isNull);
      expect(products['minOrderValue'], isNull, reason: 'giảm giá sản phẩm không có điều kiện đơn tối thiểu');
      expect(products['productIds'], [10, 11]);
      expect(products['startDate'], '2026-10-01');
      expect(products['status'], 1);

      final order = _draft(scope: PromotionScope.order, minOrder: 300000).toJson();
      expect(order['productIds'], isEmpty, reason: 'giảm cả đơn phải gỡ hết sản phẩm cũ');
      expect(order['minOrderValue'], 300000);

      final coupon = _draft(scope: PromotionScope.coupon, coupon: ' giam50k ', products: {}).toJson();
      expect(coupon['couponCode'], 'GIAM50K');
      expect(coupon['productIds'], isEmpty, reason: 'mã không chọn sản phẩm = mọi sản phẩm');
    });

    test('form không gửi khi còn lỗi; lưu gửi kèm id khi sửa', () async {
      final repo = _FakeRepository();
      final cubit = PromotionFormCubit(repo);
      await cubit.load();
      expect(cubit.state.data?.single.name, 'Giay');

      final bad = await cubit.save(_draft(products: {}));
      expect(bad.isSuccess, isFalse);
      expect(repo.saved, isEmpty);

      final ok = await cubit.save(_draft(), id: 7);
      expect(ok.isSuccess, isTrue);
      expect(repo.saved.single.$2, 7);
      await cubit.close();
    });
  });

  test('tạm dừng gửi lại nguyên khuyến mãi, chỉ đổi công tắc', () async {
    final repo = _FakeRepository()
      ..items = [
        const Promotion(
          id: 5,
          name: 'Ma 50k',
          kind: PromotionKind.amount,
          value: 50000,
          enabled: true,
          couponCode: 'GIAM50K',
          minOrderValue: 500000,
          productIds: [10],
        ),
      ];
    final cubit = PromotionsCubit(repo);
    await cubit.load();
    await cubit.toggle(repo.items.single);
    final (json, id) = repo.saved.single;
    expect(id, 5);
    expect(json['status'], 0);
    expect(json['couponCode'], 'GIAM50K');
    expect(json['minOrderValue'], 500000);
    expect(json['productIds'], [10]);
    await cubit.close();
  });
}
