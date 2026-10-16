import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_skeleton/features/home/data/highlights_data.dart';
import 'package:flutter_skeleton/features/home/data/models/product_response.dart';
import 'package:flutter_skeleton/features/home/presentation/widgets/home_highlights.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/storage/app_preferences.dart';
import 'package:flutter_skeleton/features/recent/recently_viewed.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repo implements HomeHighlightsRepository {
  _Repo(this.data);

  final HomeHighlights data;

  @override
  Future<HomeHighlights> highlights({int size = 10}) async => data;

  final forYouCalls = <List<int>>[];

  @override
  Future<List<ProductResponse>> forYou(List<int> recent, {int size = 10}) async {
    forYouCalls.add(recent);
    return recent.isEmpty ? const [] : [ProductResponse(id: 9, name: 'Gợi ý D', basePrice: 300000)];
  }
}

Future<void> _pump(WidgetTester tester, HomeHighlights data) async {
  await tester.binding.setSurfaceSize(const Size(400, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: BlocProvider(
        create: (_) => HomeHighlightsCubit(_Repo(data))..load(),
        child: const SingleChildScrollView(child: HomeHighlightsSection()),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('hai dải thật từ BE; nhãn "Giảm đến" lấy mức giảm lớn nhất', (tester) async {
    await _pump(
      tester,
      HomeHighlights(
        onSale: [
          ProductResponse(id: 1, name: 'Giày A', basePrice: 500000, salePrice: 300000, discountPercent: 40),
          ProductResponse(id: 2, name: 'Giày B', basePrice: 500000, salePrice: 450000, discountPercent: 10),
        ],
        bestSellers: [ProductResponse(id: 3, name: 'Áo C', basePrice: 200000)],
      ),
    );
    expect(find.text('Đang giảm giá'), findsOneWidget);
    expect(find.text('Giảm đến 40%'), findsOneWidget);
    expect(find.text('Bán chạy'), findsOneWidget);
    expect(find.text('Áo C'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chưa có hàng giảm giá / đơn hoàn thành thì không hiện gì', (tester) async {
    await _pump(tester, const HomeHighlights());
    expect(find.text('Đang giảm giá'), findsNothing);
    expect(find.text('Bán chạy'), findsNothing);
    expect(const HomeHighlights().maxDiscount, isNull);
  });

  testWidgets('"Gợi ý cho bạn" dựa trên Đã xem gần đây, tự tải lại khi xem thêm, trống thì ẩn', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final recent = RecentlyViewedCubit(RecentlyViewedStore(AppPreferences(await SharedPreferences.getInstance())));
    final repo = _Repo(const HomeHighlights());
    getIt.registerSingleton<RecentlyViewedCubit>(recent);
    getIt.registerFactory<ForYouCubit>(() => ForYouCubit(repo, recent));
    addTearDown(getIt.reset);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SingleChildScrollView(child: ForYouStrip()))));
    await tester.pumpAndSettle();
    expect(find.text('Gợi ý cho bạn'), findsNothing, reason: 'chưa xem gì thì không có gợi ý');

    await recent.record(ProductResponse(id: 5, name: 'Giày E', basePrice: 100000));
    await tester.pumpAndSettle();
    expect(repo.forYouCalls.last, [5]);
    expect(find.text('Gợi ý cho bạn'), findsOneWidget);
    expect(find.text('Gợi ý D'), findsOneWidget);
  });
}
