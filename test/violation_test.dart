import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/enums/app_enums.dart';
import 'package:flutter_skeleton/core/network/paged.dart';
import 'package:flutter_skeleton/features/auth/domain/entities/session.dart';
import 'package:flutter_skeleton/features/auth/presentation/session/session_cubit.dart';
import 'package:flutter_skeleton/features/notification/services/app_link.dart';
import 'package:flutter_skeleton/features/violation/report_product_button.dart';
import 'package:flutter_skeleton/features/violation/violation_reports.dart';
import 'package:flutter_skeleton/features/violation/violations_screen.dart';
import 'package:flutter_test/flutter_test.dart';

ViolationReport _report(int id, {ViolationStatus status = ViolationStatus.pending}) => ViolationRepositoryImpl.fromJson({
      'id': id,
      'productId': 10,
      'productName': 'Giày nhái $id',
      'storeId': 3,
      'storeName': 'Elsa Q1',
      'reporterName': 'k******1',
      'reason': 'FAKE',
      'note': 'Logo sai',
      'status': status.value,
      'pendingForProduct': 2,
    });

class _Violations implements ViolationRepository {
  final sent = <(int, ViolationReason, String?)>[];
  final handled = <(int, ViolationStatus, String?)>[];
  final filters = <ViolationStatus?>[];

  @override
  Future<ViolationReport> report(int productId, ViolationReason reason, {String? note}) async {
    sent.add((productId, reason, note));
    return _report(99);
  }

  @override
  Future<Paged<ViolationReport>> list({ViolationStatus? status, required int page, required int size}) async {
    filters.add(status);
    return Paged(items: [_report(1), _report(2)], page: 0, size: size, totalElements: 2, totalPages: 1);
  }

  @override
  Future<ViolationReport> handle(int id, ViolationStatus status, {String? note}) async {
    handled.add((id, status, note));
    return _report(id, status: status);
  }
}

class _Session implements SessionCubit {
  _Session(this.session);

  @override
  final Session? session;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  tearDown(getIt.reset);

  test('đọc báo cáo vi phạm, lý do lạ thành "khác", deep link cho ADMIN', () {
    final r = _report(1);
    expect((r.reason, r.isPending, r.pendingForProduct, r.storeName), (ViolationReason.fake, true, 2, 'Elsa Q1'));
    expect(ViolationReason.parse('NEW'), ViolationReason.other);
    expect(AppLink.parse('elsastore://violations'), isA<ViolationsLink>());
    expect(NotificationType.parse('PRODUCT_REPORTED'), NotificationType.productReported);
  });

  testWidgets('khách báo cáo sản phẩm: chọn lý do, ghi thêm, gửi', (tester) async {
    final repo = _Violations();
    getIt.registerSingleton<ViolationRepository>(repo);
    getIt.registerSingleton<SessionCubit>(_Session(const Session(userId: 7, role: Role.user, username: 'khach01')));
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(appBar: AppBar(actions: const [ReportProductButton(productId: 10, productName: 'Giày')])),
    ));

    await tester.tap(find.byTooltip('Thêm'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Báo cáo vi phạm'));
    await tester.pumpAndSettle();
    expect(find.text('Sản phẩm: Giày'), findsOneWidget);
    await tester.tap(find.text('Hàng giả, hàng nhái'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), '  Logo khác hàng thật  ');
    await tester.tap(find.text('Gửi báo cáo'));
    await tester.pumpAndSettle();

    expect(repo.sent, [(10, ViolationReason.fake, 'Logo khác hàng thật')]);
  });

  testWidgets('tài khoản cửa hàng không thấy nút báo cáo', (tester) async {
    getIt.registerSingleton<SessionCubit>(_Session(const Session(userId: 3, role: Role.staff, username: 'nv')));
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: ReportProductButton(productId: 10))));
    expect(find.byTooltip('Thêm'), findsNothing);
  });

  testWidgets('ADMIN chốt "đã xử lý" thì báo cáo rời danh sách chờ', (tester) async {
    final repo = _Violations();
    getIt.registerFactory<ViolationsCubit>(() => ViolationsCubit(repo));
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: ViolationsScreen()));
    await tester.pumpAndSettle();

    expect(repo.filters, [ViolationStatus.pending]);
    expect(find.text('Giày nhái 1'), findsOneWidget);
    expect(find.textContaining('2 báo cáo đang chờ'), findsNWidgets(2));
    // Phần tử 0 là chip lọc "Đã xử lý"; phần tử 1 là nút trong thẻ báo cáo đầu tiên.
    await tester.tap(find.text('Đã xử lý').at(1));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Đã ẩn sản phẩm');
    await tester.tap(find.text('Đánh dấu đã xử lý'));
    await tester.pumpAndSettle();

    expect(repo.handled, [(1, ViolationStatus.resolved, 'Đã ẩn sản phẩm')]);
    expect(find.text('Giày nhái 1'), findsNothing);
    expect(find.text('Giày nhái 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
