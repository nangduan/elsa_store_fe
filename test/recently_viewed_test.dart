import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/storage/app_preferences.dart';
import 'package:flutter_skeleton/features/home/data/models/product_response.dart';
import 'package:flutter_skeleton/features/recent/recently_viewed.dart';
import 'package:flutter_skeleton/features/recent/recently_viewed_strip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

ProductResponse _p(int id, {double price = 100000, double? sale}) =>
    ProductResponse(id: id, name: 'SP $id', basePrice: price, salePrice: sale, discountPercent: sale == null ? null : 10);

void main() {
  late RecentlyViewedStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = RecentlyViewedStore(AppPreferences(await SharedPreferences.getInstance()));
  });

  test('mới xem lên đầu, không trùng, tối đa 20, giữ giá để hiện thẻ', () async {
    for (var i = 1; i <= 22; i++) {
      await store.add(_p(i));
    }
    await store.add(_p(5, sale: 90000));
    final items = store.read();
    expect(items.length, RecentlyViewedStore.max);
    expect(items.first.id, 5);
    expect(items.first.effectivePrice, 90000);
    expect(items.where((p) => p.id == 5).length, 1);
    expect(items.any((p) => p.id == 1 || p.id == 2), isFalse, reason: 'hai sản phẩm xem lâu nhất bị đẩy ra');
  });

  test('bỏ sản phẩm không có id, xoá một / xoá hết', () async {
    await store.add(ProductResponse(name: 'không id'));
    expect(store.read(), isEmpty);
    await store.add(_p(1));
    await store.add(_p(2));
    expect((await store.remove(1)).map((p) => p.id), [2]);
    await store.clear();
    expect(store.read(), isEmpty);
  });

  test('cubit dùng chung: trang chi tiết ghi, trang chủ thấy ngay', () async {
    final cubit = RecentlyViewedCubit(store);
    expect(cubit.state, isEmpty);
    await cubit.record(_p(7));
    await cubit.record(_p(8));
    expect(cubit.state.map((p) => p.id), [8, 7]);
    await cubit.clear();
    expect(cubit.state, isEmpty);
  });

  testWidgets('dải "Đã xem gần đây" ẩn khi trống, hiện thẻ không tràn khi có', (tester) async {
    final cubit = RecentlyViewedCubit(store);
    if (getIt.isRegistered<RecentlyViewedCubit>()) getIt.unregister<RecentlyViewedCubit>();
    getIt.registerSingleton<RecentlyViewedCubit>(cubit);
    addTearDown(() => getIt.unregister<RecentlyViewedCubit>());

    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: RecentlyViewedStrip())));
    expect(find.text('Đã xem gần đây'), findsNothing);

    await cubit.record(ProductResponse(id: 1, name: 'Giày chạy bộ siêu nhẹ phiên bản rất dài', basePrice: 1200000, salePrice: 999000));
    await cubit.record(_p(2));
    await tester.pump();
    expect(find.text('Đã xem gần đây'), findsOneWidget);
    expect(find.textContaining('Giày chạy bộ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
