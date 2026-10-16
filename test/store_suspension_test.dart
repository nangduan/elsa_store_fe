import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/features/report/data/models/report_models.dart';
import 'package:flutter_skeleton/features/store/data/models/store_model.dart';
import 'package:flutter_skeleton/features/store/domain/entities/store.dart';
import 'package:flutter_skeleton/features/store/domain/repositories/store_repository.dart';
import 'package:flutter_skeleton/features/store/domain/usecases/store_usecases.dart';
import 'package:flutter_skeleton/features/store/presentation/store_approval_detail_screen.dart';
import 'package:flutter_test/flutter_test.dart';

class _Stores implements StoreRepository {
  String? reason;
  final calls = <String>[];

  Store _store() => StoreModel.fromJson({
        'id': 3,
        'name': 'Elsa Quận 1',
        'approvalStatus': 'APPROVED',
        'suspended': reason != null,
        'suspendReason': reason,
        'suspendedAt': reason == null ? null : '2026-10-16T09:00:00',
      });

  @override
  Future<Store> registration(int id) async => _store();

  @override
  Future<Store> suspend(int id, String reason) async {
    calls.add('suspend:$reason');
    this.reason = reason;
    return _store();
  }

  @override
  Future<Store> reinstate(int id) async {
    calls.add('reinstate');
    reason = null;
    return _store();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  tearDown(getIt.reset);

  test('đọc cờ đình chỉ của cửa hàng và lý do trên tổng quan', () {
    final s = StoreModel.fromJson({'id': 1, 'name': 'A', 'suspended': true, 'suspendReason': 'Hàng giả'});
    expect((s.suspended, s.suspendReason), (true, 'Hàng giả'));
    expect(StoreModel.fromJson({'id': 1, 'name': 'A'}).suspended, isFalse);
    expect(ReportModels.dashboard({'suspendReason': 'Hàng giả'}).suspendReason, 'Hàng giả');
  });

  testWidgets('ADMIN đình chỉ cửa hàng kèm lý do rồi mở lại', (tester) async {
    final repo = _Stores();
    getIt.registerFactory<StoreApprovalDetailCubit>(() => StoreApprovalDetailCubit(
          GetStoreRegistration(repo),
          ApproveStore(repo),
          RejectStore(repo),
          SetStoreSuspended(repo),
        ));
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: StoreApprovalDetailScreen(id: 3)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Đình chỉ cửa hàng'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  Bán hàng giả  ');
    // Nút gửi trong bottom sheet nằm trên cùng (phần tử cuối) so với nút ở thanh dưới của màn.
    await tester.tap(find.text('Đình chỉ cửa hàng').last);
    await tester.pumpAndSettle();

    expect(repo.calls, ['suspend:Bán hàng giả']);
    expect(find.textContaining('Đang bị đình chỉ'), findsOneWidget);
    expect(find.textContaining('Bán hàng giả'), findsOneWidget);

    await tester.tap(find.text('Mở lại cửa hàng'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mở lại'));
    await tester.pumpAndSettle();
    expect(repo.calls.last, 'reinstate');
    expect(find.textContaining('Đang bị đình chỉ'), findsNothing);
    expect(find.text('Đình chỉ cửa hàng'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
