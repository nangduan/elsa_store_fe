import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../core/network/api_response.dart';
import '../../../core/network/json_reader.dart';
import '../../../core/network/paged.dart';
import '../../../core/utils/image_file_picker.dart';
import '../domain/review.dart';

part 'review_data.g.dart';

@RestApi()
abstract class ReviewApi {
  factory ReviewApi(Dio dio, {String? baseUrl}) = _ReviewApi;

  @GET('/products/{id}/reviews')
  Future<ApiResponse> productReviews(
    @Path('id') int productId,
    @Query('rating') int? rating,
    @Query('withImages') bool withImages,
    @Query('sort') String sort,
    @Query('page') int page,
    @Query('size') int size,
  );

  @POST('/reviews/{id}/helpful')
  Future<ApiResponse> helpful(@Path('id') int reviewId);

  @DELETE('/reviews/{id}/helpful')
  Future<ApiResponse> notHelpful(@Path('id') int reviewId);

  @GET('/products/{id}/reviews/summary')
  Future<ApiResponse> summary(@Path('id') int productId);

  @GET('/products/{id}/reviews/me')
  Future<ApiResponse> eligibility(@Path('id') int productId);

  @POST('/products/{id}/reviews')
  Future<ApiResponse> submit(@Path('id') int productId, @Body() Map<String, dynamic> body);

  @POST('/products/{id}/reviews/me/images')
  @MultiPart()
  Future<ApiResponse> addImages(@Path('id') int productId, @Part(name: 'files') List<MultipartFile> files);

  @DELETE('/products/{id}/reviews/me/images')
  Future<ApiResponse> removeImage(@Path('id') int productId, @Query('url') String url);

  @DELETE('/reviews/{id}')
  Future<ApiResponse> delete(@Path('id') int reviewId);

  @GET('/reviews/store')
  Future<ApiResponse> storeReviews(
    @Query('rating') int? rating,
    @Query('unreplied') bool unreplied,
    @Query('page') int page,
    @Query('size') int size,
  );

  @PUT('/reviews/{id}/reply')
  Future<ApiResponse> reply(@Path('id') int reviewId, @Body() Map<String, dynamic> body);
}

@module
abstract class ReviewApiModule {
  @lazySingleton
  ReviewApi reviewApi(Dio dio) => ReviewApi(dio);
}

abstract final class ReviewModels {
  static Review review(Json json) => Review(
        id: json.integer('id'),
        productId: json.integer('productId'),
        productName: json.strOrNull('productName'),
        productImageUrl: json.strOrNull('productImageUrl'),
        rating: json.integer('rating', 5).clamp(1, 5),
        comment: json.strOrNull('comment'),
        variantLabel: json.strOrNull('variantLabel'),
        authorName: json.strOrNull('authorName'),
        createdAt: json.dateTime('createdAt'),
        edited: json.flag('edited'),
        storeReply: json.strOrNull('storeReply'),
        repliedAt: json.dateTime('repliedAt'),
        mine: json.flag('mine'),
        images: json.strings('images'),
        rewardCoins: json.integer('rewardCoins'),
        authorAvatarUrl: json.strOrNull('authorAvatarUrl'),
        helpfulCount: json.integer('helpfulCount'),
        votedHelpful: json.flag('votedHelpful'),
      );

  static ReviewSummary summary(Json json) {
    final raw = json.obj('distribution') ?? const <String, dynamic>{};
    return ReviewSummary(
      average: json.doubleOrNull('average'),
      count: json.integer('count'),
      distribution: {for (var stars = 1; stars <= 5; stars++) stars: raw.integer('$stars')},
      withImages: json.integer('withImages'),
    );
  }

  static ReviewEligibility eligibility(Json json) {
    final mine = json.obj('review');
    return ReviewEligibility(
      canReview: json.flag('canReview'),
      block: switch (json.strOrNull('reason')) {
        'NOT_SIGNED_IN' => ReviewBlock.notSignedIn,
        'NOT_CUSTOMER' => ReviewBlock.notCustomer,
        'NOT_PURCHASED' => ReviewBlock.notPurchased,
        _ => ReviewBlock.none,
      },
      mine: mine == null ? null : review(mine),
      rewardCoins: json.integer('rewardCoins'),
    );
  }
}

@LazySingleton(as: ReviewRepository)
class ReviewRepositoryImpl implements ReviewRepository {
  ReviewRepositoryImpl(this._api);

  final ReviewApi _api;

  @override
  Future<Paged<Review>> productReviews(
    int productId, {
    int? rating,
    bool withImages = false,
    bool helpfulFirst = false,
    required int page,
    required int size,
  }) async =>
      (await _api.productReviews(productId, rating, withImages, helpfulFirst ? 'helpful' : 'newest', page, size))
          .parsePage(ReviewModels.review);

  @override
  Future<Review> markHelpful(int reviewId, {required bool helpful}) async =>
      (helpful ? await _api.helpful(reviewId) : await _api.notHelpful(reviewId)).parse(ReviewModels.review);

  @override
  Future<ReviewSummary> summary(int productId) async => (await _api.summary(productId)).parse(ReviewModels.summary);

  @override
  Future<ReviewEligibility> eligibility(int productId) async =>
      (await _api.eligibility(productId)).parse(ReviewModels.eligibility);

  @override
  Future<Review> submit(
    int productId, {
    required int rating,
    String? comment,
    List<String> removeImages = const [],
    List<PickedImage> addImages = const [],
  }) async {
    final text = comment?.trim();
    var review = (await _api.submit(productId, {
      'rating': rating,
      'comment': text == null || text.isEmpty ? null : text,
    }))
        .parse(ReviewModels.review);
    // Xu thưởng có thể đến từ lần viết và lần thêm ảnh: cộng lại để báo một lần.
    var reward = review.rewardCoins;
    for (final url in removeImages) {
      review = (await _api.removeImage(productId, url)).parse(ReviewModels.review);
    }
    // Từng ảnh một: ảnh điện thoại vài MB, gửi chung dễ vượt giới hạn request của BE.
    for (final image in addImages) {
      review = (await _api.addImages(productId, [MultipartFile.fromBytes(image.bytes, filename: image.name)]))
          .parse(ReviewModels.review);
      reward += review.rewardCoins;
    }
    return review.withReward(reward);
  }

  @override
  Future<void> delete(int reviewId) async => (await _api.delete(reviewId)).ensureSuccess();

  @override
  Future<Paged<Review>> storeReviews({int? rating, bool unreplied = false, required int page, required int size}) async =>
      (await _api.storeReviews(rating, unreplied, page, size)).parsePage(ReviewModels.review);

  @override
  Future<Review> reply(int reviewId, String reply) async =>
      (await _api.reply(reviewId, {'reply': reply.trim()})).parse(ReviewModels.review);
}
