import '../../../core/network/paged.dart';
import '../../../core/utils/image_file_picker.dart';

/// Số ảnh tối đa khách đính kèm một đánh giá (BE chặn cùng giới hạn).
const maxReviewImages = 5;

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
    this.images = const [],
    this.rewardCoins = 0,
    this.authorAvatarUrl,
    this.helpfulCount = 0,
    this.votedHelpful = false,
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

  /// Ảnh khách đính kèm (đường dẫn `/uploads/reviews/...`).
  final List<String> images;

  /// Xu vừa được thưởng khi gửi đánh giá / thêm ảnh (chỉ có ngay sau khi gửi).
  final int rewardCoins;

  /// Ảnh đại diện của người viết.
  final String? authorAvatarUrl;

  /// Số khách thấy đánh giá này hữu ích; người đang xem đã bấm chưa.
  final int helpfulCount;
  final bool votedHelpful;

  Review withReward(int coins) => Review(
        id: id,
        productId: productId,
        rating: rating,
        productName: productName,
        productImageUrl: productImageUrl,
        comment: comment,
        variantLabel: variantLabel,
        authorName: authorName,
        createdAt: createdAt,
        edited: edited,
        storeReply: storeReply,
        repliedAt: repliedAt,
        mine: mine,
        images: images,
        rewardCoins: coins,
        authorAvatarUrl: authorAvatarUrl,
        helpfulCount: helpfulCount,
        votedHelpful: votedHelpful,
      );

  bool get replied => (storeReply ?? '').isNotEmpty;
}

class ReviewSummary {
  const ReviewSummary({this.average, this.count = 0, this.distribution = const {}, this.withImages = 0});

  /// `null` khi chưa có đánh giá.
  final double? average;
  final int count;

  /// Số lượt theo số sao 1..5.
  final Map<int, int> distribution;

  /// Số đánh giá có ảnh.
  final int withImages;

  /// Tỷ lệ 0–1 của một mức sao — để vẽ thanh phân bố.
  double share(int stars) => count == 0 ? 0 : (distribution[stars] ?? 0) / count;
}

enum ReviewBlock { none, notSignedIn, notCustomer, notPurchased }

class ReviewEligibility {
  const ReviewEligibility({required this.canReview, this.block = ReviewBlock.none, this.mine, this.rewardCoins = 0});

  final bool canReview;
  final ReviewBlock block;

  /// Đánh giá khách đã viết (viết lại = sửa).
  final Review? mine;

  /// Xu còn nhận được nếu đánh giá (và thêm ảnh).
  final int rewardCoins;
}

abstract interface class ReviewRepository {
  /// [withImages] = chỉ đánh giá có ảnh; [helpfulFirst] = nhiều lượt "Hữu ích" nhất trước.
  Future<Paged<Review>> productReviews(
    int productId, {
    int? rating,
    bool withImages = false,
    bool helpfulFirst = false,
    required int page,
    required int size,
  });

  /// Khách bấm / bỏ "Hữu ích" cho đánh giá của người khác.
  Future<Review> markHelpful(int reviewId, {required bool helpful});

  Future<ReviewSummary> summary(int productId);

  Future<ReviewEligibility> eligibility(int productId);

  /// Viết / sửa đánh giá rồi gỡ [removeImages] và tải [addImages] (từng ảnh một); trả đánh giá sau cùng.
  Future<Review> submit(
    int productId, {
    required int rating,
    String? comment,
    List<String> removeImages = const [],
    List<PickedImage> addImages = const [],
  });

  Future<void> delete(int reviewId);

  Future<Paged<Review>> storeReviews({int? rating, bool unreplied = false, required int page, required int size});

  Future<Review> reply(int reviewId, String reply);
}
