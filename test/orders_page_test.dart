import 'package:flutter_skeleton/core/bloc/load_state.dart';
import 'package:flutter_skeleton/core/network/app_exception.dart';
import 'package:flutter_skeleton/core/network/paged.dart';
import 'package:flutter_skeleton/features/orders/data/models/order_response.dart';
import 'package:flutter_skeleton/features/orders/domain/repositories/order_repository.dart';
import 'package:flutter_skeleton/features/orders/presentation/cubit/order_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeOrders implements OrderRepository {
  final calls = <(String?, String?, int)>[];
  bool fail = false;

  @override
  Future<Paged<OrderResponse>> page({String? status, String? keyword, required int page, required int size}) async {
    calls.add((status, keyword, page));
    if (fail) throw const AppException('Mất mạng');
    return Paged(
      items: [OrderResponse(id: page * 10 + 1, statusName: status)],
      page: page,
      size: size,
      totalElements: 30,
      totalPages: 3,
    );
  }

  @override
  Future<Map<String, int>> counts() async => {'ALL': 30, 'DANG_GIAO': 4};

  // Các API còn lại không dùng tới trong test này.
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  test('lọc trạng thái và từ khoá gửi lên BE, cuộn tải trang sau', () async {
    final repo = _FakeOrders();
    final cubit = OrdersCubit(repo);

    await cubit.filter(status: () => 'DANG_GIAO', keyword: '  0901  ');
    expect(repo.calls.last, ('DANG_GIAO', '0901', 0));
    expect(cubit.state.items.single.id, 1);

    await cubit.loadMore();
    expect(repo.calls.last, ('DANG_GIAO', '0901', 1));
    expect(cubit.state.items.map((o) => o.id), [1, 11]);

    await cubit.filter(status: () => null, keyword: '   ');
    expect(repo.calls.last, (null, null, 0), reason: 'bỏ lọc trạng thái, từ khoá trống thì không gửi');
    expect(cubit.state.items.length, 1, reason: 'đổi bộ lọc là tải lại từ trang đầu');
  });

  test('tải lại ngầm không làm mất danh sách khi lỗi mạng', () async {
    final repo = _FakeOrders();
    final cubit = OrdersCubit(repo);
    await cubit.load();
    await cubit.loadMore();
    repo.fail = true;
    await cubit.refresh();
    expect(cubit.state.items.length, 2);
    expect(cubit.state.status, ViewStatus.success);

    repo.fail = false;
    await cubit.refresh();
    expect(cubit.state.items.length, 1, reason: 'tải lại thành công thì về trang đầu mới nhất');
  });

  test('đếm đơn theo trạng thái', () async {
    final counts = OrderCountsCubit(_FakeOrders());
    await counts.load();
    expect(counts.state.data, {'ALL': 30, 'DANG_GIAO': 4});
  });
}
