import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../../core/network/api_response.dart';

part 'ai_api.g.dart';

/// Các tính năng AI đều gọi qua BE — app không bao giờ giữ khoá API của Gemini.
@RestApi()
abstract class AiApi {
  factory AiApi(Dio dio, {String? baseUrl}) = _AiApi;

  @GET('/ai/status')
  Future<ApiResponse> status();

  /// Trợ lý mua sắm Elsa (công khai): `{question, history: [{role, content}]}`.
  @POST('/ai/ask')
  Future<ApiResponse> ask(@Body() Map<String, dynamic> body);

  @POST('/ai/conversations/{id}/suggest-reply')
  Future<ApiResponse> suggestReply(@Path('id') int conversationId);

  /// Nhận xét báo cáo kỳ `{from, to, storeId?}` (chủ / quản lý; ADMIN).
  @POST('/ai/report-insights')
  Future<ApiResponse> reportInsights(@Body() Map<String, dynamic> body);

  /// Bản nháp mô tả sản phẩm `{name, categoryId?, productId?, price?, notes?}` (thành viên cửa hàng).
  @POST('/ai/product-description')
  Future<ApiResponse> productDescription(@Body() Map<String, dynamic> body);

  /// Bản nháp phản hồi một đánh giá của khách (người của cửa hàng).
  @POST('/ai/reviews/{id}/suggest-reply')
  Future<ApiResponse> suggestReviewReply(@Path('id') int reviewId);

  /// Bản nháp trả lời câu hỏi của khách, dựa trên hồ sơ thật của sản phẩm (người của cửa hàng).
  @POST('/ai/questions/{id}/suggest-answer')
  Future<ApiResponse> suggestQuestionAnswer(@Path('id') int questionId);

  /// "Khách nói gì" (công khai); `data = null` khi chưa đủ đánh giá / chưa có bản tóm tắt.
  @GET('/ai/products/{id}/review-digest')
  Future<ApiResponse> reviewDigest(@Path('id') int productId);

  @GET('/ai/store-settings')
  Future<ApiResponse> settings();

  @PUT('/ai/store-settings')
  Future<ApiResponse> updateSettings(@Body() Map<String, dynamic> body);
}

@module
abstract class AiApiModule {
  @lazySingleton
  AiApi aiApi(Dio dio) => AiApi(dio);
}
