import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_skeleton/features/home/data/highlights_data.dart';
import 'package:flutter_skeleton/features/home/data/models/product_response.dart';
import 'package:flutter_skeleton/features/home/presentation/widgets/home_highlights.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo implements HomeHighlightsRepository {
  _Repo(this.data);

  final HomeHighlights data;

  @override
  Future<HomeHighlights> highlights({int size = 10}) async => data;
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
}
