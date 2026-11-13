import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../entities/ai.dart';
import '../repositories/ai_repository.dart';

/// Máy chủ có bật AI không (có khoá API) — để ẩn các nút AI khi chưa bật.
@lazySingleton
class AiAvailability {
  AiAvailability(this._repository);

  final AiRepository _repository;

  final enabled = ValueNotifier(false);

  Future<void> refresh() async {
    try {
      enabled.value = await _repository.enabled();
    } catch (_) {
      // Mất mạng: giữ trạng thái cũ.
    }
  }
}

@injectable
class AskShoppingAssistant {
  const AskShoppingAssistant(this._repository);

  final AiRepository _repository;

  Future<AiSuggestion> call(String question, List<AiTurn> history) =>
      _repository.ask(question.trim(), history);
}

@injectable
class SuggestChatReply {
  const SuggestChatReply(this._repository);

  final AiRepository _repository;

  Future<AiSuggestion> call(int conversationId) => _repository.suggestReply(conversationId);
}

@injectable
class GetReportInsights {
  const GetReportInsights(this._repository);

  final AiRepository _repository;

  Future<ReportInsight> call({required DateTime from, required DateTime to, int? storeId}) =>
      _repository.reportInsights(from: from, to: to, storeId: storeId);
}

@injectable
class WriteProductDescription {
  const WriteProductDescription(this._repository);

  final AiRepository _repository;

  Future<ProductDescriptionDraft> call({
    required String name,
    int? categoryId,
    int? productId,
    double? price,
    String? notes,
  }) =>
      _repository.productDescription(
        name: name.trim(),
        categoryId: categoryId,
        productId: productId,
        price: price,
        notes: notes,
      );
}

@injectable
class SuggestReviewReply {
  const SuggestReviewReply(this._repository);

  final AiRepository _repository;

  Future<AiDraft> call(int reviewId) => _repository.suggestReviewReply(reviewId);
}

@injectable
class SuggestQuestionAnswer {
  const SuggestQuestionAnswer(this._repository);

  final AiRepository _repository;

  Future<AiDraft> call(int questionId) => _repository.suggestQuestionAnswer(questionId);
}

@injectable
class GetReviewDigest {
  const GetReviewDigest(this._repository);

  final AiRepository _repository;

  Future<ReviewDigest?> call(int productId) => _repository.reviewDigest(productId);
}

@injectable
class GetAiStoreSettings {
  const GetAiStoreSettings(this._repository);

  final AiRepository _repository;

  Future<AiStoreSettings> call() => _repository.settings();
}

@injectable
class SetAiAutoReply {
  const SetAiAutoReply(this._repository);

  final AiRepository _repository;

  Future<AiStoreSettings> call(bool autoReply) => _repository.setAutoReply(autoReply);
}
