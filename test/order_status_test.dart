import 'package:flutter/material.dart';
import 'package:flutter_skeleton/features/orders/data/models/order_response.dart';
import 'package:flutter_skeleton/features/orders/data/models/order_timeline_entry.dart';
import 'package:flutter_skeleton/features/orders/presentation/widgets/cancel_reason_sheet.dart';
import 'package:flutter_skeleton/features/orders/presentation/widgets/order_timeline_view.dart';
import 'package:flutter_skeleton/features/orders/presentation/widgets/order_widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('đọc đơn đang giao, lý do huỷ và dòng thời gian từ BE', () {
    final order = OrderResponse.fromJson({
      'id': 5,
      'status': 'DANG_GIAO',
      'allowedNextStatuses': ['HOAN_THANH'],
      'timeline': [
        {'status': 'CHUA_XAC_NHAN', 'at': '2026-10-15T09:00:00', 'byRole': 'CUSTOMER', 'byName': 'An'},
        {'status': 'DA_XAC_NHAN', 'at': '2026-10-15T09:05:00', 'byRole': 'SYSTEM', 'note': 'Đã thanh toán qua VNPay'},
        {'status': 'DANG_GIAO', 'at': '2026-10-15T11:00:00', 'byRole': 'STORE'},
      ],
    });
    expect(order.isShipping, isTrue);
    expect(order.isConfirmed, isFalse);
    expect(order.status, 2);
    expect(order.allows('HOAN_THANH'), isTrue);
    expect(order.timeline.map((e) => e.status), ['CHUA_XAC_NHAN', 'DA_XAC_NHAN', 'DANG_GIAO']);
    expect(order.timeline[1].bySystem, isTrue);
    expect(order.timeline[0].at, DateTime(2026, 10, 15, 9));

    final cancelled = OrderResponse.fromJson({'status': 'DA_HUY', 'cancelReason': 'Đặt nhầm size'});
    expect(cancelled.isCancelled, isTrue);
    expect(cancelled.cancelReason, 'Đặt nhầm size');
    expect(cancelled.timeline, isEmpty, reason: 'danh sách đơn không kèm dòng thời gian');

    expect(orderStatusStyle('DANG_GIAO').$1, 'Đang giao');
    expect(orderStatusStyle('LA').$1, 'Không rõ');
    expect(
      OrderTimelineView.label(const OrderTimelineEntry(status: 'HOAN_THANH', byRole: 'CUSTOMER')),
      'Khách đã nhận hàng',
    );
  });

  testWidgets('dòng thời gian: mới nhất ở trên, việc của khách ghi "Bạn", khách không thấy tên nhân viên',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: OrderTimelineView(
          customerView: true,
          entries: [
            OrderTimelineEntry(status: 'CHUA_XAC_NHAN', at: DateTime(2026, 10, 15, 9), byRole: 'CUSTOMER', byName: 'An'),
            OrderTimelineEntry(status: 'DA_HUY', at: DateTime(2026, 10, 15, 10), byRole: 'STORE', note: 'Hết hàng'),
          ],
        ),
      ),
    ));
    final cancelled = tester.getTopLeft(find.text('Đơn bị huỷ'));
    final placed = tester.getTopLeft(find.text('Đặt hàng'));
    expect(cancelled.dy, lessThan(placed.dy));
    expect(find.textContaining('Bạn'), findsOneWidget);
    expect(find.textContaining('Cửa hàng'), findsOneWidget);
    expect(find.text('Lý do: Hết hàng'), findsOneWidget);
  });

  testWidgets('huỷ đơn: phải chọn hoặc nhập lý do mới bấm được', (tester) async {
    String? result = 'chưa đóng';
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => result = await CancelReasonSheet.show(context, customer: true),
            child: const Text('mở'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();

    Finder button() => find.ancestor(
          of: find.text('Xác nhận huỷ đơn'),
          matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
        );
    expect(tester.widget<ButtonStyleButton>(button().first).onPressed, isNull, reason: 'chưa chọn lý do');

    await tester.tap(find.text('Lý do khác'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(tester.widget<ButtonStyleButton>(button().first).onPressed, isNull, reason: 'chỉ có khoảng trắng');

    await tester.enterText(find.byType(TextField), '  Giao chậm quá  ');
    await tester.pump();
    await tester.tap(find.text('Xác nhận huỷ đơn'));
    await tester.pumpAndSettle();
    expect(result, 'Giao chậm quá');

    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(CancelReasonSheet.customerReasons[1]));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xác nhận huỷ đơn'));
    await tester.pumpAndSettle();
    expect(result, CancelReasonSheet.customerReasons[1]);
  });
}
