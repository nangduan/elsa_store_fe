import 'package:injectable/injectable.dart';

import '../../../../core/network/json_reader.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/ai.dart';
import '../../domain/repositories/ai_repository.dart';
import '../datasources/ai_api.dart';
import '../models/ai_models.dart';

@LazySingleton(as: AiRepository)
class AiRepositoryImpl implements AiRepository {
  AiRepositoryImpl(this._api);

  final AiApi _api;

  @override
  Future<bool> enabled() async => (await _api.status()).parse((json) => json.flag('enabled'));

  @override
  Future<AiSuggestion> ask(String question, List<AiTurn> history) async => (await _api.ask({
        'question': question,
        'history': [
          for (final turn in history.where((t) => !t.failed && t.content.trim().isNotEmpty))
            {'role': turn.fromUser ? 'user' : 'assistant', 'content': turn.content},
        ],
      }))
          .parse(AiModels.suggestion);

  @override
  Future<AiSuggestion> suggestReply(int conversationId) async =>
      (await _api.suggestReply(conversationId)).parse(AiModels.suggestion);

  @override
  Future<ReportInsight> reportInsights({required DateTime from, required DateTime to, int? storeId}) async =>
      (await _api.reportInsights({
        'from': Fmt.apiDate(from),
        'to': Fmt.apiDate(to),
        if (storeId != null) 'storeId': storeId,
      }))
          .parse(AiModels.insight);

  @override
  Future<ProductDescriptionDraft> productDescription({
    required String name,
    int? categoryId,
    int? productId,
    double? price,
    String? notes,
  }) async =>
      (await _api.productDescription({
        'name': name,
        if (categoryId != null) 'categoryId': categoryId,
        if (productId != null) 'productId': productId,
        if (price != null) 'price': price,
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      }))
          .parse(AiModels.description);

  @override
  Future<AiDraft> suggestReviewReply(int reviewId) async =>
      (await _api.suggestReviewReply(reviewId)).parse(AiModels.draft);

  @override
  Future<AiDraft> suggestQuestionAnswer(int questionId) async =>
      (await _api.suggestQuestionAnswer(questionId)).parse(AiModels.draft);

  @override
  Future<ReviewDigest?> reviewDigest(int productId) async {
    final response = await _api.reviewDigest(productId);
    response.ensureSuccess();
    return response.data == null ? null : response.parse(AiModels.digest);
  }

  @override
  Future<AiStoreSettings> settings() async => (await _api.settings()).parse(AiModels.settings);

  @override
  Future<AiStoreSettings> setAutoReply(bool autoReply) async =>
      (await _api.updateSettings({'autoReply': autoReply})).parse(AiModels.settings);
}
