import '../../../../core/enums/app_enums.dart';
import '../../../../core/network/json_reader.dart';
import '../../domain/entities/chat.dart';

/// JSON `ChatProductResponse` ↔ [ChatProduct].
abstract final class ChatProductModel {
  static ChatProduct fromJson(Json json) => ChatProduct(
        id: json.integer('id'),
        name: json.str('name'),
        imageUrl: json.strOrNull('imageUrl'),
        price: json['price'] is num ? json.decimal('price') : null,
        categoryName: json.strOrNull('categoryName'),
        storeId: json.intOrNull('storeId'),
        storeName: json.strOrNull('storeName'),
        available: json.flag('available', true),
      );
}

/// JSON `ConversationResponse` ↔ [Conversation].
abstract final class ConversationModel {
  static Conversation fromJson(Json json) {
    final lastSender = json.strOrNull('lastSenderSide');
    return Conversation(
      id: json.integer('id'),
      storeId: json.integer('storeId'),
      storeName: json.str('storeName'),
      storeAddress: json.str('storeAddress'),
      storePhone: json.str('storePhone'),
      storeImageUrl: json.strOrNull('storeImageUrl'),
      customerId: json.integer('customerId'),
      customerName: json.str('customerName'),
      customerAvatarUrl: json.strOrNull('customerAvatarUrl'),
      customerPhone: json.str('customerPhone'),
      lastMessage: json.str('lastMessage'),
      lastSenderSide: lastSender == null ? null : ChatSide.parse(lastSender),
      lastMessageAt: json.dateTime('lastMessageAt'),
      mySide: ChatSide.parse(json.strOrNull('mySide')),
      unread: json.integer('unread'),
      needsStaff: json.flag('needsStaff'),
      handoffReason: json.strOrNull('handoffReason'),
    );
  }
}

/// JSON `ChatMessageResponse` ↔ [ChatMessage].
abstract final class ChatMessageModel {
  static ChatMessage fromJson(Json json) => ChatMessage(
        id: json.integer('id'),
        conversationId: json.integer('conversationId'),
        senderSide: ChatSide.parse(json.strOrNull('senderSide')),
        senderUserId: json.intOrNull('senderUserId'),
        senderName: json.str('senderName'),
        senderRole: json.strOrNull('senderRole') == null ? null : Role.fromString(json.strOrNull('senderRole')),
        content: json.str('content'),
        sentAt: json.dateTime('createdAt') ?? DateTime.now(),
        aiGenerated: json.flag('aiGenerated'),
        products: json.listOf('products', ChatProductModel.fromJson),
        images: json.strings('images'),
      );
}

/// Khung sự kiện WebSocket: `{type, conversation?, message?}`. Loại lạ (PONG…) → `null`.
abstract final class ChatEventModel {
  static ChatEvent? fromJson(Json json) {
    final type = switch (json.strOrNull('type')) {
      'CONNECTED' => ChatEventType.connected,
      'MESSAGE' => ChatEventType.message,
      'READ' => ChatEventType.read,
      _ => null,
    };
    if (type == null) return null;
    final conversation = json.obj('conversation');
    final message = json.obj('message');
    return ChatEvent(
      type: type,
      conversation: conversation == null ? null : ConversationModel.fromJson(conversation),
      message: message == null ? null : ChatMessageModel.fromJson(message),
    );
  }
}
