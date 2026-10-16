import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/enums/app_enums.dart';
import 'package:flutter_skeleton/core/network/paged.dart';
import 'package:flutter_skeleton/features/member/domain/entities/member.dart';
import 'package:flutter_skeleton/features/member/domain/repositories/member_repository.dart';
import 'package:flutter_skeleton/features/member/domain/usecases/member_usecases.dart';
import 'package:flutter_skeleton/features/member/presentation/accounts_screen.dart';
import 'package:flutter_test/flutter_test.dart';

class _Members implements MemberRepository {
  final calls = <(Role?, String?)>[];

  @override
  Future<Paged<Member>> accounts({Role? role, String? keyword, required int page, required int size}) async {
    calls.add((role, keyword));
    return Paged(
      items: const [Member(id: 1, username: 'khach01', role: Role.user, fullName: 'Nguyễn Văn A')],
      page: 0,
      size: size,
      totalElements: 1,
      totalPages: 1,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  testWidgets('ADMIN tìm tài khoản: chờ ngừng gõ rồi tìm, giữ bộ lọc vai trò; xoá ô tìm thì bỏ từ khoá', (tester) async {
    final repo = _Members();
    getIt.registerFactory<AccountsCubit>(() => AccountsCubit(GetAccounts(repo), SetAccountEnabled(repo)));
    addTearDown(() async => getIt.reset());
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: AccountsScreen()));
    await tester.pumpAndSettle();
    expect(repo.calls.last, (null, ''));

    await tester.tap(find.widgetWithText(ChoiceChip, 'Khách hàng'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'nguyen');
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();
    expect(repo.calls.last, (Role.user, 'nguyen'));

    await tester.tap(find.byTooltip('Xoá'));
    await tester.pumpAndSettle();
    expect(repo.calls.last, (Role.user, ''));
    expect(find.text('Nguyễn Văn A'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
