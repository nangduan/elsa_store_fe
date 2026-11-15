import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/features/compare/compare.dart';
import 'package:flutter_skeleton/features/home/data/models/product_response.dart';
import 'package:flutter_skeleton/features/product/data/models/product_detail_response.dart';
import 'package:flutter_skeleton/features/product/domain/repositories/product_repository.dart';
import 'package:flutter_skeleton/features/review/domain/review.dart';
import 'package:flutter_test/flutter_test.dart';

/// So sánh sản phẩm: chọn tối đa 3, bảng giá / đánh giá / đã bán / cửa hàng / màu / cỡ, bỏ bớt cột.
class _Products implements ProductRepository {
  @override
  Future<ProductDetailResponse?> getProductDetail(int productId) async => ProductDetailResponse.fromJson({
        'id': productId,
        'name': productId == 1 ? 'Giày chạy bộ Elsa phiên bản giới hạn có tên rất dài' : 'Giày thể thao B',
        'basePrice': 450000,
        'storeName': 'Shop $productId',
        'categoryName': 'Giày',
        'soldCount': productId * 10,
        'inStock': productId == 1,
        'shippingFee': productId == 1 ? 0 : 30000,
        'productVariants': [
          {'id': productId * 10, 'color': 'Đen', 'size': '41', 'price': 450000},
          {'id': productId * 10 + 1, 'color': 'Trắng', 'size': '42', 'price': 520000, 'salePrice': 480000},
        ],
      });

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Reviews implements ReviewRepository {
  @override
  Future<ReviewSummary> summary(int productId) async =>
      productId == 1 ? const ReviewSummary(average: 4.5, count: 12) : const ReviewSummary();

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  test('chọn tối đa 3 sản phẩm, bấm lại thì bỏ', () {
    final list = CompareList();
    for (var i = 1; i <= 3; i++) {
      expect(list.toggle(ProductResponse(id: i, name: 'SP $i')), isTrue);
    }
    expect(list.toggle(ProductResponse(id: 4)), isFalse);
    expect(list.items.value.length, 3);
    expect(list.toggle(ProductResponse(id: 2)), isTrue);
    expect(list.items.value.map((p) => p.id), [1, 3]);
  });

  testWidgets('bảng so sánh ở máy hẹp; bỏ một sản phẩm thì về trạng thái chọn thêm', (tester) async {
    final list = CompareList()
      ..toggle(ProductResponse(id: 1, name: 'A'))
      ..toggle(ProductResponse(id: 2, name: 'B'));
    getIt
      ..registerSingleton<CompareList>(list)
      ..registerSingleton<ProductRepository>(_Products())
      ..registerSingleton<ReviewRepository>(_Reviews());
    addTearDown(getIt.reset);
    await tester.binding.setSurfaceSize(const Size(340, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: CompareScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Giày thể thao B'), findsOneWidget);
    expect(find.textContaining('450.000'), findsNWidgets(2), reason: 'giá thấp nhất của mỗi sản phẩm');
    expect(find.text('4,5★ (12)'), findsOneWidget);
    expect(find.text('Chưa có'), findsOneWidget);
    expect(find.text('Đen, Trắng'), findsNWidgets(2));
    expect(find.text('Miễn phí'), findsOneWidget);
    expect(find.text('Hết hàng'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Bỏ khỏi so sánh').first);
    await tester.pumpAndSettle();
    expect(find.text('Chọn thêm sản phẩm để so sánh'), findsOneWidget);
  });
}
