import 'package:flutter/material.dart';
import 'package:flutter_skeleton/features/product/presentation/widgets/size_guide.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('chỉ sản phẩm có size giày (số 30–50) mới có bảng size', () {
    expect(SizeGuide.appliesTo(['39', '40', ' 41 ']), isTrue);
    expect(SizeGuide.appliesTo(['S', 'M', 'L']), isFalse);
    expect(SizeGuide.appliesTo([null, 'Free size', '120']), isFalse);
    expect(SizeGuide.shoeSizes(['39', 'M', '40', '39']), {39, 40});
  });

  test('gợi ý size nhỏ nhất đi vừa chiều dài bàn chân', () {
    expect(SizeGuide.suggest(24.0)?.eu, 38);
    expect(SizeGuide.suggest(24.2)?.eu, 39);
    expect(SizeGuide.suggest(25.6)?.eu, 41);
    expect(SizeGuide.suggest(29.0)?.eu, 46);
    expect(SizeGuide.suggest(31), isNull, reason: 'ngoài bảng');
    expect(SizeGuide.suggest(10), isNull);
  });

  testWidgets('nhập chiều dài chân thì gợi ý size và báo sản phẩm có size đó không', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SizeGuideSheet(available: {40, 41}))));

    await tester.enterText(find.byType(TextField), '25,5');
    await tester.pump();
    expect(find.textContaining('Gợi ý: size 41'), findsOneWidget);
    expect(find.textContaining('sản phẩm này có size 41'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '23');
    await tester.pump();
    expect(find.textContaining('chưa có size 36'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
