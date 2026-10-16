import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/enums/app_enums.dart';
import 'package:flutter_skeleton/features/auth/domain/entities/session.dart';
import 'package:flutter_skeleton/features/auth/presentation/session/session_cubit.dart';
import 'package:flutter_skeleton/features/notification/services/background_delivery.dart';
import 'package:flutter_skeleton/features/settings/presentation/screens/settings_screen.dart';
import 'package:flutter_test/flutter_test.dart';

class _Session implements SessionCubit {
  _Session(this.session);

  @override
  final Session? session;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// Máy thử không có kênh thông báo nền: ô "Nhận thông báo khi tắt app" ẩn đi.
class _NoBackground implements BackgroundDelivery {
  @override
  bool get supported => false;

  @override
  Future<BackgroundDeliveryStatus?> status() async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  tearDown(getIt.reset);

  testWidgets('khách thấy "Xoá tài khoản" ở Cài đặt, nhân viên cửa hàng thì không', (tester) async {
    getIt.registerSingleton<BackgroundDelivery>(_NoBackground());
    getIt.registerSingleton<SessionCubit>(_Session(const Session(userId: 7, role: Role.user, username: 'khach01')));
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
    expect(find.text('Xoá tài khoản'), findsOneWidget);

    await getIt.reset();
    getIt.registerSingleton<BackgroundDelivery>(_NoBackground());
    getIt.registerSingleton<SessionCubit>(_Session(const Session(userId: 3, role: Role.staff, username: 'nv')));
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen(key: ValueKey('staff'))));
    expect(find.text('Xoá tài khoản'), findsNothing);
  });

  testWidgets('form xoá tài khoản: chỉ bấm được khi đã nhập mật khẩu, trả mật khẩu', (tester) async {
    String? result;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => result = await showModalBottomSheet<String>(
              context: context,
              builder: (_) => const Padding(padding: EdgeInsets.all(16), child: DeleteAccountForm()),
            ),
            child: const Text('Mở'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Mở'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xoá vĩnh viễn tài khoản'));
    await tester.pump();
    expect(find.text('Xoá vĩnh viễn tài khoản'), findsOneWidget, reason: 'chưa nhập mật khẩu thì không đóng');

    await tester.enterText(find.byType(TextField), '123456');
    await tester.pump();
    await tester.tap(find.text('Xoá vĩnh viễn tài khoản'));
    await tester.pumpAndSettle();
    expect(result, '123456');
  });
}
