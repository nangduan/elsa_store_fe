import 'package:flutter_skeleton/core/bloc/load_state.dart';
import 'package:flutter_skeleton/core/network/app_exception.dart';
import 'package:flutter_skeleton/core/network/paged.dart';
import 'package:flutter_skeleton/core/utils/image_file_picker.dart';
import 'package:flutter_skeleton/features/home/data/models/product_response.dart';
import 'package:flutter_skeleton/features/review/data/review_data.dart';
import 'package:flutter_skeleton/features/review/domain/review.dart';
import 'package:flutter_skeleton/features/review/presentation/review_cubits.dart';
import 'package:flutter_skeleton/features/review/presentation/widgets/review_form_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

Review _review(int id, {bool replied = false}) =>
    Review(id: id, productId: 10, rating: 4, storeReply: replied ? 'Cam on' : null);

class _FakeRepository implements ReviewRepository {
  bool eligibilityFails = false;
  final submitted = <(int, String?, List<String>, List<String>)>[];
  final replies = <(int, String)>[];
  final listed = <(int?, bool)>[];

  @override
  Future<Paged<Review>> productReviews(
    int productId, {
    int? rating,
    bool withImages = false,
    bool helpfulFirst = false,
    required int page,
    required int size,
  }) async {
    listed.add((rating, withImages));
    return Paged(items: [_review(1), _review(2)], page: 0, size: size, totalElements: 2, totalPages: 1);
  }

  @override
  Future<ReviewSummary> summary(int productId) async =>
      const ReviewSummary(average: 4.5, count: 2, distribution: {5: 1, 4: 1, 3: 0, 2: 0, 1: 0});

  @override
  Future<ReviewEligibility> eligibility(int productId) async {
    if (eligibilityFails) throw const AppException('Mất mạng');
    return const ReviewEligibility(canReview: true);
  }

  @override
  Future<Review> submit(
    int productId, {
    required int rating,
    String? comment,
    List<String> removeImages = const [],
    List<PickedImage> addImages = const [],
  }) async {
    submitted.add((rating, comment, removeImages, [for (final i in addImages) i.name]));
    return Review(id: 9, productId: productId, rating: rating, comment: comment, mine: true);
  }

  @override
  Future<void> delete(int reviewId) async {}

  @override
  Future<Paged<Review>> storeReviews({int? rating, bool unreplied = false, required int page, required int size}) async =>
      Paged(items: [_review(1), _review(2), _review(3)], page: 0, size: size, totalElements: 3, totalPages: 1);

  @override
  Future<Review> reply(int reviewId, String reply) async {
    replies.add((reviewId, reply));
    return Review(id: reviewId, productId: 10, rating: 4, storeReply: reply);
  }

  final votes = <(int, bool)>[];

  @override
  Future<Review> markHelpful(int reviewId, {required bool helpful}) async {
    votes.add((reviewId, helpful));
    return Review(id: reviewId, productId: 10, rating: 4, helpfulCount: helpful ? 3 : 2, votedHelpful: helpful);
  }
}

void main() {
  test('đọc đánh giá, tổng quan, quyền viết từ BE', () {
    final r = ReviewModels.review({
      'id': 1,
      'productId': 10,
      'rating': 7,
      'authorName': 'k******1',
      'edited': true,
      'storeReply': 'Cam on ban',
      'mine': true,
      'createdAt': '2026-10-15T09:00:00',
      'images': ['/uploads/reviews/a.png'],
    });
    expect(r.rating, 5, reason: 'kẹp về 1–5');
    expect(r.images, ['/uploads/reviews/a.png']);
    expect(ReviewModels.review({'id': 2, 'productId': 10, 'rating': 3}).images, isEmpty);
    final rewarded = ReviewModels.review({'id': 3, 'productId': 10, 'rating': 5, 'rewardCoins': 100});
    expect(ReviewFormSheet.thanks(rewarded, edited: false), 'Cảm ơn bạn đã đánh giá! +100 xu');
    expect(ReviewFormSheet.thanks(rewarded.withReward(0), edited: true), 'Đã lưu đánh giá');
    expect(ReviewModels.eligibility({'canReview': true, 'rewardCoins': 300}).rewardCoins, 300);
    expect(r.replied, isTrue);
    expect(r.edited, isTrue);

    final s = ReviewModels.summary({
      'average': 4.0,
      'count': 5,
      'distribution': {'5': 3, '4': 1, '3': 0, '2': 0, '1': 1},
    });
    expect(s.distribution[5], 3);
    expect(s.share(5), 0.6);
    expect(ReviewModels.summary({'count': 0}).share(5), 0);

    final e = ReviewModels.eligibility({'canReview': false, 'reason': 'NOT_PURCHASED', 'review': null});
    expect(e.block, ReviewBlock.notPurchased);
    expect(e.mine, isNull);
    expect(ReviewModels.eligibility({'canReview': true, 'review': {'id': 3, 'productId': 10, 'rating': 2}}).mine?.rating, 2);

    final p = ProductResponse.fromJson({'ratingAverage': 4.5, 'ratingCount': 12});
    expect(p.ratingAverage, 4.5);
    expect(p.ratingCount, 12);
    expect(ProductResponse.fromJson({}).ratingCount, 0);
  });

  test('phần đánh giá ở trang sản phẩm vẫn hiện khi không lấy được quyền viết', () async {
    final repo = _FakeRepository()..eligibilityFails = true;
    final cubit = ProductReviewsCubit(repo).init(10);
    await cubit.load();
    expect(cubit.state.status, ViewStatus.success);
    expect(cubit.state.summary.average, 4.5);
    expect(cubit.state.latest.length, 2);
    expect(cubit.state.eligibility.canReview, isFalse);

    repo.eligibilityFails = false;
    final result = await cubit.submit(const ReviewDraft(rating: 5, comment: 'Dep'));
    expect(result.isSuccess, isTrue);
    final (rating, comment, removed, added) = repo.submitted.single;
    expect((rating, comment), (5, 'Dep'));
    expect([...removed, ...added], isEmpty);
    expect(cubit.state.eligibility.canReview, isTrue, reason: 'tải lại sau khi gửi');
    await cubit.close();
  });

  test('lọc đánh giá: có ảnh / theo số sao loại trừ nhau', () async {
    final repo = _FakeRepository();
    final cubit = ReviewListCubit(repo).init(10, withImages: true);
    await cubit.load();
    await cubit.filter(5);
    await cubit.onlyWithImages();
    await cubit.filter(null);
    expect(repo.listed, [(null, true), (5, false), (null, true), (null, false)]);
    expect(ReviewModels.summary({'count': 3, 'withImages': 2}).withImages, 2);
    await cubit.close();
  });

  test('cửa hàng trả lời: đang lọc "chưa trả lời" thì đánh giá rời danh sách', () async {
    final repo = _FakeRepository();
    final cubit = StoreReviewsCubit(repo);
    await cubit.load();
    expect(cubit.unreplied, isTrue);
    await cubit.reply(cubit.state.items[1], 'Cam on');
    expect(repo.replies.single, (2, 'Cam on'));
    expect(cubit.state.items.map((r) => r.id), [1, 3]);
    expect(cubit.state.total, 2);

    await cubit.filter(unreplied: false);
    await cubit.reply(cubit.state.items.first, 'Da xu ly');
    expect(cubit.state.items.first.storeReply, 'Da xu ly', reason: 'xem tất cả thì cập nhật tại chỗ');
    expect(cubit.state.items.length, 3);
    await cubit.close();
  });
}
