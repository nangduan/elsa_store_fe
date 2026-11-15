import 'package:flutter/material.dart';
import 'package:flutter_skeleton/features/orders/data/models/order_response.dart';
import 'package:flutter_skeleton/features/orders/presentation/widgets/internal_note_card.dart';
import 'package:flutter_test/flutter_test.dart';

/// Ghi chú nội bộ của đơn (chỉ phía cửa hàng).
void main() {
  test('đọc ghi chú nội bộ', () {
    final order = OrderResponse.fromJson({
      'id': 5,
      'internalNote': 'Khách hẹn giao sau 17h',
      'internalNoteBy': 'Nhân viên A',
      'internalNoteAt': '2026-11-15T09:30:00',
    });
    expect((order.internalNote, order.internalNoteBy, order.internalNoteAt), ('Khách hẹn giao sau 17h', 'Nhân viên A',
        DateTime(2026, 11, 15, 9, 30)));
    expect(OrderResponse.fromJson({'id': 6}).internalNote, isNull);
  });

  Future<List<String?>> pump(WidgetTester tester, OrderResponse order) async {
    await tester.binding.setSurfaceSize(const Size(340, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final results = <String?>[];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => Padding(
            padding: const EdgeInsets.all(16),
            child: InternalNoteCard(
              order: order,
              onEdit: () async => results.add(await InternalNoteCard.edit(context, order.internalNote)),
            ),
          ),
        ),
      ),
    ));
    return results;
  }

  testWidgets('chưa có ghi chú: nút Thêm, lưu trả chữ đã nhập', (tester) async {
    final results = await pump(tester, OrderResponse.fromJson({'id': 5}));
    expect(find.text('Thêm'), findsOneWidget);
    await tester.tap(find.text('Thêm'));
    await tester.pumpAndSettle();
    expect(find.text('Xoá ghi chú'), findsNothing);
    await tester.enterText(find.byType(TextField), '  Đã gọi xác nhận  ');
    await tester.tap(find.text('Lưu ghi chú'));
    await tester.pumpAndSettle();
    expect(results, ['Đã gọi xác nhận']);
  });

  testWidgets('có ghi chú: hiện người ghi + lúc ghi; Xoá ghi chú trả chuỗi rỗng', (tester) async {
    final results = await pump(
      tester,
      OrderResponse.fromJson({'id': 5, 'internalNote': 'Khách hẹn giao sau 17h', 'internalNoteBy': 'Nhân viên A',
        'internalNoteAt': '2026-11-15T09:30:00'}),
    );
    expect(find.text('Khách hẹn giao sau 17h'), findsOneWidget);
    expect(find.textContaining('Nhân viên A · '), findsOneWidget);
    await tester.tap(find.text('Sửa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xoá ghi chú'));
    await tester.pumpAndSettle();
    expect(results, ['']);
    expect(tester.takeException(), isNull);
  });
}
