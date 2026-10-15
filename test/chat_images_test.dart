import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/component/component.dart';
import 'package:flutter_skeleton/features/chat/presentation/chat/message_bubble.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, Widget bubble) async {
  await tester.binding.setSurfaceSize(const Size(400, 800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: bubble))));
}

void main() {
  testWidgets('tin chỉ có ảnh: không có bong bóng chữ; chạm ảnh mở trình xem', (tester) async {
    await _pump(tester, const MessageBubble(content: '', mine: false, images: ['/uploads/chat/a.png', '/uploads/chat/b.png']));
    expect(find.byType(SelectableText), findsNothing);
    expect(find.bySemanticsLabel('Ảnh 2'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Ảnh 2'));
    await tester.pumpAndSettle();
    expect(find.byType(ImageViewer), findsOneWidget);
    expect(find.text('2/2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tin đang gửi có ảnh xem trước và chú thích', (tester) async {
    await _pump(tester, MessageBubble(content: 'Màu này', mine: true, pending: true, localImages: [Uint8List(4)]));
    expect(find.byType(ChatImages), findsOneWidget);
    expect(find.text('Màu này'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
