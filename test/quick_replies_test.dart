import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/features/chat/presentation/quick_replies_screen.dart';
import 'package:flutter_skeleton/features/chat/quick_replies.dart';
import 'package:flutter_test/flutter_test.dart';

class _Replies implements QuickReplyRepository {
  final items = <QuickReply>[const QuickReply(id: 1, title: 'Chào khách', content: 'Dạ Elsa chào bạn ạ')];
  var _next = 2;

  @override
  Future<List<QuickReply>> list() async => List.of(items);

  @override
  Future<QuickReply> save({int? id, required String title, required String content}) async {
    final saved = QuickReply(id: id ?? _next++, title: title, content: content);
    items.removeWhere((r) => r.id == saved.id);
    items.add(saved);
    return saved;
  }

  @override
  Future<void> delete(int id) async => items.removeWhere((r) => r.id == id);
}

void main() {
  tearDown(getIt.reset);

  testWidgets('quản lý câu trả lời nhanh: thêm, sửa, xoá', (tester) async {
    final repo = _Replies();
    getIt.registerFactory<QuickRepliesCubit>(() => QuickRepliesCubit(repo));
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: QuickRepliesScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Chào khách'), findsOneWidget);

    await tester.tap(find.text('Thêm câu trả lời nhanh').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Phí giao');
    await tester.enterText(find.byType(TextField).at(1), 'Phí giao 30.000đ, miễn phí từ 500.000đ');
    await tester.pump();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(find.text('Phí giao'), findsOneWidget);

    await tester.tap(find.byTooltip('Xoá Chào khách'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xoá').last);
    await tester.pumpAndSettle();
    expect(find.text('Chào khách'), findsNothing);
    expect(repo.items.map((r) => r.title), ['Phí giao']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bảng chọn trong ô soạn tin trả nội dung mẫu được chạm', (tester) async {
    getIt.registerSingleton<QuickReplyRepository>(_Replies());
    String? picked;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => picked = await QuickReplyPicker.show(context),
            child: const Text('Mở'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Mở'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chào khách'));
    await tester.pumpAndSettle();
    expect(picked, 'Dạ Elsa chào bạn ạ');
  });
}
