import 'package:flutter_skeleton/core/network/paged.dart';
import 'package:flutter_skeleton/features/admin/data/models/product_response.dart';
import 'package:flutter_skeleton/features/admin/domain/repositories/product_repository.dart';
import 'package:flutter_skeleton/features/admin/domain/usecases/create_product_use_case.dart';
import 'package:flutter_skeleton/features/admin/domain/usecases/delete_product_use_case.dart';
import 'package:flutter_skeleton/features/admin/domain/usecases/get_products_use_case.dart';
import 'package:flutter_skeleton/features/admin/domain/usecases/update_product_use_case.dart';
import 'package:flutter_skeleton/features/admin/presentation/cubit/product_cubit.dart';
import 'package:flutter_skeleton/features/customer/domain/entities/customer.dart';
import 'package:flutter_skeleton/features/customer/domain/repositories/customer_repository.dart';
import 'package:flutter_skeleton/features/customer/domain/usecases/customer_usecases.dart';
import 'package:flutter_skeleton/features/customer/presentation/customers_screen.dart';
import 'package:flutter_skeleton/features/home/data/models/category_response.dart' as home;
import 'package:flutter_skeleton/features/home/data/models/product_response.dart' as home;
import 'package:flutter_skeleton/features/home/domain/repositories/home_repository.dart';
import 'package:flutter_skeleton/features/home/domain/usecases/get_categories_use_case.dart' as home_uc;
import 'package:flutter_skeleton/features/home/domain/usecases/get_products_use_case.dart' as home_uc;
import 'package:flutter_skeleton/features/home/presentation/cubit/home_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

/// 45 sản phẩm, máy chủ trả trang 20: trang 0 và 1 đầy, trang 2 còn 5.
final _all = [for (var i = 1; i <= 45; i++) ProductResponse(id: i, name: i.isEven ? 'Áo $i' : 'Quần $i')];

Paged<T> _slice<T>(List<T> items, int page, int size) {
  final from = page * size;
  final to = (from + size).clamp(0, items.length);
  return Paged(
    items: from >= items.length ? <T>[] : items.sublist(from, to),
    page: page,
    size: size,
    totalElements: items.length,
    totalPages: (items.length / size).ceil(),
  );
}

/// Giả lập máy chủ: lọc theo từ khoá (chứa, không phân biệt hoa thường) rồi cắt trang. Ghi lại mọi lời gọi.
class _ServerProducts implements ProductRepository {
  final calls = <(String?, int)>[];

  @override
  Future<Paged<ProductResponse>> getProductsPage({String? keyword, required int page, required int size}) async {
    calls.add((keyword, page));
    final kw = keyword?.toLowerCase();
    final match = kw == null || kw.isEmpty ? _all : _all.where((p) => p.name!.toLowerCase().contains(kw)).toList();
    return _slice(match, page, size);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _ServerHome implements HomeRepository {
  final calls = <(int?, int)>[];

  @override
  Future<List<home.CategoryResponse>> getCategories() async => const [];

  @override
  Future<Paged<home.ProductResponse>> getProductsPage({int? categoryId, required int page, required int size}) async {
    calls.add((categoryId, page));
    return _slice([for (final p in _all) home.ProductResponse(id: p.id, name: p.name)], page, size);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _ServerCustomers implements CustomerRepository {
  final keywords = <String?>[];

  @override
  Future<Paged<Customer>> customersPage({String? keyword, required int page, required int size}) async {
    keywords.add(keyword);
    final list = [for (var i = 1; i <= 30; i++) Customer(id: i, fullName: 'Khách $i')];
    return _slice(list, page, size);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  group('quản lý sản phẩm', () {
    ProductCubit cubit(_ServerProducts repo) => ProductCubit(
          GetProductsUseCase(repo),
          CreateProductUseCase(repo),
          UpdateProductUseCase(repo),
          DeleteProductUseCase(repo),
        );

    test('tải từng trang 20, cuộn thì nối trang sau, hết trang thì dừng gọi', () async {
      final repo = _ServerProducts();
      final c = cubit(repo);
      await c.load();
      expect(c.state.products.length, 20);
      expect(c.state.total, 45);
      expect(c.state.hasMore, isTrue);

      await c.loadMore();
      await c.loadMore();
      expect(c.state.products.length, 45);
      expect(c.state.products.map((p) => p.id).toSet().length, 45, reason: 'không trùng, không sót');
      expect(c.state.hasMore, isFalse);

      await c.loadMore();
      expect(repo.calls.map((c) => c.$2), [0, 1, 2], reason: 'hết trang thì không gọi thêm');
      await c.close();
    });

    test('tìm kiếm chờ gõ xong rồi gửi từ khoá lên máy chủ, quay về trang đầu', () async {
      final repo = _ServerProducts();
      final c = cubit(repo);
      await c.load();
      await c.loadMore();

      c.search('á');
      c.search('áo');
      expect(repo.calls.length, 2, reason: 'chưa gọi khi đang gõ');
      await Future<void>.delayed(const Duration(milliseconds: 450));

      expect(repo.calls.last, ('áo', 0), reason: 'gọi một lần với từ khoá cuối, từ trang 0');
      expect(c.state.products.every((p) => p.name!.startsWith('Áo')), isTrue);
      expect(c.state.total, 22);
      await c.close();
    });
  });

  test('trang chủ: cuộn nối trang sản phẩm kế tiếp của danh mục đang chọn', () async {
    final repo = _ServerHome();
    final c = HomeCubit(home_uc.GetCategoriesUseCase(repo), home_uc.GetProductsUseCase(repo));
    await c.load();
    expect(c.state.products.length, 20);
    expect(c.state.hasMore, isTrue);

    await c.loadMore();
    await c.loadMore();
    await c.loadMore();
    expect(c.state.products.length, 45);
    expect(c.state.hasMore, isFalse);
    expect(repo.calls.map((c) => c.$2), [0, 1, 2]);
    await c.close();
  });

  test('khách hàng: tìm gửi từ khoá lên máy chủ, cuộn tải thêm', () async {
    final repo = _ServerCustomers();
    final c = CustomersCubit(GetCustomers(repo), DeleteCustomer(repo));
    await c.load();
    expect(c.state.items.length, 20);
    await c.loadMore();
    expect(c.state.items.length, 30);
    expect(c.state.hasMore, isFalse);

    await c.search('  0909 ');
    expect(repo.keywords.last, '0909');
    await c.close();
  });
}
