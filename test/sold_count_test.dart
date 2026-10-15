import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/utils/formatters.dart';
import 'package:flutter_skeleton/features/home/data/models/product_response.dart';
import 'package:flutter_skeleton/features/review/presentation/widgets/stars.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('số lượng gọn cho thẻ sản phẩm', () {
    expect(Fmt.compactCount(950), '950');
    expect(Fmt.compactCount(1234), '1,2k');
    expect(Fmt.compactCount(1999), '1,9k');
    expect(Fmt.compactCount(25400), '25k');
    expect(ProductResponse.fromJson({'soldCount': 12}).soldCount, 12);
    expect(ProductResponse.fromJson({}).soldCount, 0);
  });

  testWidgets('nhãn đánh giá kèm đã bán; chưa đánh giá vẫn hiện đã bán; không có gì thì ẩn', (tester) async {
    Future<void> pump(Widget child) =>
        tester.pumpWidget(MaterialApp(home: Scaffold(body: SizedBox(width: 160, child: child))));

    await pump(const RatingBadge(average: 4.5, count: 12, sold: 1234));
    expect(find.text(' · Đã bán 1,2k'), findsOneWidget);
    await pump(const RatingBadge(average: null, count: 0, sold: 3));
    expect(find.text('Đã bán 3'), findsOneWidget);
    await pump(const RatingBadge(average: null, count: 0));
    expect(find.byType(Text), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
