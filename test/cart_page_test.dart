import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_skeleton/core/constants/app_constants.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/text/checkout_strings.dart';
import 'package:flutter_skeleton/features/cart/data/models/cart_response.dart';
import 'package:flutter_skeleton/features/cart/domain/repositories/cart_repository.dart';
import 'package:flutter_skeleton/features/cart/domain/usecases/add_cart_item_use_case.dart';
import 'package:flutter_skeleton/features/cart/domain/usecases/delete_cart_item_use_case.dart';
import 'package:flutter_skeleton/features/cart/domain/usecases/get_cart_use_case.dart';
import 'package:flutter_skeleton/features/cart/domain/usecases/update_cart_item_quantity_use_case.dart';
import 'package:flutter_skeleton/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:flutter_skeleton/features/cart/presentation/screens/cart_screen.dart';
import 'package:flutter_test/flutter_test.dart';

class _EmptyCart implements CartRepository {
  final loadedFor = <int>[];

  @override
  Future<CartResponse?> getCart(int userId) async {
    loadedFor.add(userId);
    return CartResponse(cartId: 1, userId: userId);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  tearDown(getIt.reset);

  testWidgets('trang giỏ hàng mở từ thông báo: tự tải giỏ của tài khoản, có nút quay lại', (tester) async {
    FlutterSecureStorage.setMockInitialValues({AppConstants.userId: '7'});
    final repo = _EmptyCart();
    const storage = FlutterSecureStorage();
    getIt.registerFactory<CartCubit>(() => CartCubit(
          GetCartUseCase(repo),
          AddCartItemUseCase(repo),
          UpdateCartItemQuantityUseCase(repo),
          DeleteCartItemUseCase(repo),
          storage,
        ));

    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CartPageScreen())),
            child: const Text('Mở giỏ'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Mở giỏ'));
    await tester.pumpAndSettle();

    expect(repo.loadedFor, [7]);
    expect(find.text(CheckoutStrings.cartEmpty), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Mở giỏ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
