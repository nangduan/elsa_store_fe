import '../../../../core/network/paged.dart';
import '../entities/chat.dart';

abstract interface class ChatRepository {
  /// Khách hàng mở (hoặc mở lại) cuộc trò chuyện với cửa hàng.
  Future<Conversation> open(int storeId);

  Future<Paged<Conversation>> mine({required int page, required int size});

  /// Hộp thư chung của cửa hàng người dùng làm việc.
  Future<Paged<Conversation>> inbox({required int page, required int size});

  Future<int> unreadCount();

  Future<Conversation> getById(int id);

  /// Mới nhất trước; truyền [beforeId] để tải tin cũ hơn.
  Future<List<ChatMessage>> messages(int conversationId, {int? beforeId, int size = 30});

  /// [askAi]: khách muốn trợ lý AI trả lời tin này ngay. [productIds]: sản phẩm đính kèm (tối đa 3).
  Future<ChatMessage> send(
    int conversationId,
    String content, {
    List<int> productIds = const [],
    bool askAi = false,
  });

  Future<Conversation> markRead(int conversationId);
}
