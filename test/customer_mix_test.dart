import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/utils/formatters.dart';
import 'package:flutter_skeleton/features/report/data/models/report_models.dart';
import 'package:flutter_skeleton/features/report/domain/entities/report.dart';
import 'package:flutter_skeleton/features/report/presentation/reports_screen.dart';
import 'package:flutter_test/flutter_test.dart';

/// Khách mới & quay lại ở màn Báo cáo.
void main() {
  test('đọc khách mới / quay lại', () {
    final mix = ReportModels.customerMix({
      'newCustomers': 3,
      'returningCustomers': 1,
      'newRevenue': 600000,
      'returningRevenue': 400000,
      'newShare': 60.0,
      'guestOrders': 2,
    });
    expect((mix.customers, mix.newShare, mix.returningRate), (4, 60.0, 25.0));
    expect(const CustomerMix().returningRate, isNull);
  });

  Future<void> pump(WidgetTester tester, CustomerMix mix) async {
    await tester.binding.setSurfaceSize(const Size(340, 400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: CustomerMixView(mix: mix))),
    ));
  }

  testWidgets('hai thanh kèm số khách, doanh thu và tỉ lệ; máy hẹp không tràn', (tester) async {
    await pump(
      tester,
      const CustomerMix(
        newCustomers: 3,
        returningCustomers: 1,
        newRevenue: 600000,
        returningRevenue: 400000,
        newShare: 60,
        guestOrders: 2,
      ),
    );
    expect(find.text('Khách mới · 3 khách'), findsOneWidget);
    expect(find.text('Khách quay lại · 1 khách'), findsOneWidget);
    expect(find.text(Fmt.money(600000)), findsOneWidget);
    expect(find.textContaining('${Fmt.percent(60)} doanh thu từ khách mới'), findsOneWidget);
    expect(find.textContaining('2 đơn tại quầy không gắn khách'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('kỳ chưa có khách thì báo', (tester) async {
    await pump(tester, const CustomerMix());
    expect(find.text('Kỳ này chưa có khách nào hoàn thành đơn.'), findsOneWidget);
  });
}
