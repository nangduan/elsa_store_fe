import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_skeleton/features/compare/compare.dart';
import 'package:flutter_skeleton/core/component/component.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/network/paged.dart';
import 'package:flutter_skeleton/core/text/chat_strings.dart';
import 'package:flutter_skeleton/core/storage/app_preferences.dart';
import 'package:flutter_skeleton/features/auth/domain/entities/session.dart';
import 'package:flutter_skeleton/features/auth/presentation/session/session_cubit.dart';
import 'package:flutter_skeleton/features/checkout/domain/entities/checkout.dart';
import 'package:flutter_skeleton/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:flutter_skeleton/features/checkout/domain/usecases/checkout_usecases.dart';
import 'package:flutter_skeleton/features/home/data/models/product_response.dart';
import 'package:flutter_skeleton/features/product/data/models/product_detail_response.dart';
import 'package:flutter_skeleton/features/product/domain/repositories/product_repository.dart';
import 'package:flutter_skeleton/features/product/domain/usecases/get_product_detail_use_case.dart';
import 'package:flutter_skeleton/features/product/presentation/cubit/product_detail_cubit.dart';
import 'package:flutter_skeleton/features/product/presentation/screens/product_detail_full_screen.dart';
import 'package:flutter_skeleton/features/product/presentation/widgets/related_products.dart';
import 'package:flutter_skeleton/features/product/presentation/widgets/store_coupons.dart';
import 'package:flutter_skeleton/features/question/domain/question.dart';
import 'package:flutter_skeleton/features/question/presentation/question_cubits.dart';
import 'package:flutter_skeleton/features/recent/recently_viewed.dart';
import 'package:flutter_skeleton/features/review/domain/review.dart';
import 'package:flutter_skeleton/features/review/presentation/review_cubits.dart';
import 'package:flutter_skeleton/features/wishlist/wishlist.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Guest implements SessionCubit {
  @override
  Session? get session => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _NoWishlist implements WishlistRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Products implements ProductRepository {
  _Products(this.detail);

  final Map<String, dynamic> detail;

  @override
  Future<ProductDetailResponse?> getProductDetail(int productId) async => ProductDetailResponse.fromJson(detail);

  @override
  Future<List<ProductResponse>> related(int productId, {int size = 8}) async => [
        ProductResponse(id: 2, name: 'Giày đi bộ', basePrice: 400000),
        ProductResponse(id: 3, name: 'Tất thể thao', basePrice: 50000, salePrice: 40000),
      ];

  @override
  Future<List<ProductResponse>> boughtTogether(int productId, {int size = 8}) async => [
        ProductResponse(id: 4, name: 'Xi đánh giày', basePrice: 60000),
      ];

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Checkout implements CheckoutRepository {
  @override
  Future<List<Coupon>> coupons(int storeId) async => const [
        Coupon(code: 'GIAM50K', name: 'Mã 50K', isPercent: false, value: 50000, minOrderValue: 500000),
        Coupon(code: 'CHIDEP', name: 'Chỉ dép', isPercent: true, value: 10, productIds: [99]),
      ];

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Reviews implements ReviewRepository {
  @override
  Future<ReviewSummary> summary(int productId) async => const ReviewSummary();

  @override
  Future<Paged<Review>> productReviews(
    int productId, {
    int? rating,
    bool withImages = false,
    bool helpfulFirst = false,
    required int page,
    required int size,
  }) async =>
      const Paged.empty();

  @override
  Future<ReviewEligibility> eligibility(int productId) async => const ReviewEligibility(canReview: false);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Questions implements QuestionRepository {
  @override
  Future<Paged<Question>> productQuestions(int productId, {required int page, required int size}) async =>
      const Paged.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<void> _pump(WidgetTester tester, Map<String, dynamic> detail, {ProductResponse? opened}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = AppPreferences(await SharedPreferences.getInstance());
  getIt.registerFactory<ProductDetailCubit>(() => ProductDetailCubit(GetProductDetailUseCase(_Products(detail))));
  getIt.registerFactory<RelatedProductsCubit>(() => RelatedProductsCubit(_Products(detail)));
  getIt.registerFactory<StoreCouponsCubit>(() => StoreCouponsCubit(GetCoupons(_Checkout())));
  getIt.registerFactory<ProductReviewsCubit>(() => ProductReviewsCubit(_Reviews()));
  getIt.registerFactory<ProductQuestionsCubit>(() => ProductQuestionsCubit(_Questions()));
  getIt.registerSingleton<SessionCubit>(_Guest());
  getIt.registerSingleton<WishlistCubit>(WishlistCubit.watching(_NoWishlist(), const Stream.empty(), null));
  getIt.registerSingleton<RecentlyViewedCubit>(RecentlyViewedCubit(RecentlyViewedStore(prefs)));
  getIt.registerSingleton<CompareList>(CompareList());
  addTearDown(() async => getIt.reset());
  await tester.binding.setSurfaceSize(const Size(400, 1800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    home: ProductDetailFullScreen(
      product: opened ?? ProductResponse(id: 1, name: 'Giày chạy bộ', basePrice: 500000, storeId: 3, storeName: 'Elsa Q1'),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('trang sản phẩm hiện chính sách giao hàng lấy từ dữ liệu chi tiết và ghi vào Đã xem gần đây', (tester) async {
    await _pump(tester, {
      'id': 1,
      'name': 'Giày chạy bộ',
      'basePrice': 500000,
      'shippingFee': 30000,
      'freeShippingThreshold': 500000,
      'salePrice': 450000,
      'promotionName': 'Giảm 10%',
      'promotionEndsAt': DateTime.now().add(const Duration(hours: 5)).toIso8601String(),
      'productVariants': [
        {'id': 11, 'color': 'Đen', 'size': '42', 'price': 500000, 'status': 1},
      ],
    });
    expect(find.textContaining('Phí giao 30.000'), findsOneWidget);
    expect(find.textContaining('Kết thúc sau 0'), findsOneWidget, reason: 'khuyến mãi còn vài giờ thì đếm ngược');
    expect(find.textContaining('miễn phí cho đơn từ 500.000'), findsOneWidget);
    expect(find.text('Xem cửa hàng'), findsOneWidget);
    expect(find.text('Mua ngay'), findsOneWidget);
    expect(getIt<RecentlyViewedCubit>().state.single.id, 1);
    expect(find.text('Sản phẩm tương tự'), findsOneWidget);
    expect(find.text('Khách mua sản phẩm này cũng mua'), findsOneWidget);
    expect(find.text('Hướng dẫn chọn size'), findsOneWidget, reason: 'phân loại size 42 là size giày');
    expect(find.text('Xi đánh giày'), findsOneWidget);
    expect(find.textContaining('GIAM50K'), findsOneWidget);
    expect(find.textContaining('CHIDEP'), findsNothing, reason: 'mã chỉ cho sản phẩm khác thì không hiện');

    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String?;
      return null;
    });
    await tester.tap(find.byTooltip('Sao chép mã GIAM50K'));
    await tester.pumpAndSettle();
    expect(copied, 'GIAM50K');
    expect(find.textContaining('Đã sao chép mã GIAM50K'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.tap(find.byTooltip('Chia sẻ'));
    await tester.pumpAndSettle();
    expect(copied, endsWith('/app-links/products/1'));
    expect(find.text('Giày đi bộ'), findsOneWidget);
    expect(find.text('Tất thể thao'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chạm ảnh sản phẩm mở trình xem toàn màn hình đúng ảnh đang xem', (tester) async {
    await _pump(tester, {
      'id': 1,
      'name': 'Giày chạy bộ',
      'basePrice': 500000,
      'images': ['/uploads/products/a.png', '/uploads/products/b.png'],
      'productVariants': [
        {'id': 11, 'color': 'Đen', 'size': '42', 'price': 500000, 'status': 1},
      ],
    });
    await tester.fling(find.byType(PageView).first, const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(PageView).first);
    await tester.pumpAndSettle();
    expect(find.byType(ImageViewer), findsOneWidget);
    expect(find.text('2/2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mở từ thông báo chỉ có id: lấy tên, cửa hàng từ chi tiết; Đã xem gần đây đủ tên', (tester) async {
    await _pump(
      tester,
      {
        'id': 1,
        'name': 'Giày chạy bộ',
        'imageUrl': '/uploads/products/a.png',
        'basePrice': 500000,
        'storeId': 3,
        'storeName': 'Elsa Q1',
        'productVariants': [
          {'id': 11, 'color': 'Đen', 'size': '42', 'price': 500000, 'status': 1},
        ],
      },
      opened: ProductResponse(id: 1),
    );
    expect(find.text('Giày chạy bộ'), findsWidgets);
    expect(find.text('Elsa Q1'), findsOneWidget);
    expect(find.byTooltip(ChatStrings.messageStore), findsOneWidget);
    final recent = getIt<RecentlyViewedCubit>().state.single;
    expect((recent.name, recent.imageUrl, recent.storeId), ('Giày chạy bộ', '/uploads/products/a.png', 3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('cửa hàng tạm nghỉ: hiện lời nhắn và khoá nút mua', (tester) async {
    await _pump(tester, {
      'id': 1,
      'name': 'Giày chạy bộ',
      'basePrice': 500000,
      'shippingFee': 0,
      'storePaused': true,
      'storePauseNote': 'Nghỉ Tết đến 05/02',
      'productVariants': [
        {'id': 11, 'color': 'Đen', 'size': '42', 'price': 500000, 'status': 1},
      ],
    });
    expect(find.textContaining('Miễn phí giao hàng'), findsOneWidget);
    expect(find.textContaining('tạm nghỉ, chưa nhận đơn mới: Nghỉ Tết đến 05/02'), findsOneWidget);
    final buy = find.ancestor(of: find.text('Tạm nghỉ'), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton));
    expect(tester.widget<ButtonStyleButton>(buy).onPressed, isNull);
    final add = find.ancestor(of: find.text('Thêm vào giỏ'), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton));
    expect(tester.widget<ButtonStyleButton>(add).onPressed, isNull);
    expect(tester.takeException(), isNull);
  });
}
