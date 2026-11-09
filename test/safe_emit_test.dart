import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_skeleton/core/bloc/safe_emit.dart';
import 'package:flutter_skeleton/core/constants/app_constants.dart';
import 'package:flutter_skeleton/core/network/app_exception.dart';
import 'package:flutter_skeleton/features/cart/data/models/cart_response.dart';
import 'package:flutter_skeleton/features/cart/domain/repositories/cart_repository.dart';
import 'package:flutter_skeleton/features/cart/domain/usecases/add_cart_item_use_case.dart';
import 'package:flutter_skeleton/features/cart/domain/usecases/delete_cart_item_use_case.dart';
import 'package:flutter_skeleton/features/cart/domain/usecases/get_cart_use_case.dart';
import 'package:flutter_skeleton/features/cart/domain/usecases/update_cart_item_quantity_use_case.dart';
import 'package:flutter_skeleton/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

/// Rời màn khi API còn chạy: cubit đã đóng, kết quả về muộn bị bỏ thay vì ném "Cannot emit new states after calling close".
class _SlowCart implements CartRepository {
  final pending = Completer<CartResponse?>();

  @override
  Future<CartResponse?> getCart(int userId) => pending.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Counter extends Cubit<int> with SafeEmit<int> {
  _Counter() : super(0);

  void bump() => emit(state + 1);
}

CartCubit _cart(CartRepository repo) => CartCubit(
      GetCartUseCase(repo),
      AddCartItemUseCase(repo),
      UpdateCartItemQuantityUseCase(repo),
      DeleteCartItemUseCase(repo),
      const FlutterSecureStorage(),
    );

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({AppConstants.userId: '7'}));

  test('giỏ hàng: đóng cubit khi đang tải, giỏ về muộn không làm app văng lỗi', () async {
    final repo = _SlowCart();
    final cubit = _cart(repo);
    final loading = cubit.load();
    await Future<void>.delayed(Duration.zero);
    await cubit.close();

    repo.pending.complete(CartResponse(cartId: 1, userId: 7));
    await expectLater(loading, completes);
    expect(cubit.isClosed, isTrue);
  });

  test('giỏ hàng: lỗi API về sau khi đóng cũng được bỏ qua', () async {
    final repo = _SlowCart();
    final cubit = _cart(repo);
    final loading = cubit.load();
    await Future<void>.delayed(Duration.zero);
    await cubit.close();

    repo.pending.completeError(const AppException('Mất kết nối', kind: AppErrorKind.network));
    await expectLater(loading, completes);
  });

  test('SafeEmit vẫn phát trạng thái bình thường khi cubit còn mở', () async {
    final counter = _Counter();
    final states = <int>[];
    final sub = counter.stream.listen(states.add);
    counter.bump();
    counter.bump();
    await Future<void>.delayed(Duration.zero);
    expect(states, [1, 2]);

    await sub.cancel();
    await counter.close();
    expect(counter.bump, returnsNormally);
    expect(counter.state, 2);
  });
}
