import '../../../core/network/paged.dart';

/// Số câu chưa được trả lời một khách được treo cho mỗi sản phẩm (BE chặn cùng giới hạn).
const maxPendingQuestions = 3;

/// Câu hỏi của khách về một sản phẩm và câu trả lời của cửa hàng.
class Question {
  const Question({
    required this.id,
    required this.productId,
    required this.question,
    this.productName,
    this.productImageUrl,
    this.askerName,
    this.askerAvatarUrl,
    this.createdAt,
    this.answer,
    this.answeredAt,
    this.storeName,
    this.mine = false,
  });

  final int id;
  final int productId;
  final String? productName;
  final String? productImageUrl;
  final String question;

  /// Tên đăng nhập người hỏi, đã che bớt.
  final String? askerName;
  final String? askerAvatarUrl;
  final DateTime? createdAt;

  /// `null` = cửa hàng chưa trả lời (chỉ người hỏi và cửa hàng thấy câu này).
  final String? answer;
  final DateTime? answeredAt;
  final String? storeName;

  /// Câu hỏi của chính người đang xem.
  final bool mine;

  bool get answered => (answer ?? '').isNotEmpty;
}

abstract interface class QuestionRepository {
  /// Câu đã trả lời và câu của chính người xem, mới nhất trước.
  Future<Paged<Question>> productQuestions(int productId, {required int page, required int size});

  Future<Question> ask(int productId, String question);

  Future<void> delete(int questionId);

  /// Phía cửa hàng; [unanswered] = chỉ câu chưa trả lời.
  Future<Paged<Question>> storeQuestions({bool unanswered = true, required int page, required int size});

  Future<Question> answer(int questionId, String answer);
}
