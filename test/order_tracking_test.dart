import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/enums/app_enums.dart';
import 'package:flutter_skeleton/features/auth/domain/entities/session.dart';
import 'package:flutter_skeleton/features/auth/presentation/session/session_cubit.dart';
import 'package:flutter_skeleton/features/orders/data/models/order_response.dart';
import 'package:flutter_skeleton/features/orders/domain/repositories/order_repository.dart';
import 'package:flutter_skeleton/features/orders/domain/usecases/order_usecases.dart';
import 'package:flutter_skeleton/features/orders/presentation/screens/order_detail_screen.dart';
import 'package:flutter_skeleton/features/orders/presentation/widgets/tracking_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mã vận đơn: cửa hàng nhập khi giao / sửa khi đang giao; khách thấy và sao chép được.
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

  Map<String, dynamic> json;
  final calls = <String>[];

  @override
  Future<OrderResponse> getOrder(int id) async => OrderResponse.fromJson(json);

  @override
  Future<OrderResponse> updateStatus(int id, String status, {String? reason, String? carrier, String? trackingCode}) async {
    calls.add('status:$status|$carrier|$trackingCode');
    json = {
      ...json,
      'status': status,
      'shippingCarrier': carrier,
      'trackingCode': trackingCode,
      'allowedNextStatuses': const ['HOAN_THANH', 'DA_HUY'],
    };
    return OrderResponse.fromJson(json);
  }

  @override
  Future<OrderResponse> updateTracking(int id, {String? carrier, String? trackingCode}) async {
    calls.add('tracking:$carrier|$trackingCode');
    json = {...json, 'shippingCarrier': carrier, 'trackingCode': trackingCode};
    return OrderResponse.fromJson(json);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Map<String, dynamic> _order(String status, {List<String> allowed = const [], String? carrier, String? code}) => {
      'id': 50,
      'code': 'ORD-261110-ABCDEF',
      'orderDate': '2026-11-10T09:00:00',
      'status': status,
      'paymentStatus': 'CHUA_THANH_TOAN',
      'paymentMethod': 'COD',
      'totalAmount': 500000,
      'discountAmount': 0,
      'finalAmount': 500000,
      'storeName': 'Elsa Q1',
      'receiverName': 'Nguyễn Văn A',
      'receiverPhone': '0901234567',
      'shippingAddress': '12 Lê Lợi, Q1',
      'allowedNextStatuses': allowed,
      'shippingCarrier': carrier,
      'trackingCode': code,
      'items': [
        {'productVariantId': 11, 'productId': 1, 'productName': 'Giày chạy bộ', 'quantity': 1, 'unitPrice': 500000, 'lineTotal': 500000},
      ],
    };

Future<_Orders> _pump(WidgetTester tester, Role role, Map<String, dynamic> order) async {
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
  return repo;
}

void main() {
  testWidgets('cửa hàng giao đơn: chọn đơn vị + nhập mã (viết hoa), khối Vận chuyển hiện mã', (tester) async {
    final repo = await _pump(tester, Role.staff, _order('DA_XAC_NHAN', allowed: const ['DANG_GIAO', 'HOAN_THANH', 'DA_HUY']));
    expect(find.byType(TrackingCard), findsNothing, reason: 'chưa giao thì chưa có khối vận chuyển');

    await tester.tap(find.text('Giao cho đơn vị vận chuyển'));
    await tester.pumpAndSettle();
    expect(find.byType(TrackingSheet), findsOneWidget);
    await tester.tap(find.text('Giao Hàng Nhanh'));
    await tester.enterText(find.byType(TextField), 'ghn 123');
    await tester.pump();
    await tester.tap(find.text('Bắt đầu giao'));
    await tester.pumpAndSettle();

    expect(repo.calls, ['status:DANG_GIAO|Giao Hàng Nhanh|GHN123'], reason: 'bỏ khoảng trắng, viết hoa');
    expect(find.byType(TrackingCard), findsOneWidget);
    expect(find.text('GHN123'), findsOneWidget);
    expect(find.text('Sửa'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('giao không cần mã; mã có dấu thì không bấm được', (tester) async {
    final repo = await _pump(tester, Role.staff, _order('DA_XAC_NHAN', allowed: const ['DANG_GIAO']));
    await tester.tap(find.text('Giao cho đơn vị vận chuyển'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'mãđơn');
    await tester.pump();
    expect(find.text('Chỉ gồm chữ không dấu, số và - _ . /'), findsOneWidget);
    final button = tester.widget<FilledButton>(find.ancestor(of: find.text('Bắt đầu giao'), matching: find.byWidgetPredicate((w) => w is FilledButton)));
    expect(button.onPressed, isNull);

    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    await tester.tap(find.text('Bắt đầu giao'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['status:DANG_GIAO|null|null']);
    expect(find.text('Cửa hàng chưa nhập mã vận đơn.'), findsOneWidget);
    expect(find.text('Nhập mã'), findsOneWidget);
  });

  testWidgets('cửa hàng sửa mã khi đang giao', (tester) async {
    final repo = await _pump(
      tester,
      Role.storeOwner,
      _order('DANG_GIAO', allowed: const ['HOAN_THANH', 'DA_HUY'], carrier: 'Viettel Post', code: 'VT1'),
    );
    await tester.tap(find.text('Sửa'));
    await tester.pumpAndSettle();
    expect(find.text('Sửa mã vận đơn'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'vt999');
    await tester.pump();
    await tester.tap(find.text('Lưu mã vận đơn'));
    await tester.pumpAndSettle();

    expect(repo.calls, ['tracking:Viettel Post|VT999']);
    expect(find.text('VT999'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('khách thấy đơn vị + mã, sao chép được, không có nút sửa', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String?;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

    await _pump(tester, Role.user, _order('DANG_GIAO', allowed: const ['HOAN_THANH'], carrier: 'GHN', code: 'GHN777'));
    expect(find.text('GHN'), findsOneWidget);
    expect(find.text('GHN777'), findsOneWidget);
    expect(find.text('Sửa'), findsNothing);

    await tester.tap(find.byTooltip('Sao chép mã vận đơn'));
    await tester.pump();
    expect(copied, 'GHN777');
    expect(find.text('Đã sao chép mã vận đơn'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('đơn hoàn thành vẫn giữ mã để khách tra lại; đơn tại quầy không có khối vận chuyển', (tester) async {
    await _pump(tester, Role.storeOwner, _order('HOAN_THANH', carrier: 'GHN', code: 'GHN1'));
    expect(find.text('GHN1'), findsOneWidget);
    expect(find.text('Sửa'), findsNothing, reason: 'hết đang giao thì không sửa nữa');
  });
}
