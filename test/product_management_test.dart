import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/utils/text_search.dart';
import 'package:flutter_skeleton/core/network/paged.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/enums/app_enums.dart';
import 'package:flutter_skeleton/core/network/app_exception.dart';
import 'package:flutter_skeleton/core/text/state_strings.dart';
import 'package:flutter_skeleton/features/admin/data/models/category_request.dart';
import 'package:flutter_skeleton/features/admin/data/models/category_response.dart';
import 'package:flutter_skeleton/features/admin/data/models/product_request.dart';
import 'package:flutter_skeleton/features/admin/data/models/product_response.dart';
import 'package:flutter_skeleton/features/admin/domain/repositories/category_repository.dart';
import 'package:flutter_skeleton/features/admin/domain/repositories/product_repository.dart';
import 'package:flutter_skeleton/features/admin/domain/usecases/create_category_use_case.dart';
import 'package:flutter_skeleton/features/admin/domain/usecases/create_product_use_case.dart';
import 'package:flutter_skeleton/features/admin/domain/usecases/delete_category_use_case.dart';
import 'package:flutter_skeleton/features/admin/domain/usecases/delete_product_use_case.dart';
import 'package:flutter_skeleton/features/admin/domain/usecases/get_categories_use_case.dart';
import 'package:flutter_skeleton/features/admin/domain/usecases/get_products_use_case.dart';
import 'package:flutter_skeleton/features/admin/domain/usecases/update_category_use_case.dart';
import 'package:flutter_skeleton/features/admin/domain/usecases/update_product_use_case.dart';
import 'package:flutter_skeleton/features/admin/presentation/screens/product_management_screen.dart';
import 'package:flutter_skeleton/features/auth/domain/entities/session.dart';
import 'package:flutter_skeleton/features/auth/presentation/session/session_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

class _Signed implements SessionCubit {
  @override
  Session? get session => const Session(userId: 7, role: Role.staff, username: 'nv');

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Products implements ProductRepository {
  final updates = <(int, Map<String, dynamic>)>[];

  /// Số lần tải danh sách tiếp theo sẽ lỗi máy chủ.
  int failures = 0;
  int loads = 0;
  var list = [
    ProductResponse(id: 1, name: 'Giày chạy bộ Nike', categoryName: 'Giày', categoryId: 5, basePrice: 1000000, status: 1),
    ProductResponse(id: 2, name: 'Dép lê', categoryName: 'Dép', categoryId: 6, basePrice: 90000, status: 0),
    ProductResponse(id: 3, name: 'Tất cổ cao', categoryName: 'Phụ kiện', categoryId: 7, basePrice: 30000),
  ];

  @override
  Future<List<ProductResponse>> getProducts() async {
    loads++;
    if (failures > 0) {
      failures--;
      throw const AppException('Máy chủ đang lỗi (500)', kind: AppErrorKind.server);
    }
    return list;
  }

  /// Như máy chủ: lọc theo từ khoá (tên / danh mục / mô tả, không phân biệt dấu) rồi trả một trang.
  @override
  Future<Paged<ProductResponse>> getProductsPage({String? keyword, required int page, required int size}) async {
    final all = await getProducts();
    final items = keyword == null || keyword.trim().isEmpty
        ? all
        : all.where((p) => TextSearch.matches(keyword, [p.name, p.categoryName, p.description])).toList();
    return Paged(items: items, page: 0, size: size, totalElements: items.length, totalPages: 1);
  }

  @override
  Future<ProductResponse?> updateProduct(int id, ProductRequest request) async {
    updates.add((id, request.toJson()));
    return null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Categories implements CategoryRepository {
  @override
  Future<List<CategoryResponse>> getCategories() async => [
        CategoryResponse(id: 4, name: 'Thời trang'),
        CategoryResponse(id: 5, name: 'Giày', parentId: 4),
        CategoryResponse(id: 6, name: 'Dép', parentId: 4),
        CategoryResponse(id: 7, name: 'Phụ kiện', parentId: 4),
      ];

  @override
  Future<CategoryResponse?> createCategory(CategoryRequest request) => throw UnimplementedError();

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<_Products> _pump(WidgetTester tester, [_Products? given]) async {
  final products = given ?? _Products();
  final categories = _Categories();
  getIt
    ..registerSingleton(GetProductsUseCase(products))
    ..registerSingleton(CreateProductUseCase(products))
    ..registerSingleton(UpdateProductUseCase(products))
    ..registerSingleton(DeleteProductUseCase(products))
    ..registerSingleton(GetCategoriesUseCase(categories))
    ..registerSingleton(CreateCategoryUseCase(categories))
    ..registerSingleton(UpdateCategoryUseCase(categories))
    ..registerSingleton(DeleteCategoryUseCase(categories))
    ..registerSingleton<SessionCubit>(_Signed());
  addTearDown(() async => getIt.reset());
  await tester.binding.setSurfaceSize(const Size(400, 2400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const MaterialApp(home: ProductManagementScreen()));
  await tester.pumpAndSettle();
  return products;
}

void main() {
  testWidgets('ô tìm kiếm lọc không phân biệt dấu; sản phẩm ẩn có nhãn', (tester) async {
    await _pump(tester);
    expect(find.text('Giày chạy bộ Nike'), findsOneWidget);
    expect(find.text('ĐANG ẨN'), findsOneWidget, reason: 'chỉ "Dép lê" đang ẩn');
    expect(find.byTooltip('Ảnh sản phẩm'), findsNWidgets(3));

    await tester.enterText(find.byType(TextField), 'giay');
    await tester.pump(const Duration(milliseconds: 400)); // tìm trên máy chủ sau 350 ms
    await tester.pumpAndSettle();
    expect(find.text('Giày chạy bộ Nike'), findsOneWidget);
    expect(find.text('Dép lê'), findsNothing);

    await tester.enterText(find.byType(TextField), 'phu kien');
    await tester.pump(const Duration(milliseconds: 400)); // tìm trên máy chủ sau 350 ms
    await tester.pumpAndSettle();
    expect(find.text('Tất cổ cao'), findsOneWidget, reason: 'tìm theo danh mục');

    await tester.enterText(find.byType(TextField), 'khong co');
    await tester.pump(const Duration(milliseconds: 400)); // tìm trên máy chủ sau 350 ms
    await tester.pumpAndSettle();
    expect(find.text('Không có sản phẩm khớp "khong co"'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tải danh sách lỗi: hiện lỗi hệ thống thay vì "trống", bấm Tải lại thì gọi lại API', (tester) async {
    final products = await _pump(tester, _Products()..failures = 1);
    expect(find.text(StateStrings.systemErrorTitle), findsOneWidget);
    expect(find.text('Máy chủ đang lỗi (500)'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing, reason: 'lỗi tải đã hiện giữa màn, không báo thêm snackbar');

    await tester.tap(find.text(StateStrings.reload));
    await tester.pumpAndSettle();
    expect(products.loads, 2);
    expect(find.text('Giày chạy bộ Nike'), findsOneWidget);
    expect(find.text(StateStrings.systemErrorTitle), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chưa có sản phẩm nào: hiện component trống, Tải lại thấy sản phẩm vừa thêm ở máy khác', (tester) async {
    final products = await _pump(tester, _Products()..list = []);
    expect(find.text(StateStrings.noProductsTitle), findsOneWidget);

    products.list = [ProductResponse(id: 9, name: 'Áo mới', categoryName: 'Giày', categoryId: 5, basePrice: 1)];
    await tester.tap(find.text(StateStrings.reload));
    await tester.pumpAndSettle();
    expect(find.text('Áo mới'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sửa sản phẩm: công tắc Đang bán gửi status, giữ đúng danh mục', (tester) async {
    final products = await _pump(tester);
    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();
    expect(find.text('Khách tìm thấy và đặt mua được'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Đang ẩn: khách không thấy sản phẩm này'), findsOneWidget);
    await tester.tap(find.text('LƯU SẢN PHẨM'));
    await tester.pumpAndSettle();
    expect(products.updates.single.$1, 1);
    expect(products.updates.single.$2, containsPair('status', 0));
    expect(products.updates.single.$2, containsPair('categoryId', 5));
    expect(tester.takeException(), isNull);
  });
}
