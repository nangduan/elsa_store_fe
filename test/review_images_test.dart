import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/component/component.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/utils/image_file_picker.dart';
import 'package:flutter_skeleton/features/review/domain/review.dart';
import 'package:flutter_skeleton/features/review/presentation/widgets/review_form_sheet.dart';
import 'package:flutter_skeleton/features/review/presentation/widgets/review_tile.dart';
import 'package:flutter_test/flutter_test.dart';

class _Picker implements ImageFilePicker {
  _Picker(this.files);

  final List<PickedImage> files;

  @override
  Future<List<PickedImage>> pick({bool multiple = true}) async => files;
}

PickedImage _file(String name, int size) => PickedImage(name: name, bytes: Uint8List(size));

void main() {
  testWidgets('form: giữ / bỏ ảnh cũ, thêm ảnh mới tối đa 5, bỏ ảnh quá 5MB', (tester) async {
    getIt.registerSingleton<ImageFilePicker>(
      _Picker([_file('a.png', 10), _file('to.png', maxImageBytes + 1), _file('b.png', 10), _file('c.png', 10)]),
    );
    addTearDown(() async => getIt.reset());
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    ReviewDraft? draft;
    const existing = Review(
      id: 1,
      productId: 10,
      rating: 4,
      comment: 'Ổn',
      images: ['/uploads/reviews/old1.png', '/uploads/reviews/old2.png'],
    );
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async => draft = await ReviewFormSheet.show(context, existing: existing, rewardCoins: 200),
              child: const Text('mở'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();
    expect(find.text('Ảnh thực tế (2/5)'), findsOneWidget);
    expect(find.textContaining('+200 xu'), findsOneWidget, reason: 'mời đánh giá kèm ảnh để nhận xu');

    await tester.tap(find.bySemanticsLabel('Bỏ ảnh').first);
    await tester.pumpAndSettle();
    expect(find.text('Ảnh thực tế (1/5)'), findsOneWidget);

    await tester.tap(find.byTooltip('Thêm ảnh'));
    await tester.pumpAndSettle();
    expect(find.text('Ảnh thực tế (4/5)'), findsOneWidget);
    expect(find.textContaining('Bỏ qua 1 ảnh'), findsOneWidget);

    await tester.tap(find.text('Lưu đánh giá'));
    await tester.pumpAndSettle();
    expect(draft!.rating, 4);
    expect(draft!.removed, ['/uploads/reviews/old1.png']);
    expect(draft!.added.map((i) => i.name), ['a.png', 'b.png', 'c.png']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('thẻ đánh giá hiện ảnh; chạm để xem lớn, vuốt sang ảnh sau', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: ReviewTile(
          review: Review(
            id: 1,
            productId: 10,
            rating: 5,
            comment: 'Đẹp',
            images: ['/uploads/reviews/1.png', '/uploads/reviews/2.png'],
          ),
        ),
      ),
    ));
    expect(find.bySemanticsLabel('Ảnh đánh giá 2'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Ảnh đánh giá 1'));
    await tester.pumpAndSettle();
    expect(find.byType(ImageViewer), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('2/2'), findsOneWidget);
    await tester.tap(find.byTooltip('Đóng'));
    await tester.pumpAndSettle();
    expect(find.byType(ImageViewer), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
