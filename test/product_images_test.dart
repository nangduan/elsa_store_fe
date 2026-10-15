import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/features/product_images/data/image_file_picker.dart';
import 'package:flutter_skeleton/features/product_images/domain/product_image.dart';
import 'package:flutter_skeleton/features/product_images/presentation/product_images_cubit.dart';
import 'package:flutter_skeleton/features/product_images/presentation/product_images_screen.dart';
import 'package:flutter_test/flutter_test.dart';

/// Bộ ảnh giả lập đúng quy tắc BE: ảnh đầu tiên thành đại diện khi chưa có, gỡ ảnh đại diện thì ảnh đầu thay vào.
class _Images implements ProductImageRepository {
  _Images(int count) {
    for (var i = 0; i < count; i++) {
      _add('/uploads/products/$i.png');
    }
  }

  final _list = <ProductImage>[];
  final uploaded = <String>[];
  var _nextId = 1;

  void _add(String url) {
    _list.add(ProductImage(id: _nextId++, url: url, cover: _list.isEmpty));
  }

  @override
  Future<List<ProductImage>> images(int productId) async => List.of(_list);

  @override
  Future<List<ProductImage>> upload(int productId, List<PickedImage> files) async {
    for (final file in files) {
      uploaded.add(file.name);
      _add('/uploads/products/${file.name}');
    }
    return images(productId);
  }

  @override
  Future<List<ProductImage>> setCover(int productId, int imageId) async {
    for (var i = 0; i < _list.length; i++) {
      final image = _list[i];
      _list[i] = ProductImage(id: image.id, url: image.url, cover: image.id == imageId);
    }
    return images(productId);
  }

  @override
  Future<List<ProductImage>> delete(int productId, int imageId) async {
    final removed = _list.firstWhere((i) => i.id == imageId);
    _list.remove(removed);
    if (removed.cover && _list.isNotEmpty) {
      _list[0] = ProductImage(id: _list[0].id, url: _list[0].url, cover: true);
    }
    return images(productId);
  }

  @override
  Future<String> uploadVariantImage(int variantId, PickedImage file) => throw UnimplementedError();
}

class _Picker implements ImageFilePicker {
  _Picker(this.files);

  final List<PickedImage> files;

  @override
  Future<List<PickedImage>> pick({bool multiple = true}) async => files;
}

PickedImage _file(String name, int size) => PickedImage(name: name, bytes: Uint8List(size));

Future<_Images> _pump(WidgetTester tester, int count, {List<PickedImage> picked = const []}) async {
  final repo = _Images(count);
  getIt.registerFactory<ProductImagesCubit>(() => ProductImagesCubit(repo));
  getIt.registerSingleton<ImageFilePicker>(_Picker(picked));
  addTearDown(() async => getIt.reset());
  await tester.binding.setSurfaceSize(const Size(400, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const MaterialApp(home: ProductImagesScreen(productId: 10, productName: 'Giày chạy bộ')));
  await tester.pumpAndSettle();
  return repo;
}

bool _isCover(WidgetTester tester, int id) => find
    .descendant(of: find.byKey(ValueKey('product-image-$id')), matching: find.text('Ảnh đại diện'))
    .evaluate()
    .isNotEmpty;

void main() {
  testWidgets('đổi ảnh đại diện, gỡ ảnh đại diện thì ảnh đầu thay vào', (tester) async {
    await _pump(tester, 3);
    expect(find.text('3/10 ảnh'), findsOneWidget);
    expect(_isCover(tester, 1), isTrue);

    await tester.tap(find.byKey(const ValueKey('product-image-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đặt làm ảnh đại diện'));
    await tester.pumpAndSettle();
    expect(_isCover(tester, 2), isTrue);
    expect(_isCover(tester, 1), isFalse);
    expect(find.text('Đã đổi ảnh đại diện'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('product-image-2')));
    await tester.pumpAndSettle();
    expect(find.text('Đặt làm ảnh đại diện'), findsNothing, reason: 'đã là ảnh đại diện');
    await tester.tap(find.text('Gỡ ảnh'));
    await tester.pumpAndSettle();
    expect(find.textContaining('ảnh còn lại đầu tiên sẽ thay vào'), findsOneWidget);
    await tester.tap(find.text('Gỡ ảnh')); // nút xác nhận trong hộp thoại (sheet đã đóng)
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('product-image-2')), findsNothing);
    expect(_isCover(tester, 1), isTrue);
    expect(find.text('2/10 ảnh'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('thêm ảnh: bỏ ảnh quá 5MB và phần vượt 10 ảnh, báo cho người dùng', (tester) async {
    final repo = await _pump(tester, 8, picked: [
      _file('a.png', 1000),
      _file('to.png', maxImageBytes + 1),
      _file('b.png', 1000),
      _file('c.png', 1000),
    ]);
    await tester.tap(find.text('Thêm ảnh'));
    await tester.pumpAndSettle();
    expect(repo.uploaded, ['a.png', 'b.png']);
    expect(find.textContaining('bỏ qua 1 ảnh lớn hơn 5MB, 1 ảnh vượt quá 10 ảnh'), findsOneWidget);
    expect(find.text('10/10 ảnh'), findsOneWidget);
    expect(find.text('Đã đủ 10 ảnh'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chưa có ảnh: gợi ý thêm ảnh; ảnh đầu tiên thành ảnh đại diện', (tester) async {
    final repo = await _pump(tester, 0, picked: [_file('dau.png', 10)]);
    expect(find.text('Chưa có ảnh. Sản phẩm có ảnh dễ bán hơn.'), findsOneWidget);
    await tester.tap(find.text('Thêm ảnh'));
    await tester.pumpAndSettle();
    expect(repo.uploaded, ['dau.png']);
    expect(find.text('Đã thêm 1 ảnh'), findsOneWidget);
    expect(_isCover(tester, 1), isTrue);
    expect(tester.takeException(), isNull);
  });
}
