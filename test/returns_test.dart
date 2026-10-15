import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/network/paged.dart';
import 'package:flutter_skeleton/features/orders/data/models/order_item_response.dart';
import 'package:flutter_skeleton/features/orders/data/models/order_response.dart';
import 'package:flutter_skeleton/features/returns/data/return_data.dart';
import 'package:flutter_skeleton/features/returns/domain/return_request.dart';
import 'package:flutter_skeleton/features/returns/presentation/return_cubits.dart';
import 'package:flutter_skeleton/features/returns/presentation/return_detail_screen.dart';
import 'package:flutter_skeleton/features/returns/presentation/return_form_screen.dart';
import 'package:flutter_test/flutter_test.dart';

ReturnRequest _request({String status = 'CHO_DUYET', List<String> actions = const []}) => ReturnModels.request({
      'id': 9,
      'code': 'TH-261016-ABCD',
      'orderId': 50,
      'orderCode': 'ORD-1',
      'storeName': 'Elsa',
      'customerName': 'Nguyễn Văn A',
      'status': status,
      'reason': 'Sai kích cỡ',
      'suggestedRefund': 450000,
      'items': [
        {'productVariantId': 200, 'productName': 'Giày', 'color': 'Đen', 'size': '42', 'quantity': 1, 'lineRefund': 450000},
      ],
      'allowedActions': actions,
    });

class _FakeReturns implements ReturnRepository {
  final rejected = <String>[];

  @override
  Future<ReturnRequest> get(int id) async => _request(actions: const ['APPROVE', 'REJECT']);

  @override
  Future<ReturnRequest> reject(int id, {required String note}) async {
    rejected.add(note);
    return _request(status: 'TU_CHOI');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  test('đọc yêu cầu trả hàng và hạn trả của đơn', () {
    final r = _request(actions: const ['CANCEL']);
    expect(r.status, ReturnStatus.pending);
    expect(r.can(ReturnAction.cancel), isTrue);
    expect(r.can(ReturnAction.refund), isFalse);
    expect(r.items.single.options, 'Đen / 42');
    expect(r.itemCount, 1);
    expect(ReturnStatus.parse('DA_HOAN_TIEN'), ReturnStatus.refunded);

    final now = DateTime(2026, 10, 16, 12);
    final order = OrderResponse.fromJson({'status': 'HOAN_THANH', 'returnDeadline': '2026-10-17T09:00:00'});
    expect(order.canRequestReturn(now), isTrue);
    expect(order.canRequestReturn(DateTime(2026, 10, 18)), isFalse, reason: 'quá hạn');
    expect(OrderResponse.fromJson({'status': 'DANG_GIAO'}).canRequestReturn(now), isFalse);
  });

  testWidgets('form trả hàng: phải chọn món và lý do; số lượng không quá số đã mua', (tester) async {
    final order = OrderResponse(
      id: 50,
      code: 'ORD-1',
      statusName: 'HOAN_THANH',
      returnDeadline: DateTime(2030),
      items: [OrderItemResponse(productVariantId: 200, productName: 'Giày chạy bộ', quantity: 2, color: 'Đen')],
    );
    await tester.binding.setSurfaceSize(const Size(400, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(home: ReturnFormScreen(order: order)));

    Finder submit() => find.ancestor(
          of: find.text('Gửi yêu cầu trả hàng'),
          matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
        );
    expect(tester.widget<ButtonStyleButton>(submit()).onPressed, isNull);

    await tester.tap(find.text('Giày chạy bộ'));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);
    await tester.tap(find.byTooltip('Thêm'));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);
    final add = tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.add_rounded));
    expect(add.onPressed, isNull, reason: 'đã bằng số đã mua');
    expect(tester.widget<ButtonStyleButton>(submit()).onPressed, isNull, reason: 'chưa chọn lý do');

    await tester.tap(find.text(ReturnFormScreen.reasons[2]));
    await tester.pump();
    expect(tester.widget<ButtonStyleButton>(submit()).onPressed, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chi tiết: nút theo quyền, từ chối bắt buộc có lý do', (tester) async {
    final repo = _FakeReturns();
    getIt.registerFactory<ReturnDetailCubit>(() => ReturnDetailCubit(repo));
    addTearDown(() => getIt.unregister<ReturnDetailCubit>());
    await tester.binding.setSurfaceSize(const Size(400, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: ReturnDetailScreen(id: 9)));
    await tester.pumpAndSettle();
    expect(find.text('Duyệt yêu cầu'), findsOneWidget);
    expect(find.text('Từ chối'), findsOneWidget);
    expect(find.text('Đã nhận hàng và hoàn tiền'), findsNothing, reason: 'nhân viên không có quyền hoàn tiền');
    expect(find.text('Huỷ yêu cầu'), findsNothing);

    await tester.tap(find.text('Từ chối'));
    await tester.pumpAndSettle();
    Finder confirm() => find.ancestor(
          of: find.text('Từ chối').last,
          matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
        );
    expect(tester.widget<ButtonStyleButton>(confirm()).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'Đã qua sử dụng');
    await tester.pump();
    await tester.tap(confirm());
    await tester.pumpAndSettle();
    expect(repo.rejected, ['Đã qua sử dụng']);
    expect(find.text('Bị từ chối'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('danh sách cửa hàng lọc theo trạng thái', () async {
    final calls = <ReturnStatus?>[];
    final cubit = ReturnsCubit(_ListRepo(calls))..init(storeSide: true, status: ReturnStatus.pending);
    await cubit.load();
    await cubit.filter(() => null);
    expect(calls, [ReturnStatus.pending, null]);
  });
}

class _ListRepo implements ReturnRepository {
  _ListRepo(this.calls);

  final List<ReturnStatus?> calls;

  @override
  Future<Paged<ReturnRequest>> forStore({ReturnStatus? status, required int page, required int size}) async {
    calls.add(status);
    return const Paged.empty();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
