import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/component/component.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/network/api_response.dart';
import 'package:flutter_skeleton/features/ai/data/datasources/ai_api.dart';
import 'package:flutter_skeleton/features/ai/data/models/ai_models.dart';
import 'package:flutter_skeleton/features/ai/data/repositories/ai_repository_impl.dart';
import 'package:flutter_skeleton/features/ai/domain/entities/ai.dart';
import 'package:flutter_skeleton/features/ai/domain/repositories/ai_repository.dart';
import 'package:flutter_skeleton/features/ai/domain/usecases/ai_usecases.dart';
import 'package:flutter_skeleton/features/ai/presentation/ai_description_button.dart';
import 'package:flutter_skeleton/features/report/presentation/widgets/report_insight_card.dart';
import 'package:flutter_test/flutter_test.dart';

/// AI nhận xét báo cáo (màn Báo cáo) và AI viết mô tả sản phẩm (form sản phẩm).
class _Ai implements AiRepository {
  _Ai({this.insight, this.draft, this.fail = false});

  final ReportInsight? insight;
  final ProductDescriptionDraft? draft;
  final bool fail;
  final insightCalls = <(DateTime, DateTime, int?)>[];
  final notes = <String?>[];

  @override
  Future<ReportInsight> reportInsights({required DateTime from, required DateTime to, int? storeId}) async {
    insightCalls.add((from, to, storeId));
    if (fail) throw StateError('offline');
    return insight!;
  }

  @override
  Future<ProductDescriptionDraft> productDescription({
    required String name,
    int? categoryId,
    int? productId,
    double? price,
    String? notes,
  }) async {
    this.notes.add(notes);
    return draft!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Api implements AiApi {
  final bodies = <Map<String, dynamic>>[];

  @override
  Future<ApiResponse> reportInsights(Map<String, dynamic> body) async {
    bodies.add(body);
    return const ApiResponse(success: true, code: 1000, data: {'summary': 'Ổn', 'ai': true});
  }

  @override
  Future<ApiResponse> productDescription(Map<String, dynamic> body) async {
    bodies.add(body);
    return const ApiResponse(success: true, code: 1000, data: {'description': 'Mô tả', 'ai': false, 'notice': 'Mẫu'});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

const _insight = ReportInsight(
  summary: 'Kỳ này có 20 đơn hoàn thành, doanh thu 6.000.000đ, giảm 25% so với kỳ trước.',
  highlights: ['Bán chạy nhất: Giày chạy bộ Elsa (9 sản phẩm, 4.050.000đ).', 'Khách đặt nhiều nhất vào thứ bảy 20:00–21:00.'],
  actions: ['Nhập thêm 1 mẫu sắp hết, trước tiên là Túi tote còn 2.', 'Lên lịch khuyến mãi vào tối thứ bảy.'],
  ai: true,
);

Future<void> _narrow(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(340, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

Future<_Ai> _pumpCard(WidgetTester tester, _Ai ai) async {
  getIt.registerFactory<GetReportInsights>(() => GetReportInsights(ai));
  addTearDown(getIt.reset);
  await _narrow(tester);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [ReportInsightCard(from: DateTime(2026, 11, 1), to: DateTime(2026, 11, 12), storeId: 4)],
      ),
    ),
  ));
  return ai;
}

void main() {
  test('đọc nhận xét và bản nháp mô tả', () {
    final insight = AiModels.insight({
      'summary': 'Tốt',
      'highlights': ['a', 'b'],
      'actions': ['c'],
      'ai': false,
      'notice': 'Máy chủ chưa bật trợ lý AI',
    });
    expect(insight, const ReportInsight(summary: 'Tốt', highlights: ['a', 'b'], actions: ['c'], notice: 'Máy chủ chưa bật trợ lý AI'));
    expect(AiModels.insight({'summary': 'x', 'ai': true}).highlights, isEmpty);
    expect(AiModels.description({'description': 'Mô tả', 'ai': true}), const ProductDescriptionDraft(description: 'Mô tả', ai: true));
  });

  test('gửi đúng kỳ (yyyy-MM-dd) và bỏ trường trống', () async {
    final api = _Api();
    final repo = AiRepositoryImpl(api);
    await repo.reportInsights(from: DateTime(2026, 11, 1), to: DateTime(2026, 11, 12));
    await repo.reportInsights(from: DateTime(2026, 11, 1), to: DateTime(2026, 11, 12), storeId: 4);
    await repo.productDescription(name: 'Giày', productId: 9, notes: '  ');
    final draft = await repo.productDescription(name: 'Giày', categoryId: 3, price: 890000, notes: ' êm ');
    expect(api.bodies, [
      {'from': '2026-11-01', 'to': '2026-11-12'},
      {'from': '2026-11-01', 'to': '2026-11-12', 'storeId': 4},
      {'name': 'Giày', 'productId': 9},
      {'name': 'Giày', 'categoryId': 3, 'price': 890000.0, 'notes': 'êm'},
    ]);
    expect((draft.ai, draft.notice), (false, 'Mẫu'));
  });

  testWidgets('thẻ nhận xét: bấm thì hiện tóm tắt, điểm nổi bật, việc nên làm; máy hẹp không tràn', (tester) async {
    final ai = await _pumpCard(tester, _Ai(insight: _insight));
    expect(find.text('Nhận xét kỳ này'), findsOneWidget);
    await tester.tap(find.text('Nhận xét'));
    await tester.pumpAndSettle();
    expect(ai.insightCalls, [(DateTime(2026, 11, 1), DateTime(2026, 11, 12), 4)]);
    expect(find.text('AI'), findsOneWidget);
    expect(find.text(_insight.summary), findsOneWidget);
    expect(find.text('Điểm nổi bật'), findsOneWidget);
    expect(find.text(_insight.highlights[1]), findsOneWidget);
    expect(find.text('Nên làm'), findsOneWidget);
    expect(find.text(_insight.actions[0]), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Nhận xét lại'));
    await tester.pumpAndSettle();
    expect(ai.insightCalls, hasLength(2));
  });

  testWidgets('chưa bật AI: nhãn "Tự động" kèm lời báo', (tester) async {
    await _pumpCard(
      tester,
      _Ai(insight: const ReportInsight(summary: 'Kỳ này chưa có đơn.', actions: ['Tạo mã giảm giá.'], notice: 'Máy chủ chưa bật trợ lý AI')),
    );
    await tester.tap(find.text('Nhận xét'));
    await tester.pumpAndSettle();
    expect(find.text('Tự động'), findsOneWidget);
    expect(find.text('Máy chủ chưa bật trợ lý AI'), findsOneWidget);
    expect(find.text('Điểm nổi bật'), findsNothing);
  });

  testWidgets('lỗi mạng: báo lỗi và cho thử lại', (tester) async {
    final ai = await _pumpCard(tester, _Ai(fail: true));
    await tester.tap(find.text('Nhận xét'));
    await tester.pumpAndSettle();
    expect(find.byType(AppInlineError), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(AppInlineError), matching: find.byType(TextButton)));
    await tester.pumpAndSettle();
    expect(ai.insightCalls, hasLength(2));
  });

  group('nút viết mô tả', () {
    Future<(_Ai, TextEditingController, TextEditingController)> pump(WidgetTester tester) async {
      final ai = _Ai(draft: const ProductDescriptionDraft(description: 'Giày chạy bộ nhẹ, êm chân.\n• Màu: Đen', ai: true));
      getIt.registerFactory<WriteProductDescription>(() => WriteProductDescription(ai));
      addTearDown(getIt.reset);
      await _narrow(tester);
      final name = TextEditingController();
      final description = TextEditingController(text: 'êm, nhẹ');
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(controller: description, maxLines: 6),
                AiDescriptionButton(
                  controller: description,
                  input: () => (name: name.text, categoryId: 3, productId: null, price: null),
                ),
              ],
            ),
          ),
        ),
      ));
      return (ai, name, description);
    }

    testWidgets('chưa nhập tên thì nhắc, không gọi máy chủ', (tester) async {
      final (ai, _, description) = await pump(tester);
      await tester.tap(find.text('Viết mô tả bằng AI'));
      await tester.pump();
      expect(find.text('Nhập tên sản phẩm trước để viết mô tả'), findsOneWidget);
      expect(ai.notes, isEmpty);
      expect(description.text, 'êm, nhẹ');
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('chữ đang có làm gợi ý, bản nháp thay vào ô; Hoàn tác trả chữ cũ', (tester) async {
      final (ai, name, description) = await pump(tester);
      name.text = 'Giày chạy bộ Elsa';
      await tester.tap(find.text('Viết mô tả bằng AI'));
      await tester.pumpAndSettle();
      expect(ai.notes, ['êm, nhẹ']);
      expect(description.text, 'Giày chạy bộ nhẹ, êm chân.\n• Màu: Đen');
      expect(find.text('Đã viết mô tả — đọc lại và sửa trước khi lưu'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Hoàn tác'));
      await tester.pump();
      expect(description.text, 'êm, nhẹ');
      expect(find.text('Hoàn tác'), findsNothing);
      expect(find.text('Đã viết mô tả — đọc lại và sửa trước khi lưu'), findsNothing);
      await tester.pump(const Duration(seconds: 5));
    });
  });
}
