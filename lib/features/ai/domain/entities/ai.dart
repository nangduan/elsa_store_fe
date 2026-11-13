import 'package:equatable/equatable.dart';

import '../../../chat/domain/entities/chat.dart';

/// Câu trả lời của trợ lý AI: lời nhắn kèm các sản phẩm thật đã được kiểm tra (đang bán, còn hàng).
class AiSuggestion extends Equatable {
  const AiSuggestion({
    required this.content,
    this.products = const [],
    this.needsStaff = false,
    this.handoffReason,
  });

  final String content;
  final List<ChatProduct> products;

  /// Trợ lý muốn chuyển cho nhân viên (đổi/huỷ đơn, khiếu nại…) — chỉ có trong chat với một cửa hàng.
  final bool needsStaff;
  final String? handoffReason;

  @override
  List<Object?> get props => [content, products, needsStaff, handoffReason];
}

/// Cài đặt trợ lý AI của cửa hàng.
class AiStoreSettings extends Equatable {
  const AiStoreSettings({
    required this.storeId,
    required this.autoReply,
    required this.aiEnabled,
    required this.autoReplyDelaySeconds,
  });

  final int storeId;
  final bool autoReply;

  /// Máy chủ đã có khoá AI hay chưa.
  final bool aiEnabled;
  final int autoReplyDelaySeconds;

  @override
  List<Object?> get props => [storeId, autoReply, aiEnabled, autoReplyDelaySeconds];
}

/// Nhận xét báo cáo của một kỳ (BE `ReportInsightResponse`).
class ReportInsight extends Equatable {
  const ReportInsight({
    required this.summary,
    this.highlights = const [],
    this.actions = const [],
    this.ai = false,
    this.notice,
  });

  final String summary;
  final List<String> highlights;
  final List<String> actions;

  /// true = mô hình AI viết; false = nhận xét tự động theo số liệu.
  final bool ai;

  /// Lý do dùng nhận xét tự động (chưa bật AI, AI bận, hỏi quá nhiều).
  final String? notice;

  @override
  List<Object?> get props => [summary, highlights, actions, ai, notice];
}

/// Bản nháp do AI soạn cho người của cửa hàng sửa rồi mới gửi (BE `AiDraftResponse`): phản hồi đánh giá, trả lời câu hỏi.
class AiDraft extends Equatable {
  const AiDraft({required this.text, this.ai = false, this.notice});

  final String text;

  /// true = mô hình AI viết; false = mẫu soạn sẵn.
  final bool ai;

  /// Lý do dùng mẫu soạn sẵn.
  final String? notice;

  @override
  List<Object?> get props => [text, ai, notice];
}

/// "Khách nói gì": tóm tắt đánh giá của một sản phẩm do AI viết (BE `ReviewDigestResponse`).
class ReviewDigest extends Equatable {
  const ReviewDigest({
    required this.summary,
    this.pros = const [],
    this.cons = const [],
    this.basedOn = 0,
    this.upToDate = true,
  });

  final String summary;
  final List<String> pros;
  final List<String> cons;

  /// Số đánh giá có nhận xét đã đọc.
  final int basedOn;

  /// false = chưa tính các đánh giá mới nhất.
  final bool upToDate;

  @override
  List<Object?> get props => [summary, pros, cons, basedOn, upToDate];
}

/// Bản nháp mô tả sản phẩm (BE `ProductDescriptionResponse`).
class ProductDescriptionDraft extends Equatable {
  const ProductDescriptionDraft({required this.description, this.ai = false, this.notice});

  final String description;
  final bool ai;
  final String? notice;

  @override
  List<Object?> get props => [description, ai, notice];
}

/// Một lượt của trợ lý mua sắm, giữ trên máy (máy chủ không lưu).
class AiTurn extends Equatable {
  const AiTurn({required this.fromUser, required this.content, this.products = const [], this.failed = false});

  final bool fromUser;
  final String content;
  final List<ChatProduct> products;
  final bool failed;

  @override
  List<Object?> get props => [fromUser, content, products, failed];
}
