import '../../../core/network/paged.dart';

class Review {
  const Review({
    required this.id,
    required this.productId,
    required this.rating,
    this.productName,
    this.productImageUrl,
    this.comment,
    this.variantLabel,
    this.authorName,
    this.createdAt,
    this.edited = false,
    this.storeReply,
    this.repliedAt,
    this.mine = false,
  });

  final int id;
  final int productId;
  final String? productName;
  final String? productImageUrl;

  /// 1–5 sao.
  final int rating;
  final String? comment;
  final String? variantLabel;
  final String? authorName;
  final DateTime? createdAt;
  final bool edited;
  final String? storeReply;
  final DateTime? repliedAt;
  final bool mine;

  bool get replied => (storeReply ?? '').isNotEmpty;
}

class ReviewSummary {
  const ReviewSummary({this.average, this.count = 0, this.distribution = const {}});

  /// `null` khi chưa có đánh giá.
  final double? average;
  final int count;

  /// Số lượt theo số sao 1..5.
  final Map<int, int> distribution;

  /// Tỷ lệ 0–1 của một mức sao — để vẽ thanh phân bố.
  double share(int stars) => count == 0 ? 0 : (distribution[stars] ?? 0) / count;
}

enum ReviewBlock { none, notSignedIn, notCustomer, notPurchased }

class ReviewEligibility {
  const ReviewEligibility({required this.canReview, this.block = ReviewBlock.none, this.mine});

  final bool canReview;
  final ReviewBlock block;

  /// Đánh giá khách đã viết (viết lại = sửa).
  final Review? mine;
}

abstract interface class ReviewRepository {
  Future<Paged<Review>> productReviews(int productId, {int? rating, required int page, required int size});

  Future<ReviewSummary> summary(int productId);

  Future<ReviewEligibility> eligibility(int productId);

  Future<Review> submit(int productId, {required int rating, String? comment});

  Future<void> delete(int reviewId);

  Future<Paged<Review>> storeReviews({int? rating, bool unreplied = false, required int page, required int size});

  Future<Review> reply(int reviewId, String reply);
}
