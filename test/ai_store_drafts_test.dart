import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/network/api_response.dart';
import 'package:flutter_skeleton/features/ai/data/datasources/ai_api.dart';
import 'package:flutter_skeleton/features/ai/data/models/ai_models.dart';
import 'package:flutter_skeleton/features/ai/data/repositories/ai_repository_impl.dart';
import 'package:flutter_skeleton/features/ai/domain/entities/ai.dart';
import 'package:flutter_skeleton/features/question/presentation/widgets/question_tile.dart';
import 'package:flutter_skeleton/features/review/presentation/store_reviews_screen.dart';
import 'package:flutter_skeleton/features/review/presentation/widgets/review_digest_card.dart';
import 'package:flutter_test/flutter_test.dart';

/// AI cho đánh giá và hỏi đáp: bản nháp phản hồi / trả lời của cửa hàng, "Khách nói gì" cho khách.
class _Api implements AiApi {
  final calls = <String>[];

  @override
  Future<ApiResponse> suggestReviewReply(int reviewId) async {
    calls.add('review $reviewId');
    return const ApiResponse(success: true, code: 1000, data: {'text': 'Shop cảm ơn', 'ai': true});
  }

  @override
  Future<ApiResponse> suggestQuestionAnswer(int questionId) async {
    calls.add('question $questionId');
    return const ApiResponse(success: true, code: 1000, data: {'text': 'Dạ còn size 42', 'ai': true});
  }

  @override
  Future<ApiResponse> reviewDigest(int productId) async => productId == 1
      ? const ApiResponse(success: true, code: 1000)
      : const ApiResponse(success: true, code: 1000, data: {
          'summary': 'Đa số khen êm.',
          'pros': ['Êm chân'],
          'cons': [],
          'basedOn': 4,
          'upToDate': false,
        });

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<void> _narrow(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(340, 700));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

/// Mở form trong một bottom sheet như màn thật; trả kết quả form trả về khi bấm gửi.
Future<List<String?>> _pumpSheet(WidgetTester tester, Widget Function() form) async {
  await _narrow(tester);
  final results = <String?>[];
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () async => results.add(
            await showModalBottomSheet<String>(
              context: context,
              isScrollControlled: true,
              builder: (_) => Padding(padding: const EdgeInsets.all(16), child: form()),
            ),
          ),
          child: const Text('mở'),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('mở'));
  await tester.pumpAndSettle();
  return results;
}

void main() {
  test('đọc bản nháp và gọi đúng API', () async {
    expect(AiModels.draft({'text': 'Xin lỗi anh/chị', 'ai': false, 'notice': 'Mẫu'}),
        const AiDraft(text: 'Xin lỗi anh/chị', notice: 'Mẫu'));
    final api = _Api();
    final draft = await AiRepositoryImpl(api).suggestReviewReply(12);
    expect(api.calls, ['review 12']);
    expect(draft, const AiDraft(text: 'Shop cảm ơn', ai: true));
    expect((await AiRepositoryImpl(api).suggestQuestionAnswer(7)).text, 'Dạ còn size 42');
    expect(api.calls.last, 'question 7');
    expect(await AiRepositoryImpl(api).reviewDigest(1), isNull);
    expect(await AiRepositoryImpl(api).reviewDigest(2),
        const ReviewDigest(summary: 'Đa số khen êm.', pros: ['Êm chân'], basedOn: 4, upToDate: false));
  });

  testWidgets('phản hồi đánh giá: Gợi ý bằng AI điền bản nháp rồi gửi; máy hẹp không tràn', (tester) async {
    var asked = 0;
    final results = await _pumpSheet(
      tester,
      () => ReviewReplyForm(
        initial: '',
        onSuggest: () async {
          asked++;
          return const AiDraft(text: 'Shop thành thật xin lỗi anh/chị.', notice: 'Máy chủ chưa bật trợ lý AI');
        },
      ),
    );
    await tester.tap(find.text('Gợi ý bằng AI'));
    await tester.pumpAndSettle();
    expect(asked, 1);
    expect(find.text('Shop thành thật xin lỗi anh/chị.'), findsOneWidget);
    expect(find.text('Máy chủ chưa bật trợ lý AI'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Gửi phản hồi'));
    await tester.pumpAndSettle();
    expect(results, ['Shop thành thật xin lỗi anh/chị.']);
  });

  testWidgets('phản hồi đánh giá: lỗi mạng báo ngay dưới nút, ô giữ nguyên', (tester) async {
    await _pumpSheet(
      tester,
      () => ReviewReplyForm(initial: 'Cảm ơn', onSuggest: () async => throw StateError('offline')),
    );
    await tester.tap(find.text('Gợi ý bằng AI'));
    await tester.pumpAndSettle();
    expect(find.text('Cảm ơn'), findsOneWidget);
    expect(find.text('Hoàn tác'), findsNothing);
  });

  testWidgets('trả lời câu hỏi: phía cửa hàng có nút gợi ý, phía khách thì không', (tester) async {
    final results = await _pumpSheet(
      tester,
      () => QuestionTextForm(
        label: 'Câu trả lời',
        buttonLabel: 'Gửi câu trả lời',
        maxLength: 1000,
        onSuggest: () async => const AiDraft(text: 'Dạ hiện còn màu Đen size 42 ạ.', ai: true),
      ),
    );
    await tester.tap(find.text('Gợi ý bằng AI'));
    await tester.pumpAndSettle();
    expect(find.text('Dạ hiện còn màu Đen size 42 ạ.'), findsOneWidget);
    expect(find.text('Đã soạn bản nháp — đọc lại và sửa trước khi gửi'), findsOneWidget);
    await tester.tap(find.text('Gửi câu trả lời'));
    await tester.pumpAndSettle();
    expect(results, ['Dạ hiện còn màu Đen size 42 ạ.']);

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: QuestionTextForm(label: 'Câu hỏi', buttonLabel: 'Gửi câu hỏi', maxLength: 500)),
    ));
    expect(find.text('Gợi ý bằng AI'), findsNothing);
  });

  group('Khách nói gì', () {
    Future<void> pump(WidgetTester tester, Future<ReviewDigest?> Function(int) load) async {
      await _narrow(tester);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [ReviewDigestCard(productId: 9, load: load), const Text('cuối')],
          ),
        ),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('có bản tóm tắt: câu tóm tắt, ưu điểm, điểm cần lưu ý; máy hẹp không tràn', (tester) async {
      await pump(
        tester,
        (_) async => const ReviewDigest(
          summary: 'Đa số khách khen giày êm và nhẹ; vài người thấy form hơi nhỏ.',
          pros: ['Êm chân khi đi lâu', 'Trọng lượng nhẹ'],
          cons: ['Form hơi nhỏ, nên tăng 1 size'],
          basedOn: 12,
        ),
      );
      expect(find.text('Khách nói gì'), findsOneWidget);
      expect(find.text('Tóm tắt bằng AI từ 12 đánh giá'), findsOneWidget);
      expect(find.text('Êm chân khi đi lâu'), findsOneWidget);
      expect(find.text('Form hơi nhỏ, nên tăng 1 size'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('bản cũ thì ghi rõ chưa tính đánh giá mới', (tester) async {
      await pump(tester, (_) async => const ReviewDigest(summary: 'Ổn.', basedOn: 3, upToDate: false));
      expect(find.text('Tóm tắt bằng AI từ 3 đánh giá — chưa tính các đánh giá mới nhất'), findsOneWidget);
    });

    testWidgets('chưa có tóm tắt hoặc lỗi mạng thì không hiện gì', (tester) async {
      await pump(tester, (_) async => null);
      expect(find.text('Khách nói gì'), findsNothing);
      await pump(tester, (_) async => throw StateError('offline'));
      expect(find.text('Khách nói gì'), findsNothing);
      expect(find.text('cuối'), findsOneWidget);
    });
  });
}
