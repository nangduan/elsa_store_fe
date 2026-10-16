import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/component/component.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/enums/app_enums.dart';
import 'package:flutter_skeleton/core/utils/image_file_picker.dart';
import 'package:flutter_skeleton/features/member/data/models/member_model.dart';
import 'package:flutter_skeleton/features/member/domain/entities/member.dart';
import 'package:flutter_skeleton/features/member/domain/repositories/member_repository.dart';
import 'package:flutter_skeleton/features/member/domain/usecases/member_usecases.dart';
import 'package:flutter_skeleton/features/profile/presentation/screens/profile_screen.dart';
import 'package:flutter_test/flutter_test.dart';

class _Members implements MemberRepository {
  PickedImage? last;
  bool removed = false;

  @override
  Future<Member> me() async => const Member(id: 7, username: 'khach01', role: Role.user);

  @override
  Future<Member> setAvatar(PickedImage? image) async {
    last = image;
    removed = image == null;
    return Member(id: 7, username: 'khach01', role: Role.user, avatarUrl: image == null ? null : '/uploads/avatars/a.png');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  test('đọc ảnh đại diện; hồ sơ cập nhật ngay sau khi đổi / gỡ', () async {
    expect(MemberModel.fromJson({'id': 1, 'username': 'a', 'avatarUrl': '/uploads/avatars/x.png'}).avatarUrl,
        '/uploads/avatars/x.png');
    final repo = _Members();
    getIt.registerFactory<SetMyAvatar>(() => SetMyAvatar(repo));
    addTearDown(() async => getIt.reset());
    final cubit = ProfileCubit(GetMyProfile(repo));
    await cubit.load();
    expect(cubit.state.data?.avatarUrl, isNull);
    await cubit.setAvatar(PickedImage(name: 'me.png', bytes: Uint8List(2)));
    expect(cubit.state.data?.avatarUrl, '/uploads/avatars/a.png');
    expect(repo.last?.name, 'me.png');
    await cubit.setAvatar(null);
    expect(repo.removed, isTrue);
    expect(cubit.state.data?.avatarUrl, isNull);
    await cubit.close();
  });

  testWidgets('AppAvatar: có ảnh thì cắt tròn, ảnh lỗi vẫn hiện chữ cái đầu', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: AppAvatar(name: 'Nguyễn Văn An', imageUrl: '/uploads/avatars/x.png', size: 48)),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(ClipOval), findsOneWidget);
    expect(find.text('NA'), findsOneWidget, reason: 'ảnh không tải được trong test → chữ cái đầu');
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppAvatar(name: 'Lan'))));
    expect(find.byType(ClipOval), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
