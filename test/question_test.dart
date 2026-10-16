import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/enums/app_enums.dart';
import 'package:flutter_skeleton/core/network/paged.dart';
import 'package:flutter_skeleton/features/auth/domain/entities/session.dart';
import 'package:flutter_skeleton/features/auth/presentation/session/session_cubit.dart';
import 'package:flutter_skeleton/features/notification/services/app_link.dart';
import 'package:flutter_skeleton/features/question/data/question_data.dart';
import 'package:flutter_skeleton/features/question/domain/question.dart';
import 'package:flutter_skeleton/features/question/presentation/product_questions_section.dart';
import 'package:flutter_skeleton/features/question/presentation/question_cubits.dart';
import 'package:flutter_skeleton/features/question/presentation/store_questions_screen.dart';
import 'package:flutter_test/flutter_test.dart';

Question _q(int id, {String? answer, bool mine = false}) =>
    Question(id: id, productId: 10, question: 'Câu $id?', answer: answer, storeName: 'Elsa Q1', mine: mine);

class _FakeQuestions implements QuestionRepository {
  final asked = <String>[];
  final answers = <(int, String)>[];
  final deleted = <int>[];
  final storeFilters = <bool>[];

  @override
  Future<Paged<Question>> productQuestions(int productId, {required int page, required int size}) async => Paged(
        items: [_q(1, answer: 'Có size 42 ạ'), _q(2, answer: 'Đổi trong 7 ngày'), _q(3, answer: 'Có'), _q(4, answer: 'Có')],
        page: 0,
        size: size,
        totalElements: 4,
        totalPages: 1,
      );

  @override
  Future<Question> ask(int productId, String question) async {
    asked.add(question);
    return Question(id: 9, productId: productId, question: question, mine: true);
  }

  @override
  Future<void> delete(int questionId) async => deleted.add(questionId);

  @override
  Future<Paged<Question>> storeQuestions({bool unanswered = true, required int page, required int size}) async {
    storeFilters.add(unanswered);
    return Paged(items: [_q(1), _q(2)], page: 0, size: size, totalElements: 2, totalPages: 1);
  }

  @override
  Future<Question> answer(int questionId, String answer) async {
    answers.add((questionId, answer));
    return _q(questionId, answer: answer);
  }
}

class _Session implements SessionCubit {
  _Session(this.session);

  @override
  final Session? session;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  tearDown(getIt.reset);

  test('đọc câu hỏi từ BE và deep link màn câu hỏi của cửa hàng', () {
    final q = QuestionModels.question({
      'id': 1,
      'productId': 10,
      'question': 'Có size 45?',
      'askerName': 'k******1',
      'answer': 'Có ạ',
      'storeName': 'Elsa Q1',
      'mine': true,
      'createdAt': '2026-10-16T09:00:00',
    });
    expect((q.answered, q.mine, q.storeName), (true, true, 'Elsa Q1'));
    expect(QuestionModels.question({'id': 2, 'productId': 10, 'question': 'x'}).answered, isFalse);
    expect(AppLink.parse('elsastore://questions'), isA<StoreQuestionsLink>());
    expect(NotificationType.parse('QUESTION_ANSWERED'), NotificationType.questionAnswered);
  });

  test('khách hỏi: câu mới hiện đầu danh sách; xoá thì biến mất', () async {
    final repo = _FakeQuestions();
    final cubit = ProductQuestionsCubit(repo).init(10);
    await cubit.load();
    final result = await cubit.ask('Giày có êm không?');
    expect(result.isSuccess, isTrue);
    expect((cubit.state.items.first.id, cubit.state.total), (9, 5));
    await cubit.delete(cubit.state.items.first);
    expect(repo.deleted, [9]);
    expect((cubit.state.items.first.id, cubit.state.total), (1, 4));
  });

  test('cửa hàng trả lời: đang lọc chưa trả lời thì câu rời danh sách, xem tất cả thì cập nhật tại chỗ', () async {
    final repo = _FakeQuestions();
    final cubit = StoreQuestionsCubit(repo);
    await cubit.load();
    await cubit.answer(cubit.state.items.first, 'Có ạ');
    expect(cubit.state.items.map((q) => q.id), [2]);
    expect(cubit.state.total, 1);

    await cubit.filter(unanswered: false);
    await cubit.answer(cubit.state.items.first, 'Còn hàng');
    expect(cubit.state.items.first.answer, 'Còn hàng');
    expect(repo.storeFilters, [true, false]);
    expect(repo.answers, [(1, 'Có ạ'), (1, 'Còn hàng')]);
  });

  testWidgets('trang sản phẩm: 3 câu đầu, nút xem tất cả và đặt câu hỏi cho khách', (tester) async {
    final repo = _FakeQuestions();
    getIt.registerFactory<ProductQuestionsCubit>(() => ProductQuestionsCubit(repo));
    getIt.registerSingleton<SessionCubit>(
      _Session(const Session(userId: 7, role: Role.user, username: 'khach01')),
    );
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: ProductQuestionsSection(productId: 10, productName: 'Giày chạy'))),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Hỏi đáp (4)'), findsOneWidget);
    expect(find.text('Có size 42 ạ'), findsOneWidget);
    expect(find.text('Câu 4?'), findsNothing, reason: 'chỉ hiện 3 câu đầu');
    expect(find.text('Xem tất cả'), findsOneWidget);
    expect(find.text('Phản hồi từ Elsa Q1'), findsNWidgets(3));

    await tester.tap(find.text('Đặt câu hỏi'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  Size 45 có không?  ');
    await tester.pump();
    await tester.tap(find.text('Gửi câu hỏi'));
    await tester.pumpAndSettle();
    expect(repo.asked, ['Size 45 có không?']);
    expect(find.text('Hỏi đáp (5)'), findsOneWidget);
    expect(find.text('Chờ cửa hàng trả lời'), findsOneWidget);
  });

  testWidgets('tài khoản cửa hàng không thấy nút đặt câu hỏi', (tester) async {
    getIt.registerFactory<ProductQuestionsCubit>(() => ProductQuestionsCubit(_FakeQuestions()));
    getIt.registerSingleton<SessionCubit>(
      _Session(const Session(userId: 3, role: Role.staff, username: 'nv01')),
    );
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: ProductQuestionsSection(productId: 10))),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Hỏi đáp (4)'), findsOneWidget);
    expect(find.text('Đặt câu hỏi'), findsNothing);
  });

  testWidgets('màn câu hỏi của cửa hàng: trả lời trong bottom sheet', (tester) async {
    final repo = _FakeQuestions();
    getIt.registerFactory<StoreQuestionsCubit>(() => StoreQuestionsCubit(repo));
    await tester.pumpWidget(const MaterialApp(home: StoreQuestionsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Câu 1?'), findsOneWidget);
    expect(find.text('Chờ cửa hàng trả lời'), findsNWidgets(2));
    await tester.tap(find.text('Trả lời').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Dạ có ạ');
    await tester.pump();
    await tester.tap(find.text('Gửi câu trả lời'));
    await tester.pumpAndSettle();
    expect(repo.answers, [(1, 'Dạ có ạ')]);
    expect(find.text('Câu 1?'), findsNothing);
  });
}
