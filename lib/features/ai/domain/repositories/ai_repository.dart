import '../entities/ai.dart';

abstract interface class AiRepository {
  /// Máy chủ có bật AI (có khoá API) không.
  Future<bool> enabled();

  /// Hỏi trợ lý mua sắm; [history] là các lượt trước đó (cũ nhất trước).
  Future<AiSuggestion> ask(String question, List<AiTurn> history);

  Future<AiSuggestion> suggestReply(int conversationId);

  /// Nhận xét báo cáo kỳ [from]..[to]; không có AI thì BE trả nhận xét tự động.
  Future<ReportInsight> reportInsights({required DateTime from, required DateTime to, int? storeId});

  /// Bản nháp mô tả sản phẩm; [notes] là gợi ý người bán đã gõ.
  Future<ProductDescriptionDraft> productDescription({
    required String name,
    int? categoryId,
    int? productId,
    double? price,
    String? notes,
  });

  /// Bản nháp phản hồi đánh giá [reviewId]; không có AI thì là mẫu theo số sao.
  Future<AiDraft> suggestReviewReply(int reviewId);

  /// Bản nháp trả lời câu hỏi [questionId]; không có AI thì là mẫu nêu giá, màu, cỡ.
  Future<AiDraft> suggestQuestionAnswer(int questionId);

  /// Tóm tắt đánh giá của sản phẩm; null khi chưa có (app ẩn mục "Khách nói gì").
  Future<ReviewDigest?> reviewDigest(int productId);

  Future<AiStoreSettings> settings();

  Future<AiStoreSettings> setAutoReply(bool autoReply);
}
