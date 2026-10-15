import 'package:injectable/injectable.dart';

import '../../../../core/network/paged.dart';
import '../entities/chat.dart';
import '../repositories/chat_repository.dart';
import '../../../../core/utils/image_file_picker.dart';

@injectable
class OpenConversation {
  const OpenConversation(this._repository);

  final ChatRepository _repository;

  Future<Conversation> call(int storeId) => _repository.open(storeId);
}

@injectable
class GetConversations {
  const GetConversations(this._repository);

  final ChatRepository _repository;

  /// Khách hàng: các cuộc trò chuyện của mình. Phía cửa hàng: hộp thư chung của cửa hàng.
  Future<Paged<Conversation>> call({required bool asCustomer, required int page, required int size}) =>
      asCustomer ? _repository.mine(page: page, size: size) : _repository.inbox(page: page, size: size);
}

@injectable
class GetConversation {
  const GetConversation(this._repository);

  final ChatRepository _repository;

  Future<Conversation> call(int id) => _repository.getById(id);
}

@injectable
class GetChatMessages {
  const GetChatMessages(this._repository);

  final ChatRepository _repository;

  Future<List<ChatMessage>> call(int conversationId, {int? beforeId, int size = 30}) =>
      _repository.messages(conversationId, beforeId: beforeId, size: size);
}

@injectable
class SendChatMessage {
  const SendChatMessage(this._repository);

  final ChatRepository _repository;

  Future<ChatMessage> call(
    int conversationId,
    String content, {
    List<int> productIds = const [],
    bool askAi = false,
  }) =>
      _repository.send(conversationId, content.trim(), productIds: productIds, askAi: askAi);

  /// Gửi ảnh thành một tin (chú thích tuỳ chọn).
  Future<ChatMessage> images(int conversationId, List<PickedImage> images, {String? caption}) =>
      _repository.sendImages(conversationId, images, caption: caption);
}

@injectable
class MarkConversationRead {
  const MarkConversationRead(this._repository);

  final ChatRepository _repository;

  Future<Conversation> call(int conversationId) => _repository.markRead(conversationId);
}

@injectable
class GetChatUnreadCount {
  const GetChatUnreadCount(this._repository);

  final ChatRepository _repository;

  Future<int> call() => _repository.unreadCount();
}
