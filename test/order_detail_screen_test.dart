import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/enums/app_enums.dart';
import 'package:flutter_skeleton/features/auth/domain/entities/session.dart';
import 'package:flutter_skeleton/features/auth/presentation/session/session_cubit.dart';
import 'package:flutter_skeleton/features/orders/data/models/order_response.dart';
import 'package:flutter_skeleton/features/orders/domain/repositories/order_repository.dart';
import 'package:flutter_skeleton/features/orders/domain/usecases/order_usecases.dart';
import 'package:flutter_skeleton/features/orders/presentation/screens/order_detail_screen.dart';
import 'package:flutter_test/flutter_test.dart';

class _Signed implements SessionCubit {
  _Signed(this.role);

  final Role role;

  @override
  Session? get session => Session(userId: 7, role: role, username: 'u');

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Orders implements OrderRepository {
  _Orders(this.json);

  final Map<String, dynamic> json;

  @override
  Future<OrderResponse> getOrder(int id) async => OrderResponse.fromJson(json);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<void> _pump(WidgetTester tester, Role role, Map<String, dynamic> order) async {
  final repo = _Orders(order);
  getIt.registerFactory<OrderDetailCubit>(() => OrderDetailCubit(
        GetOrderUseCase(repo),
        UpdateOrderStatusUseCase(repo),
        UpdateOrderPaymentUseCase(repo),
        DeleteOrderUseCase(repo),
        UpdateOrderTrackingUseCase(repo),
      ));
  getIt.registerSingleton<SessionCubit>(_Signed(role));
  addTearDown(() async => getIt.reset());
  await tester.binding.setSurfaceSize(const Size(400, 2400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const MaterialApp(home: OrderDetailScreen(orderId: 50)));
  await tester.pumpAndSettle();
}

Map<String, dynamic> _order(String status, {List<String> allowed = const [], String? deadline}) => {
      'id': 50,
      'code': 'ORD-261016-ABCDEF',
      'orderDate': '2026-10-16T09:00:00',
      'status': status,
      'paymentStatus': 'CHUA_THANH_TOAN',
      'paymentMethod': 'COD',
      'totalAmount': 1000000,
      'discountAmount': 100000,
      'shippingFee': 30000,
      'finalAmount': 930000,
      'storeName': 'Elsa Q1',
      'receiverName': 'Nguyễn Văn A',
      'receiverPhone': '0901234567',
      'shippingAddress': '12 Lê Lợi, Q1',
      'allowedNextStatuses': allowed,
      'returnDeadline': deadline,
      'items': [
        {'productVariantId': 11, 'productId': 1, 'productName': 'Giày chạy bộ', 'quantity': 2, 'unitPrice': 450000, 'lineTotal': 900000},
      ],
      'timeline': [
        {'status': 'CHUA_XAC_NHAN', 'at': '2026-10-16T09:00:00', 'byRole': 'CUSTOMER'},
        {'status': 'DA_XAC_NHAN', 'at': '2026-10-16T09:30:00', 'byRole': 'STORE'},
        {'status': 'DANG_GIAO', 'at': '2026-10-16T11:00:00', 'byRole': 'STORE'},
      ],
    };

void main() {
  testWidgets('khách: đơn đang giao có hành trình, phí giao và nút đã nhận hàng', (tester) async {
    await _pump(tester, Role.user, _order('DANG_GIAO', allowed: const ['HOAN_THANH']));
    expect(find.text('Hành trình đơn hàng'), findsOneWidget);
    expect(find.text('Đã giao cho đơn vị vận chuyển'), findsOneWidget);
    expect(find.text('Phí giao hàng'), findsOneWidget);
    expect(find.textContaining('930.000'), findsWidgets);
    expect(find.text('Đã nhận được hàng'), findsOneWidget);
    expect(find.text('Huỷ đơn'), findsNothing);
    expect(find.text('Mua lại'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('khách: đơn hoàn thành còn hạn có Mua lại và Yêu cầu trả hàng', (tester) async {
    final deadline = DateTime.now().add(const Duration(days: 3)).toIso8601String();
    await _pump(tester, Role.user, _order('HOAN_THANH', deadline: deadline));
    expect(find.text('Mua lại'), findsOneWidget);
    expect(find.text('Yêu cầu trả hàng'), findsOneWidget);
    expect(find.text('Đánh giá'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('đơn dùng xu: tách dòng xu khỏi giảm giá, ghi xu sẽ nhận', (tester) async {
    await _pump(tester, Role.user, {
      ..._order('DANG_GIAO', allowed: const ['HOAN_THANH']),
      'discountAmount': 120000,
      'coinsUsed': 20000,
      'coinsReward': 8000,
    });
    expect(find.text('Dùng 20.000 xu'), findsOneWidget);
    expect(find.textContaining('-100.000'), findsOneWidget, reason: 'giảm giá còn lại sau khi tách xu');
    expect(find.text('Nhận +8.000 xu khi hoàn thành'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cửa hàng: đơn đã xác nhận có nút giao cho đơn vị vận chuyển', (tester) async {
    await _pump(tester, Role.staff, _order('DA_XAC_NHAN', allowed: const ['DANG_GIAO', 'HOAN_THANH', 'DA_HUY']));
    expect(find.text('Giao cho đơn vị vận chuyển'), findsOneWidget);
    expect(find.text('Hoàn thành đơn'), findsOneWidget);
    expect(find.text('Huỷ đơn'), findsOneWidget);
    expect(find.text('Mua lại'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bấm back (nút hệ thống) đóng màn ngay, trả về "không đổi" — không treo', (tester) async {
    final repo = _Orders(_order('DANG_GIAO'));
    getIt.registerFactory<OrderDetailCubit>(() => OrderDetailCubit(
          GetOrderUseCase(repo),
          UpdateOrderStatusUseCase(repo),
          UpdateOrderPaymentUseCase(repo),
          DeleteOrderUseCase(repo),
          UpdateOrderTrackingUseCase(repo),
        ));
    getIt.registerSingleton<SessionCubit>(_Signed(Role.user));
    addTearDown(() async => getIt.reset());
    final results = <Object?>[];
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => results.add(await Navigator.of(context)
              .push<Object?>(MaterialPageRoute(builder: (_) => const OrderDetailScreen(orderId: 50)))),
          child: const Text('mở đơn'),
        ),
      ),
    ));
    await tester.tap(find.text('mở đơn'));
    await tester.pumpAndSettle();
    expect(find.byType(OrderDetailScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(OrderDetailScreen), findsNothing);
    expect(results, [false]);
  });
}
