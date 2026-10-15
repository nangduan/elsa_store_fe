import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/enums/app_enums.dart';
import 'package:flutter_skeleton/core/network/paged.dart';
import 'package:flutter_skeleton/features/auth/domain/entities/session.dart';
import 'package:flutter_skeleton/features/auth/presentation/session/session_cubit.dart';
import 'package:flutter_skeleton/features/notification/services/notification_events.dart';
import 'package:flutter_skeleton/features/orders/data/models/order_response.dart';
import 'package:flutter_skeleton/features/orders/domain/repositories/order_repository.dart';
import 'package:flutter_skeleton/features/orders/presentation/cubit/order_cubit.dart';
import 'package:flutter_skeleton/features/orders/presentation/screens/orders_screen.dart';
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
  final calls = <(String?, String?)>[];

  @override
  Future<Paged<OrderResponse>> page({String? status, String? keyword, required int page, required int size}) async {
    calls.add((status, keyword));
    return Paged(
      items: [
        OrderResponse.fromJson({
          'id': 1,
          'code': 'ORD-261016-AAAAAA',
          'orderDate': '2026-10-16T09:00:00',
          'status': status ?? 'DANG_GIAO',
          'finalAmount': 330000,
          'customerName': 'Nguyễn Văn A',
          'customerPhone': '0901234567',
          'items': [
            {'productVariantId': 11, 'productName': 'Giày', 'quantity': 1},
          ],
        }),
      ],
      page: 0,
      size: size,
      totalElements: 1,
      totalPages: 1,
    );
  }

  @override
  Future<Map<String, int>> counts() async => {'ALL': 9, 'CHUA_XAC_NHAN': 3, 'DANG_GIAO': 2};

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<_Orders> _pump(WidgetTester tester, Role role, {int initialFilter = 0}) async {
  final repo = _Orders();
  getIt.registerFactory<OrdersCubit>(() => OrdersCubit(repo));
  getIt.registerFactory<OrderCountsCubit>(() => OrderCountsCubit(repo));
  getIt.registerSingleton<SessionCubit>(_Signed(role));
  getIt.registerSingleton<NotificationEvents>(NotificationEvents());
  addTearDown(() async => getIt.reset());
  await tester.binding.setSurfaceSize(const Size(400, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(home: OrdersScreen(initialFilter: initialFilter)));
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  testWidgets('chủ cửa hàng: đếm theo trạng thái, tìm theo SĐT, có nút xuất Excel', (tester) async {
    final repo = await _pump(tester, Role.storeOwner);
    expect(find.text('Chờ xác nhận (3)'), findsOneWidget);
    // Các bộ lọc nằm trên một dải cuộn ngang: kéo tới "Đang giao".
    await tester.dragUntilVisible(find.text('Đang giao (2)'), find.text('Chờ xác nhận (3)'), const Offset(-150, 0));
    expect(find.text('Đang giao (2)'), findsOneWidget);
    expect(find.byTooltip('Xuất Excel'), findsOneWidget);
    expect(find.text('ORD-261016-AAAAAA'), findsOneWidget);
    expect(find.textContaining('Nguyễn Văn A'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '0901');
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();
    expect(repo.calls.last, (null, '0901'));

    await tester.tap(find.text('Đang giao (2)'));
    await tester.pumpAndSettle();
    expect(repo.calls.last, ('DANG_GIAO', '0901'), reason: 'đổi bộ lọc giữ nguyên từ khoá');
    expect(tester.takeException(), isNull);
  });

  testWidgets('nhân viên không có nút xuất Excel; mở sẵn bộ lọc đang giao', (tester) async {
    final repo = await _pump(tester, Role.staff, initialFilter: 3);
    expect(find.byTooltip('Xuất Excel'), findsNothing);
    expect(repo.calls.first, ('DANG_GIAO', null));
    expect(tester.takeException(), isNull);
  });
}
