import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/bloc/paged_cubit.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/network/paged.dart';
import '../domain/review.dart';
import 'widgets/review_form_sheet.dart';

class ProductReviewsState extends Equatable {
  const ProductReviewsState({
    this.status = ViewStatus.initial,
    this.summary = const ReviewSummary(),
    this.latest = const [],
    this.eligibility = const ReviewEligibility(canReview: false),
    this.error,
  });

  final ViewStatus status;
  final ReviewSummary summary;

  /// Vài đánh giá mới nhất cho trang sản phẩm.
  final List<Review> latest;
  final ReviewEligibility eligibility;
  final String? error;

  ProductReviewsState copyWith({
    ViewStatus? status,
    ReviewSummary? summary,
    List<Review>? latest,
    ReviewEligibility? eligibility,
    String? error,
  }) =>
      ProductReviewsState(
        status: status ?? this.status,
        summary: summary ?? this.summary,
        latest: latest ?? this.latest,
        eligibility: eligibility ?? this.eligibility,
        error: error,
      );

  @override
  List<Object?> get props => [status, summary.count, summary.average, latest, eligibility.canReview, eligibility.mine?.id, error];
}

/// Phần đánh giá ở trang sản phẩm: tổng quan, 3 đánh giá mới nhất, người xem có viết được không.
@injectable
class ProductReviewsCubit extends Cubit<ProductReviewsState> {
  ProductReviewsCubit(this._repository) : super(const ProductReviewsState());

  final ReviewRepository _repository;
  late int productId;

  ProductReviewsCubit init(int productId) {
    this.productId = productId;
    return this;
  }

  Future<void> load() async {
    emit(state.copyWith(status: ViewStatus.loading));
    try {
      final results = await Future.wait([
        _repository.summary(productId),
        _repository.productReviews(productId, page: 0, size: 3),
        // Không lấy được quyền viết (mạng chập chờn) thì vẫn hiện đánh giá, chỉ ẩn nút viết.
        _repository.eligibility(productId).catchError((_) => const ReviewEligibility(canReview: false)),
      ]);
      if (isClosed) return;
      emit(state.copyWith(
        status: ViewStatus.success,
        summary: results[0] as ReviewSummary,
        latest: (results[1] as Paged<Review>).items,
        eligibility: results[2] as ReviewEligibility,
      ));
    } catch (error) {
      if (!isClosed) emit(state.copyWith(status: ViewStatus.failure, error: AppException.from(error).message));
    }
  }

  Future<ActionResult<Review>> submit(ReviewDraft draft) async {
    final result = await runAction(() => draft.submitTo(_repository, productId));
    if (result.isSuccess) await load();
    return result;
  }

  Future<ActionResult<void>> delete(Review review) async {
    final result = await runAction(() => _repository.delete(review.id));
    if (result.isSuccess) await load();
    return result;
  }

  Future<ActionResult<Review>> toggleHelpful(Review review) async {
    final result = await runAction(() => _repository.markHelpful(review.id, helpful: !review.votedHelpful));
    if (result.isSuccess && !isClosed) {
      emit(state.copyWith(latest: [for (final r in state.latest) r.id == review.id ? result.value! : r]));
    }
    return result;
  }
}

/// Mọi đánh giá của một sản phẩm, lọc theo số sao.
@injectable
class ReviewListCubit extends PagedCubit<Review> {
  ReviewListCubit(this._repository) : super(pageSize: 15);

  final ReviewRepository _repository;
  late int productId;
  int? rating;
  bool withImages = false;

  /// Nhiều lượt "Hữu ích" nhất trước (kết hợp được với bộ lọc).
  bool helpfulFirst = false;

  ReviewListCubit init(int productId, {bool withImages = false}) {
    this.productId = productId;
    this.withImages = withImages;
    return this;
  }

  @override
  Future<Paged<Review>> fetch({required int page, required int size}) =>
      _repository.productReviews(
        productId,
        rating: rating,
        withImages: withImages,
        helpfulFirst: helpfulFirst,
        page: page,
        size: size,
      );

  Future<void> sortHelpful(bool value) {
    helpfulFirst = value;
    return load();
  }

  Future<ActionResult<Review>> toggleHelpful(Review review) async {
    final result = await runAction(() => _repository.markHelpful(review.id, helpful: !review.votedHelpful));
    if (result.isSuccess && !isClosed) {
      emit(state.copyWith(items: [for (final r in state.items) r.id == review.id ? result.value! : r]));
    }
    return result;
  }

  /// Các bộ lọc loại trừ nhau: tất cả / có ảnh / theo số sao.
  Future<void> filter(int? stars) {
    rating = stars;
    withImages = false;
    return load();
  }

  Future<void> onlyWithImages() {
    rating = null;
    withImages = true;
    return load();
  }
}

/// Đánh giá về sản phẩm của cửa hàng (phía cửa hàng), lọc "chưa trả lời" / số sao; trả lời tại chỗ.
@injectable
class StoreReviewsCubit extends PagedCubit<Review> {
  StoreReviewsCubit(this._repository) : super(pageSize: 20);

  final ReviewRepository _repository;
  bool unreplied = true;
  int? rating;

  @override
  Future<Paged<Review>> fetch({required int page, required int size}) =>
      _repository.storeReviews(rating: rating, unreplied: unreplied, page: page, size: size);

  Future<void> filter({bool? unreplied, int? Function()? rating}) {
    if (unreplied != null) this.unreplied = unreplied;
    if (rating != null) this.rating = rating();
    return load();
  }

  Future<ActionResult<Review>> reply(Review review, String text) async {
    final result = await runAction(() => _repository.reply(review.id, text));
    if (result.isSuccess && !isClosed) {
      final updated = result.value!;
      emit(state.copyWith(
        // Đang lọc "chưa trả lời" thì đánh giá vừa trả lời rời khỏi danh sách.
        items: unreplied
            ? state.items.where((r) => r.id != review.id).toList()
            : [for (final r in state.items) r.id == review.id ? updated : r],
        total: unreplied ? state.total - 1 : state.total,
      ));
    }
    return result;
  }
}
