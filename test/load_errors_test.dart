import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/network/paged.dart';
import 'package:flutter_skeleton/core/component/component.dart';
import 'package:flutter_skeleton/core/network/app_exception.dart';
import 'package:flutter_skeleton/core/text/state_strings.dart';
import 'package:flutter_skeleton/features/home/data/models/category_response.dart';
import 'package:flutter_skeleton/features/home/data/models/product_response.dart';
import 'package:flutter_skeleton/features/home/domain/repositories/home_repository.dart';
import 'package:flutter_skeleton/features/home/domain/usecases/get_categories_use_case.dart';
import 'package:flutter_skeleton/features/home/domain/usecases/get_products_use_case.dart';
import 'package:flutter_skeleton/features/home/presentation/cubit/home_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lỗi hệ thống / chưa có sản phẩm khi gọi API: component trạng thái kèm nút "Tải lại".
class _Repo implements HomeRepository {
  /// Gọi API nào sẽ lỗi (theo danh mục; `null` là "Tất cả"). Lấy danh mục lỗi khi [categoriesFail].
  final failing = <int?>{};
  bool categoriesFail = false;
  CategoryResponse? extraCategory;
  final productCalls = <int?>[];

  static const _down = AppException('Không kết nối được máy chủ', kind: AppErrorKind.server);

  @override
  Future<List<CategoryResponse>> getCategories() async {
    if (categoriesFail) throw _down;
    return [CategoryResponse(id: 1, name: 'Áo'), CategoryResponse(id: 7, name: 'Mũ'), ?extraCategory];
  }

  @override
  Future<List<ProductResponse>> getProducts({int? categoryId}) async {
    productCalls.add(categoryId);
    if (failing.contains(categoryId)) throw _down;
    return categoryId == 7 ? const [] : [ProductResponse(id: 1, name: 'Áo thun')];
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

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.binding.setSurfaceSize(const Size(400, 800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
}

void main() {
  group('component', () {
    testWidgets('chưa có sản phẩm nào: tiêu đề, mô tả và nút Tải lại gọi lại API', (tester) async {
      var retries = 0;
      await _pump(tester, AppNoProductsView(onRetry: () => retries++));

      expect(find.text(StateStrings.noProductsTitle), findsOneWidget);
      expect(find.text(StateStrings.noProductsMessage), findsOneWidget);
      await tester.tap(find.text(StateStrings.reload));
      expect(retries, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('không truyền onRetry thì không có nút', (tester) async {
      await _pump(tester, const AppNoProductsView());
      expect(find.text(StateStrings.reload), findsNothing);
    });

    testWidgets('AppEmptyView có cả onAdd và onRetry thì nút Thêm mới được ưu tiên', (tester) async {
      var added = 0;
      await _pump(tester, AppEmptyView(onAdd: () => added++, onRetry: () {}));
      expect(find.text(StateStrings.reload), findsNothing);
      await tester.tap(find.text(StateStrings.addNew));
      expect(added, 1);
    });

    testWidgets('lỗi hệ thống (máy chủ lỗi) hiện tiêu đề, lý do và nút Tải lại', (tester) async {
      var retries = 0;
      await _pump(
        tester,
        AppFailureView.fromError(
          const AppException('Máy chủ đang lỗi (500)', kind: AppErrorKind.server),
          onRetry: () => retries++,
        ),
      );
      expect(find.text(StateStrings.systemErrorTitle), findsOneWidget);
      expect(find.text('Máy chủ đang lỗi (500)'), findsOneWidget);
      await tester.tap(find.text(StateStrings.reload));
      expect(retries, 1);
    });

    testWidgets('lỗi gọn trong khối nhỏ có nút Tải lại, chữ dài không tràn', (tester) async {
      var retries = 0;
      await _pump(tester, AppInlineError(message: 'Không tải được đánh giá. ' * 4, onRetry: () => retries++));
      await tester.tap(find.text(StateStrings.reload));
      expect(retries, 1);
      expect(tester.takeException(), isNull);
    });
  });

  group('trang chủ', () {
    test('mở trang lỗi: cả trang lỗi, giữ lỗi để chọn component; Tải lại thành công thì xoá lỗi', () async {
      final repo = _Repo()..categoriesFail = true;
      final cubit = HomeCubit(GetCategoriesUseCase(repo), GetProductsUseCase(repo));
      await cubit.load();
      expect(cubit.state.status, HomeStatus.failure);
      expect(cubit.state.loadError?.kind, AppErrorKind.server);

      repo.categoriesFail = false;
      await cubit.retry();
      expect(cubit.state.status, HomeStatus.success);
      expect(cubit.state.loadError, isNull);
      expect(cubit.state.products, isNotEmpty);
    });

    test('đổi danh mục lỗi: chỉ khối sản phẩm báo lỗi, trang vẫn hiện; chọn lại thì xoá lỗi', () async {
      final repo = _Repo()..failing.add(1);
      final cubit = HomeCubit(GetCategoriesUseCase(repo), GetProductsUseCase(repo));
      await cubit.load();

      await cubit.selectedCategory(categoryId: 1);
      expect(cubit.state.status, HomeStatus.success, reason: 'không thay cả trang bằng màn lỗi');
      expect(cubit.state.productsError, isNotNull);
      expect(cubit.state.products, isEmpty);
      expect(cubit.state.categories, hasLength(2));

      repo.failing.clear();
      await cubit.selectedCategory(categoryId: 1);
      expect(cubit.state.productsError, isNull);
      expect(cubit.state.products, isNotEmpty);
    });

    test('làm mới tại chỗ: lấy cả danh mục mới, giữ chip đang chọn, không vòng tải toàn màn; lỗi chỉ ở khối sản phẩm', () async {
      final repo = _Repo();
      final cubit = HomeCubit(GetCategoriesUseCase(repo), GetProductsUseCase(repo));
      await cubit.load();
      await cubit.selectedCategory(categoryId: 1);
      final statuses = <HomeStatus>[];
      final sub = cubit.stream.listen((s) => statuses.add(s.status));

      repo.extraCategory = CategoryResponse(id: 9, name: 'Túi xách');
      await cubit.refresh();
      expect(cubit.state.categories.map((c) => c.name), contains('Túi xách'));
      expect(cubit.state.selectedCategoryId, 1);
      expect(repo.productCalls.last, 1);

      repo.failing.add(1);
      await cubit.refresh();
      expect(cubit.state.status, HomeStatus.success);
      expect(cubit.state.productsError?.kind, AppErrorKind.server);
      expect(statuses, isNot(contains(HomeStatus.loading)));
      await sub.cancel();
    });

    test('danh mục chưa có sản phẩm: thành công với danh sách rỗng (màn hiện "Chưa có sản phẩm nào")', () async {
      final repo = _Repo();
      final cubit = HomeCubit(GetCategoriesUseCase(repo), GetProductsUseCase(repo));
      await cubit.load();
      await cubit.selectedCategory(categoryId: 7);
      expect(cubit.state.status, HomeStatus.success);
      expect(cubit.state.productsError, isNull);
      expect(cubit.state.products, isEmpty);
    });
  });
}
