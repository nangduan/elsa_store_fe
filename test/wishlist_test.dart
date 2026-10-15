import 'dart:async';

import 'package:flutter_skeleton/core/enums/app_enums.dart';
import 'package:flutter_skeleton/core/network/app_exception.dart';
import 'package:flutter_skeleton/features/home/data/models/product_response.dart';
import 'package:flutter_skeleton/features/wishlist/wishlist.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepository implements WishlistRepository {
  Set<int> server = {10};
  bool fail = false;
  int idsCalls = 0;

  @override
  Future<List<ProductResponse>> products() async => [for (final id in server) ProductResponse(id: id)];

  @override
  Future<Set<int>> ids() async {
    idsCalls++;
    return {...server};
  }

  @override
  Future<Set<int>> add(int productId) async {
    if (fail) throw const AppException('Mất mạng');
    server = {...server, productId};
    return {...server};
  }

  @override
  Future<Set<int>> remove(int productId) async {
    if (fail) throw const AppException('Mất mạng');
    server = {...server}..remove(productId);
    return {...server};
  }
}

void main() {
  test('tải khi khách đăng nhập, xoá khi đăng xuất, tài khoản cửa hàng không có yêu thích', () async {
    final repo = _FakeRepository();
    final roles = StreamController<Role?>();
    final cubit = WishlistCubit.watching(repo, roles.stream, null);
    expect(cubit.enabled, isFalse);
    expect(repo.idsCalls, 0);

    roles.add(Role.user);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.enabled, isTrue);
    expect(cubit.state, {10});

    roles.add(null);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state, isEmpty);

    roles.add(Role.storeOwner);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.enabled, isFalse);
    expect(repo.idsCalls, 1);
    await cubit.close();
    await roles.close();
  });

  test('thả tim đổi ngay; lỗi thì trả lại như cũ', () async {
    final repo = _FakeRepository();
    final cubit = WishlistCubit.watching(repo, const Stream.empty(), Role.user);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.contains(10), isTrue);

    final states = <Set<int>>[];
    final sub = cubit.stream.listen(states.add);
    final added = await cubit.toggle(20);
    expect(added.isSuccess, isTrue);
    expect(states.first, {10, 20}, reason: 'đổi ngay trước khi BE trả lời');
    expect(cubit.state, {10, 20});

    repo.fail = true;
    final removed = await cubit.toggle(10);
    expect(removed.isSuccess, isFalse);
    expect(cubit.state, {10, 20}, reason: 'lỗi thì trả lại');
    await sub.cancel();
    await cubit.close();
  });
}
