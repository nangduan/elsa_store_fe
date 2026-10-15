import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/utils/image_file_picker.dart';
import 'package:flutter_skeleton/features/store/domain/entities/store.dart';
import 'package:flutter_skeleton/features/store/domain/repositories/store_repository.dart';
import 'package:flutter_skeleton/features/store/domain/usecases/store_usecases.dart';
import 'package:flutter_skeleton/features/store/presentation/widgets/store_logo_card.dart';
import 'package:flutter_test/flutter_test.dart';

class _Stores implements StoreRepository {
  final calls = <String>[];

  @override
  Future<Store> updateImage(PickedImage image) async {
    calls.add('upload ${image.name}');
    return const Store(id: 3, name: 'Elsa', imageUrl: '/uploads/stores/new.png');
  }

  @override
  Future<Store> removeImage() async {
    calls.add('remove');
    return const Store(id: 3, name: 'Elsa');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Picker implements ImageFilePicker {
  _Picker(this.files);

  final List<PickedImage> files;

  @override
  Future<List<PickedImage>> pick({bool multiple = true}) async => files;
}

Future<(_Stores, List<Store>)> _pump(
  WidgetTester tester,
  Store store, {
  bool canEdit = true,
  List<PickedImage> picked = const [],
}) async {
  final repo = _Stores();
  final saved = <Store>[];
  getIt
    ..registerSingleton(UpdateStoreImage(repo))
    ..registerSingleton<ImageFilePicker>(_Picker(picked));
  addTearDown(() async => getIt.reset());
  await tester.binding.setSurfaceSize(const Size(360, 600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: StoreLogoCard(store: store, canEdit: canEdit, onSaved: (s) async => saved.add(s)),
    ),
  ));
  return (repo, saved);
}

void main() {
  testWidgets('chưa có ảnh: chọn ảnh rồi lưu vào phiên', (tester) async {
    final (repo, saved) = await _pump(
      tester,
      const Store(id: 3, name: 'Elsa'),
      picked: [PickedImage(name: 'logo.png', bytes: Uint8List(10))],
    );
    expect(find.textContaining('Chưa có ảnh'), findsOneWidget);
    expect(find.text('Gỡ ảnh'), findsNothing);
    await tester.tap(find.text('Chọn ảnh'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['upload logo.png']);
    expect(saved.single.imageUrl, '/uploads/stores/new.png');
    expect(find.text('Đã đổi ảnh cửa hàng'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('có ảnh: gỡ sau khi xác nhận; ảnh quá 5MB bị chặn', (tester) async {
    final (repo, saved) = await _pump(
      tester,
      const Store(id: 3, name: 'Elsa', imageUrl: '/uploads/stores/old.png'),
      picked: [PickedImage(name: 'to.png', bytes: Uint8List(maxImageBytes + 1))],
    );
    await tester.tap(find.text('Đổi ảnh'));
    await tester.pumpAndSettle();
    expect(find.text('Ảnh lớn hơn 5MB'), findsOneWidget);
    expect(repo.calls, isEmpty);

    await tester.tap(find.text('Gỡ ảnh'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gỡ ảnh').last);
    await tester.pumpAndSettle();
    expect(repo.calls, ['remove']);
    expect(saved.single.imageUrl, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('nhân viên chỉ xem, không có nút', (tester) async {
    await _pump(tester, const Store(id: 3, name: 'Elsa', imageUrl: '/uploads/stores/old.png'), canEdit: false);
    expect(find.text('Đổi ảnh'), findsNothing);
    expect(find.text('Gỡ ảnh'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
