import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/enums/app_enums.dart';
import 'package:flutter_skeleton/core/network/paged.dart';
import 'package:flutter_skeleton/core/utils/image_file_picker.dart';
import 'package:flutter_skeleton/features/auth/domain/entities/session.dart';
import 'package:flutter_skeleton/features/auth/presentation/session/session_cubit.dart';
import 'package:flutter_skeleton/features/review/data/review_data.dart';
import 'package:flutter_skeleton/features/review/domain/review.dart';
import 'package:flutter_skeleton/features/review/presentation/product_reviews_screen.dart';
import 'package:flutter_skeleton/features/review/presentation/review_cubits.dart';
import 'package:flutter_test/flutter_test.dart';

class _Reviews implements ReviewRepository {
  final sorts = <bool>[];
  final votes = <(int, bool)>[];
  var _voted = false;

  @override
  Future<Paged<Review>> productReviews(
    int productId, {
    int? rating,
    bool withImages = false,
    bool helpfulFirst = false,
    required int page,
    required int size,
  }) async {
    sorts.add(helpfulFirst);
    return Paged(
      items: [
        Review(id: 1, productId: 10, rating: 5, comment: 'Êm chân', helpfulCount: 2, votedHelpful: _voted),
        const Review(id: 2, productId: 10, rating: 4, comment: 'Của tôi', mine: true),
      ],
      page: 0,
      size: size,
      totalElements: 2,
      totalPages: 1,
    );
  }

  @override
  Future<Review> markHelpful(int reviewId, {required bool helpful}) async {
    votes.add((reviewId, helpful));
    _voted = helpful;
    return Review(id: reviewId, productId: 10, rating: 5, comment: 'Êm chân', helpfulCount: helpful ? 3 : 2, votedHelpful: helpful);
  }

  @override
  Future<Review> submit(int productId,
          {required int rating, String? comment, List<String> removeImages = const [], List<PickedImage> addImages = const []}) =>
      throw UnimplementedError();

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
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

  test('đọc số lượt hữu ích từ BE', () {
    final r = ReviewModels.review({'id': 1, 'productId': 10, 'rating': 5, 'helpfulCount': 4, 'votedHelpful': true});
    expect((r.helpfulCount, r.votedHelpful), (4, true));
    expect(ReviewModels.review({'id': 1, 'productId': 10, 'rating': 5}).helpfulCount, 0);
  });

  testWidgets('khách bấm "Hữu ích" cho đánh giá người khác; chip "Hữu ích nhất" đổi cách sắp xếp', (tester) async {
    final repo = _Reviews();
    getIt.registerFactory<ReviewListCubit>(() => ReviewListCubit(repo));
    getIt.registerSingleton<SessionCubit>(_Session(const Session(userId: 8, role: Role.user, username: 'khach02')));
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: ProductReviewsScreen(productId: 10)));
    await tester.pumpAndSettle();

    expect(find.text('Hữu ích (2)'), findsOneWidget);
    expect(find.text('Hữu ích'), findsNothing, reason: 'đánh giá của mình không có nút');
    await tester.tap(find.text('Hữu ích (2)'));
    await tester.pumpAndSettle();
    expect(repo.votes, [(1, true)]);
    expect(find.text('Hữu ích (3)'), findsOneWidget);

    await tester.tap(find.text('Hữu ích nhất'));
    await tester.pumpAndSettle();
    expect(repo.sorts, [false, true]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tài khoản cửa hàng chỉ thấy số lượt, không bấm được', (tester) async {
    getIt.registerFactory<ReviewListCubit>(() => ReviewListCubit(_Reviews()));
    getIt.registerSingleton<SessionCubit>(_Session(const Session(userId: 3, role: Role.staff, username: 'nv')));
    await tester.pumpWidget(const MaterialApp(home: ProductReviewsScreen(productId: 10)));
    await tester.pumpAndSettle();
    // TextButton.icon tạo lớp con của TextButton nên tìm theo kiểu bằng predicate.
    final button = tester.widget<TextButton>(
      find.ancestor(of: find.text('Hữu ích (2)'), matching: find.byWidgetPredicate((w) => w is TextButton)),
    );
    expect(button.onPressed, isNull);
  });
}
