import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/enums/app_enums.dart';
import 'package:flutter_skeleton/core/network/paged.dart';
import 'package:flutter_skeleton/features/auth/domain/entities/session.dart';
import 'package:flutter_skeleton/features/auth/presentation/session/session_cubit.dart';
import 'package:flutter_skeleton/features/checkout/domain/entities/checkout.dart';
import 'package:flutter_skeleton/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:flutter_skeleton/features/checkout/domain/usecases/checkout_usecases.dart';
import 'package:flutter_skeleton/features/home/data/models/product_response.dart';
import 'package:flutter_skeleton/features/product/presentation/widgets/store_coupons.dart';
import 'package:flutter_skeleton/features/search/domain/search.dart';
import 'package:flutter_skeleton/features/store/data/models/store_model.dart';
import 'package:flutter_skeleton/features/store/domain/entities/store.dart';
import 'package:flutter_skeleton/features/store/domain/repositories/store_repository.dart';
import 'package:flutter_skeleton/features/store/presentation/store_page_screen.dart';
import 'package:flutter_skeleton/features/wishlist/wishlist.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeStores implements StoreRepository {
  _FakeStores({this.isFollowing});

  bool? isFollowing;
  int followers = 0;

  @override
  Future<Store> publicStore(int id) async => StoreModel.fromJson({
        'id': id,
        'name': 'Elsa Quận 1',
        'address': '1 Nguyễn Huệ',
        'description': 'Giày chính hãng',
        'shippingFee': 30000,
        'freeShippingThreshold': 500000,
        'ratingAverage': 4.6,
        'ratingCount': 12,
        'productCount': 3,
        'soldCount': 1250,
        'paused': true,
        'pauseNote': 'Nghỉ lễ đến thứ Hai',
        'followerCount': followers,
        'following': isFollowing,
      });

  @override
  Future<Store> setFollowing(int id, {required bool follow}) async {
    isFollowing = follow;
    followers += follow ? 1 : -1;
    return publicStore(id);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _FakeSearch implements SearchRepository {
  final queries = <SearchQuery>[];

  @override
  Future<Paged<ProductResponse>> search(SearchQuery query, {required int page, required int size}) async {
    queries.add(query);
    return Paged(
      items: [
        for (var i = 1; i <= 3; i++) ProductResponse(id: i, name: 'Giày $i', basePrice: 100000.0 * i, storeId: 7),
      ],
      page: 0,
      size: size,
      totalElements: 3,
      totalPages: 1,
    );
  }
}

/// Khách chưa đăng nhập: nút trái tim trên thẻ sản phẩm chỉ cần biết chưa có phiên.
class _Guest implements SessionCubit {
  @override
  Session? get session => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Coupons implements CheckoutRepository {
  @override
  Future<List<Coupon>> coupons(int storeId) async => const [
        Coupon(code: 'CHIDEP', name: 'Chỉ cho dép', isPercent: true, value: 10, productIds: [99]),
      ];

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _NoWishlist implements WishlistRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Customer implements SessionCubit {
  @override
  Session? get session => const Session(userId: 7, role: Role.user, username: 'khach01');

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  test('tìm sản phẩm theo cửa hàng gửi storeId lên BE', () {
    final json = const SearchQuery(showAll: true, storeId: 7).toJson(page: 0, size: 20);
    expect(json['storeId'], 7);
    expect(const SearchQuery(showAll: true).toJson(page: 0, size: 20).containsKey('storeId'), isFalse);
  });

  testWidgets('trang cửa hàng: thông tin, đánh giá chung, sản phẩm của cửa hàng', (tester) async {
    final search = _FakeSearch();
    getIt.registerFactory<StorePageCubit>(() => StorePageCubit(_FakeStores()));
    getIt.registerFactory<StoreProductsCubit>(() => StoreProductsCubit(search));
    getIt.registerSingleton<SessionCubit>(_Guest());
    getIt.registerSingleton<WishlistCubit>(WishlistCubit.watching(_NoWishlist(), const Stream.empty(), null));
    getIt.registerFactory<StoreCouponsCubit>(() => StoreCouponsCubit(GetCoupons(_Coupons())));
    addTearDown(() {
      getIt.unregister<StoreCouponsCubit>();
      getIt.unregister<StorePageCubit>();
      getIt.unregister<StoreProductsCubit>();
      getIt.unregister<SessionCubit>();
      getIt.unregister<WishlistCubit>();
    });

    await tester.binding.setSurfaceSize(const Size(400, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: StorePageScreen(storeId: 7)));
    await tester.pumpAndSettle();

    expect(find.text('Elsa Quận 1'), findsWidgets);
    expect(find.textContaining('★ 4.6 (12 đánh giá)'), findsOneWidget);
    expect(find.textContaining('Đã bán 1.250'), findsOneWidget);
    expect(find.textContaining('miễn phí cho đơn từ 500.000'), findsOneWidget);
    expect(find.text('Sản phẩm (3)'), findsOneWidget);
    expect(find.textContaining('tạm nghỉ, chưa nhận đơn mới: Nghỉ lễ đến thứ Hai'), findsOneWidget);
    expect(find.text('Giày 1'), findsOneWidget);
    expect(find.textContaining('CHIDEP'), findsOneWidget, reason: 'trang cửa hàng hiện mọi mã, kể cả mã giới hạn sản phẩm');
    expect(search.queries.single.storeId, 7);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text(SearchSort.priceAsc.label));
    await tester.pumpAndSettle();
    expect(search.queries.last.sort, SearchSort.priceAsc);
  });

  testWidgets('khách đã đăng nhập theo dõi / bỏ theo dõi cửa hàng', (tester) async {
    final stores = _FakeStores(isFollowing: false);
    getIt.registerFactory<StorePageCubit>(() => StorePageCubit(stores));
    getIt.registerFactory<StoreProductsCubit>(() => StoreProductsCubit(_FakeSearch()));
    getIt.registerSingleton<SessionCubit>(_Customer());
    getIt.registerSingleton<WishlistCubit>(WishlistCubit.watching(_NoWishlist(), const Stream.empty(), null));
    getIt.registerFactory<StoreCouponsCubit>(() => StoreCouponsCubit(GetCoupons(_Coupons())));
    addTearDown(() async => getIt.reset());
    await tester.binding.setSurfaceSize(const Size(400, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: StorePageScreen(storeId: 7)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Theo dõi'));
    await tester.pumpAndSettle();
    expect(stores.isFollowing, isTrue);
    expect(find.text('Đang theo dõi'), findsOneWidget);
    expect(find.textContaining('1 người theo dõi'), findsOneWidget);

    await tester.tap(find.text('Đang theo dõi'));
    await tester.pumpAndSettle();
    expect(stores.isFollowing, isFalse);
    expect(find.textContaining('người theo dõi'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
