import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/network/api_response.dart';
import 'package:flutter_skeleton/features/orders/data/datasources/order_api.dart';
import 'package:flutter_skeleton/features/orders/presentation/widgets/reorder_to_cart.dart';
import 'package:flutter_test/flutter_test.dart';

/// "Thêm lại vào giỏ": giỏ khác cửa hàng thì hỏi xoá giỏ cũ, món bỏ qua được báo rõ.
class _Api implements OrderApi {
  _Api({this.otherStoreFirst = false, this.skipped = const [], this.added = 2});

  final bool otherStoreFirst;
  final List<String> skipped;
  final int added;
  final calls = <bool>[];

  @override
  Future<ApiResponse> reorder(int id, bool replace) async {
    calls.add(replace);
    if (otherStoreFirst && !replace) {
      final options = RequestOptions(path: '/orders/$id/reorder');
      throw DioException(
        requestOptions: options,
        response: Response(
          requestOptions: options,
          statusCode: 400,
          data: {'success': false, 'code': 1033, 'message': 'Cart has products from another store'},
        ),
        type: DioExceptionType.badResponse,
      );
    }
    return ApiResponse(success: true, code: 1000, data: {'added': added, 'skipped': skipped});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<_Api> _pump(WidgetTester tester, _Api api) async {
  getIt.registerFactory<ReorderToCart>(() => ReorderToCart(api));
  addTearDown(getIt.reset);
  await tester.binding.setSurfaceSize(const Size(340, 700));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(onPressed: () => addOrderToCart(context, 5), child: const Text('thêm lại')),
      ),
    ),
  ));
  await tester.tap(find.text('thêm lại'));
  await tester.pumpAndSettle();
  return api;
}

void main() {
  test('đọc kết quả', () {
    final r = ReorderResult.fromJson({'added': 1, 'skipped': ['Túi B (hết hàng hoặc ngừng bán)']});
    expect(r.added, 1);
    expect(r.skipped, ['Túi B (hết hàng hoặc ngừng bán)']);
  });

  testWidgets('giỏ có hàng cửa hàng khác: hỏi xoá giỏ, đồng ý thì gửi replace', (tester) async {
    final api = await _pump(tester, _Api(otherStoreFirst: true, skipped: ['Giày A (chỉ còn đủ 1)']));
    expect(find.text('Giỏ đang có hàng cửa hàng khác'), findsOneWidget);
    await tester.tap(find.text('Xoá giỏ và thêm'));
    await tester.pumpAndSettle();
    expect(api.calls, [false, true]);
    expect(find.text('Đã thêm 2 món vào giỏ'), findsOneWidget);
    expect(find.textContaining('• Giày A (chỉ còn đủ 1)'), findsOneWidget);
    await tester.tap(find.text('Để sau'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('không đồng ý xoá giỏ thì dừng', (tester) async {
    final api = await _pump(tester, _Api(otherStoreFirst: true));
    await tester.tap(find.text('Huỷ').last);
    await tester.pumpAndSettle();
    expect(api.calls, [false]);
  });

  testWidgets('không thêm được món nào thì báo lý do', (tester) async {
    await _pump(tester, _Api(added: 0, skipped: ['Giày A (hết hàng hoặc ngừng bán)']));
    expect(find.text('Không thêm được món nào: Giày A (hết hàng hoặc ngừng bán)'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });
}
