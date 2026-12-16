import 'dart:async';

import 'package:flutter_skeleton/core/network/paged.dart';
import 'package:flutter_skeleton/features/home/data/models/category_response.dart';
import 'package:flutter_skeleton/features/home/data/models/product_response.dart';
import 'package:flutter_skeleton/features/home/domain/repositories/home_repository.dart';
import 'package:flutter_skeleton/features/home/domain/usecases/get_categories_use_case.dart';
import 'package:flutter_skeleton/features/home/domain/usecases/get_products_use_case.dart';
import 'package:flutter_skeleton/features/home/presentation/cubit/home_cubit.dart';
import 'package:flutter_skeleton/features/search/presentation/screens/search_screen.dart';
import 'package:flutter_test/flutter_test.dart';

/// Dữ liệu giống DB thật: 5 danh mục gốc, một danh mục con "Áo sơ mi" (chưa có sản phẩm).
final _categories = [
  CategoryResponse(id: 1, name: 'Áo'),
  CategoryResponse(id: 4, name: 'Giày'),
  CategoryResponse(id: 5, name: 'Quần'),
  CategoryResponse(id: 6, name: 'Túi Xách'),
  CategoryResponse(id: 7, name: 'Mũ'),
  CategoryResponse(id: 8, name: 'Áo sơ mi', parentId: 1, parentName: 'Áo'),
];

class _Repo implements HomeRepository {
  final productCalls = <int?>[];

  @override
  Future<List<CategoryResponse>> getCategories() async => _categories;

  @override
  Future<List<ProductResponse>> getProducts({int? categoryId}) async {
    productCalls.add(categoryId);
    return const [];
  }

  /// Bản phân trang: cả danh sách là một trang (đủ cho test).
  @override
  Future<Paged<ProductResponse>> getProductsPage({int? categoryId, required int page, required int size}) async {
    final items = await getProducts(categoryId: categoryId);
    return Paged(items: items, page: 0, size: size, totalElements: items.length, totalPages: 1);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Trả sản phẩm khi test gọi [finish], để giả lập chip bấm trước nhưng kết quả về sau.
class _SlowRepo extends _Repo {
  final pending = <int?, Completer<List<ProductResponse>>>{};

  @override
  Future<List<ProductResponse>> getProducts({int? categoryId}) {
    productCalls.add(categoryId);
    return (pending[categoryId] = Completer()).future;
  }

  void finish(int? categoryId, String name) => pending[categoryId]!.complete([ProductResponse(id: 1, name: name)]);
}

List<String?> _names(List<CategoryResponse> list) => list.map((c) => c.name).toList();

void main() {
  test('dải chip trang chủ hiện mọi danh mục gốc, không chỉ danh mục con', () async {
    final repo = _Repo();
    final cubit = HomeCubit(GetCategoriesUseCase(repo), GetProductsUseCase(repo));
    await cubit.load();

    expect(_names(cubit.state.categories), ['Áo', 'Giày', 'Quần', 'Túi Xách', 'Mũ']);

    await cubit.selectedCategory(categoryId: 4);
    expect(cubit.state.selectedCategoryId, 4);
    await cubit.selectedCategory();
    expect(cubit.state.selectedCategoryId, isNull, reason: 'chip "Tất cả" bỏ lọc');
    expect(repo.productCalls, [null, 4, null]);
  });

  test('đổi danh mục giữ nguyên trang (không vòng tải toàn màn); kết quả chip cũ về muộn bị bỏ', () async {
    final repo = _SlowRepo();
    final cubit = HomeCubit(GetCategoriesUseCase(repo), GetProductsUseCase(repo));
    final statuses = <HomeStatus>[];
    final sub = cubit.stream.listen((s) => statuses.add(s.status));

    final shoes = cubit.selectedCategory(categoryId: 4);
    expect(cubit.state.selectedCategoryId, 4, reason: 'chip đổi màu ngay, chưa chờ BE');
    final bags = cubit.selectedCategory(categoryId: 6);
    repo.finish(6, 'Túi');
    await bags;
    repo.finish(4, 'Giày');
    await shoes;
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.selectedCategoryId, 6);
    expect(cubit.state.products.map((p) => p.name), ['Túi']);
    expect(statuses, isNot(contains(HomeStatus.loading)));
    await sub.cancel();
  });

  test('tìm kiếm gợi ý mọi danh mục, danh mục con đứng sau danh mục gốc của nó', () async {
    final cubit = SearchCategoriesCubit(GetCategoriesUseCase(_Repo()));
    await cubit.load();

    expect(_names(cubit.state.data!), ['Áo', 'Áo sơ mi', 'Giày', 'Quần', 'Túi Xách', 'Mũ']);
  });

  test('chỉ có danh mục con lẻ (mất danh mục gốc) thì vẫn hiện, không để trống', () {
    final orphans = [CategoryResponse(id: 9, name: 'Dép', parentId: 99)];
    expect(_names(orphans.roots), ['Dép']);
    expect(_names(orphans.grouped), ['Dép']);
    expect(<CategoryResponse>[].roots, isEmpty);
  });
}
