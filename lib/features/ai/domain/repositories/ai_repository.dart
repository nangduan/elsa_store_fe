import '../entities/ai.dart';

abstract interface class AiRepository {
  /// Máy chủ có bật AI (có khoá API) không.
  Future<bool> enabled();

  /// Hỏi trợ lý mua sắm; [history] là các lượt trước đó (cũ nhất trước).
  Future<AiSuggestion> ask(String question, List<AiTurn> history);

  Future<AiSuggestion> suggestReply(int conversationId);

  /// Nhận xét báo cáo kỳ [from]..[to]; không có AI thì BE trả nhận xét tự động.
  Future<ReportInsight> reportInsights({required DateTime from, required DateTime to, int? storeId});

  Future<AiStoreSettings> settings();

  Future<AiStoreSettings> setAutoReply(bool autoReply);
}
