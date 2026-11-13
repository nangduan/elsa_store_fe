import '../../../../core/network/json_reader.dart';
import '../../../chat/data/models/chat_models.dart';
import '../../domain/entities/ai.dart';

abstract final class AiModels {
  static AiSuggestion suggestion(Json json) => AiSuggestion(
        content: json.str('content'),
        products: json.listOf('products', ChatProductModel.fromJson),
        needsStaff: json.flag('needsStaff'),
        handoffReason: json.strOrNull('handoffReason'),
      );

  static ReportInsight insight(Json json) => ReportInsight(
        summary: json.str('summary'),
        highlights: [for (final v in (json['highlights'] as List? ?? const [])) '$v'],
        actions: [for (final v in (json['actions'] as List? ?? const [])) '$v'],
        ai: json.flag('ai'),
        notice: json.strOrNull('notice'),
      );

  static AiDraft draft(Json json) => AiDraft(
        text: json.str('text'),
        ai: json.flag('ai'),
        notice: json.strOrNull('notice'),
      );

  static ReviewDigest digest(Json json) => ReviewDigest(
        summary: json.str('summary'),
        pros: [for (final v in (json['pros'] as List? ?? const [])) '$v'],
        cons: [for (final v in (json['cons'] as List? ?? const [])) '$v'],
        basedOn: json.integer('basedOn'),
        upToDate: json['upToDate'] != false,
      );

  static ProductDescriptionDraft description(Json json) => ProductDescriptionDraft(
        description: json.str('description'),
        ai: json.flag('ai'),
        notice: json.strOrNull('notice'),
      );

  static AiStoreSettings settings(Json json) => AiStoreSettings(
        storeId: json.integer('storeId'),
        autoReply: json.flag('autoReply'),
        aiEnabled: json.flag('aiEnabled'),
        autoReplyDelaySeconds: json.integer('autoReplyDelaySeconds', 60),
      );
}
