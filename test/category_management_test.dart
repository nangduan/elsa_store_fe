import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/features/admin/data/models/category_request.dart';
import 'package:flutter_skeleton/features/admin/data/models/category_response.dart';
import 'package:flutter_skeleton/features/admin/domain/repositories/category_repository.dart';
import 'package:flutter_skeleton/features/admin/domain/usecases/create_category_use_case.dart';
import 'package:flutter_skeleton/features/admin/domain/usecases/delete_category_use_case.dart';
import 'package:flutter_skeleton/features/admin/domain/usecases/get_categories_use_case.dart';
import 'package:flutter_skeleton/features/admin/domain/usecases/update_category_use_case.dart';
import 'package:flutter_skeleton/features/admin/presentation/screens/category_management_screen.dart';
import 'package:flutter_test/flutter_test.dart';

/// Quản lý danh mục 2 tầng: cây cha → con, tìm kiếm, thêm con vào đúng cha, chặn xoá không an toàn.
CategoryResponse _c(int id, String name, {int? parentId, String? parentName, int children = 0, int products = 0}) =>
    CategoryResponse(
      id: id,
      name: name,
      parentId: parentId,
      parentName: parentName,
      level: parentId == null ? 1 : 2,
      childCount: children,
      productCount: products,
    );

final _all = [
  _c(1, 'Áo sơ mi', children: 2),
  _c(2, 'Sơ mi dài tay', parentId: 1, parentName: 'Áo sơ mi', products: 3),
  _c(3, 'Sơ mi ngắn tay', parentId: 1, parentName: 'Áo sơ mi'),
  _c(4, 'Quần'),
];

class _Repo implements CategoryRepository {
  final created = <Map<String, dynamic>>[];
  final deleted = <int>[];

  @override
  Future<List<CategoryResponse>> getCategories() async => _all;

  @override
  Future<CategoryResponse?> createCategory(CategoryRequest request) async {
    created.add(request.toJson());
    return null;
  }

  @override
  Future<CategoryResponse?> updateCategory(int id, CategoryRequest request) async => null;

  @override
  Future<void> deleteCategory(int id) async => deleted.add(id);
}

Future<_Repo> _pump(WidgetTester tester) async {
  final repo = _Repo();
  getIt
    ..registerFactory(() => GetCategoriesUseCase(repo))
    ..registerFactory(() => CreateCategoryUseCase(repo))
    ..registerFactory(() => UpdateCategoryUseCase(repo))
    ..registerFactory(() => DeleteCategoryUseCase(repo));
  addTearDown(getIt.reset);
  await tester.binding.setSurfaceSize(const Size(340, 800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const MaterialApp(home: CategoryManagementScreen()));
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  test('gom thành cây và lọc theo tên', () {
    final groups = CategoryGroup.build(_all);
    expect(groups.map((g) => g.parent.name), ['Áo sơ mi', 'Quần']);
    expect(groups.first.children.map((c) => c.name), ['Sơ mi dài tay', 'Sơ mi ngắn tay']);
    final hit = CategoryGroup.filter(groups, 'ngắn');
    expect(hit.single.parent.name, 'Áo sơ mi');
    expect(hit.single.children.map((c) => c.name), ['Sơ mi ngắn tay']);
    expect(CategoryGroup.filter(groups, 'QUẦN').single.parent.name, 'Quần');
    expect(CategoryRequest(name: 'A').toJson(), {'name': 'A', 'parentId': null});
  });

  testWidgets('cây 2 tầng: mở danh mục cha thấy con; thêm con gửi đúng parentId; máy hẹp không tràn', (tester) async {
    final repo = await _pump(tester);
    expect(find.text('2 danh mục cha · 2 danh mục con'), findsOneWidget);
    expect(find.text('2 danh mục con · 0 sản phẩm'), findsOneWidget);
    await tester.tap(find.text('Áo sơ mi'));
    await tester.pumpAndSettle();
    expect(find.text('Sơ mi dài tay'), findsOneWidget);
    expect(find.text('3 sản phẩm'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Thêm danh mục con vào "Áo sơ mi"'));
    await tester.pumpAndSettle();
    expect(find.text('Thêm danh mục con'), findsOneWidget);
    await tester.enterText(find.descendant(of: find.byType(CategoryForm), matching: find.byType(TextField)), 'Sơ mi tay lỡ');
    await tester.pump();
    await tester.ensureVisible(find.text('Lưu'));
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(find.byType(CategoryForm), findsNothing);
    expect(repo.created, [
      {'name': 'Sơ mi tay lỡ', 'parentId': 1},
    ]);
  });

  testWidgets('tìm kiếm mở sẵn nhóm có danh mục con khớp', (tester) async {
    await _pump(tester);
    await tester.enterText(find.byType(TextField).first, 'ngắn');
    await tester.pumpAndSettle();
    expect(find.text('Sơ mi ngắn tay'), findsOneWidget);
    expect(find.text('Sơ mi dài tay'), findsNothing);
    expect(find.text('Quần'), findsNothing);
  });

  testWidgets('chặn xoá danh mục còn con hoặc còn sản phẩm ngay trên app', (tester) async {
    final repo = await _pump(tester);
    await tester.tap(find.byTooltip('Xoá Áo sơ mi'));
    await tester.pump();
    expect(find.textContaining('Hãy xoá hoặc chuyển 2 danh mục con'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));

    await tester.tap(find.byTooltip('Xoá Quần'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xoá').last);
    await tester.pumpAndSettle();
    expect(repo.deleted, [4]);
    await tester.pump(const Duration(seconds: 4));
  });
}
