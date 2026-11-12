import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/features/admin/data/product_import.dart';
import 'package:flutter_skeleton/features/admin/presentation/screens/product_import_screen.dart';
import 'package:flutter_test/flutter_test.dart';

/// Nhập sản phẩm từ Excel: chọn tệp → xem trước (hoặc lỗi theo dòng) → nhập.
class _Picker implements SpreadsheetPicker {
  @override
  Future<PickedSpreadsheet?> pick() async => PickedSpreadsheet(name: 'giay.xlsx', bytes: Uint8List.fromList([1, 2, 3]));
}

class _Imports implements ProductImportRepository {
  _Imports(this.preview);

  final ProductImportResult preview;
  final calls = <String>[];

  @override
  Future<List<int>> template() async => [1];

  @override
  Future<ProductImportResult> upload({required List<int> bytes, required String fileName, required bool dryRun}) async {
    calls.add('$fileName dryRun=$dryRun');
    if (dryRun) return preview;
    return ProductImportResult.fromJson({
      'applied': true,
      'rows': 3,
      'productsCreated': 2,
      'productsExtended': 0,
      'variantsCreated': 3,
      'stockTracked': 2,
      'errors': [],
    });
  }
}

bool? _closedWith;

Future<_Imports> _pump(WidgetTester tester, ProductImportResult preview) async {
  _closedWith = null;
  final repo = _Imports(preview);
  getIt
    ..registerSingleton<ProductImportRepository>(repo)
    ..registerSingleton<SpreadsheetPicker>(_Picker());
  addTearDown(getIt.reset);
  await tester.binding.setSurfaceSize(const Size(340, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    home: Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () async => _closedWith =
              await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => const ProductImportScreen())),
          child: const Text('Mở nhập'),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('Mở nhập'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Chọn tệp Excel'));
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  test('đọc kết quả nhập', () {
    final r = ProductImportResult.fromJson({
      'applied': false,
      'rows': 4,
      'productsCreated': 1,
      'errors': [
        {'row': 3, 'message': 'không có danh mục "Dép"'},
      ],
    });
    expect((r.applied, r.ok, r.rows, r.productsCreated), (false, false, 4, 1));
    expect(r.errors, [(3, 'không có danh mục "Dép"')]);
  });

  testWidgets('tệp hợp lệ: xem trước số lượng rồi nhập vào cửa hàng', (tester) async {
    final repo = await _pump(
      tester,
      ProductImportResult.fromJson({
        'applied': false,
        'rows': 3,
        'productsCreated': 2,
        'productsExtended': 1,
        'variantsCreated': 4,
        'stockTracked': 2,
        'errors': [],
      }),
    );
    expect(repo.calls, ['giay.xlsx dryRun=true']);
    expect(find.text('Đã chọn: giay.xlsx'), findsOneWidget);
    expect(find.textContaining('Tạo 2 sản phẩm mới'), findsOneWidget);
    expect(find.textContaining('Thêm phân loại cho 1 sản phẩm đã có'), findsOneWidget);
    expect(find.textContaining('theo dõi kho cho 2 phân loại'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Nhập vào cửa hàng'));
    await tester.pumpAndSettle();
    expect(repo.calls.last, 'giay.xlsx dryRun=false');
    expect(_closedWith, isTrue, reason: 'nhập xong đóng màn, báo màn quản lý tải lại');
    expect(find.text('Mở nhập'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('tệp có lỗi: liệt kê theo dòng, không có nút nhập', (tester) async {
    await _pump(
      tester,
      ProductImportResult.fromJson({
        'applied': false,
        'rows': 3,
        'errors': [
          {'row': 2, 'message': 'thiếu tên sản phẩm'},
          {'row': 4, 'message': 'giá gốc "abc" không phải số; SKU RUN-40 đã có trong cửa hàng rồi nên không thể nhập thêm'},
        ],
      }),
    );
    expect(find.textContaining('Có 2 dòng cần sửa'), findsOneWidget);
    expect(find.text('Dòng 2'), findsOneWidget);
    expect(find.text('Dòng 4'), findsOneWidget);
    expect(find.text('thiếu tên sản phẩm'), findsOneWidget);
    expect(find.text('Nhập vào cửa hàng'), findsNothing);
    expect(find.text('Chọn tệp khác'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
