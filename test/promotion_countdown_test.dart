import 'package:flutter/material.dart';
import 'package:flutter_skeleton/features/product/presentation/widgets/promotion_countdown.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, DateTime endsAt, DateTime Function() now) =>
    tester.pumpWidget(MaterialApp(home: Scaffold(body: PromotionCountdown(endsAt: endsAt, now: now))));

void main() {
  test('định dạng thời gian còn lại', () {
    expect(PromotionCountdown.format(const Duration(days: 2, hours: 5, minutes: 12, seconds: 30)), '2 ngày 05:12:30');
    expect(PromotionCountdown.format(const Duration(minutes: 3, seconds: 4)), '00:03:04');
  });

  testWidgets('còn dưới 3 ngày: đếm ngược từng giây rồi báo đã kết thúc', (tester) async {
    var clock = DateTime(2026, 10, 20, 23, 59, 58);
    await _pump(tester, DateTime(2026, 10, 21), () => clock);
    expect(find.text('Kết thúc sau 00:00:02'), findsOneWidget);
    clock = clock.add(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Kết thúc sau 00:00:01'), findsOneWidget);
    clock = clock.add(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Khuyến mãi đã kết thúc'), findsOneWidget);
  });

  testWidgets('còn xa: ghi ngày cuối cùng còn áp dụng', (tester) async {
    await _pump(tester, DateTime(2026, 10, 31), () => DateTime(2026, 10, 16, 9));
    expect(find.text('Áp dụng đến hết 30/10/2026'), findsOneWidget);
  });
}
