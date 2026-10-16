import 'package:equatable/equatable.dart';

import '../../../../core/enums/app_enums.dart';

/// Sản phẩm đính kèm tin nhắn: đủ để vẽ một thẻ và mở trang chi tiết sản phẩm.
class ChatProduct extends Equatable {
  const ChatProduct({
    required this.id,
    required this.name,
    this.imageUrl,
    this.price,
    this.categoryName,
    this.storeId,
    this.storeName,
    this.available = true,
  });

  final int id;
  final String name;
  final String? imageUrl;
  final double? price;
  final String? categoryName;
  final int? storeId;
  final String? storeName;

  /// Sản phẩm đã bị ẩn hoặc ngừng bán sau khi tin được gửi.
  final bool available;

  @override
  List<Object?> get props => [id, name, imageUrl, price, categoryName, storeId, storeName, available];
}

/// Cuộc trò chuyện giữa một khách hàng và một cửa hàng, nhìn từ phía [mySide]:
/// [unread] là số tin phía bên kia gửi mà phía mình chưa mở.
class Conversation extends Equatable {
  const Conversation({
    required this.id,
    required this.storeId,
    required this.storeName,
    required this.customerId,
    required this.customerName,
    required this.mySide,
    this.storeAddress = '',
    this.storePhone = '',
    this.storeImageUrl,
    this.customerPhone = '',
    this.customerAvatarUrl,
    this.lastMessage = '',
    this.lastSenderSide,
    this.lastMessageAt,
    this.unread = 0,
    this.needsStaff = false,
    this.handoffReason,
  });

  final int id;
  final int storeId;
  final String storeName;
  final String storeAddress;
  final String storePhone;
  final String? storeImageUrl;
  final int customerId;
  final String customerName;
  final String customerPhone;

  /// Ảnh đại diện của khách (phía cửa hàng thấy).
  final String? customerAvatarUrl;
  final String lastMessage;
  final ChatSide? lastSenderSide;
  final DateTime? lastMessageAt;
  final ChatSide mySide;
  final int unread;

  /// Trợ lý AI đã chuyển cuộc này cho nhân viên (chỉ phía cửa hàng thấy).
  final bool needsStaff;
  final String? handoffReason;

  bool get isCustomerView => mySide == ChatSide.customer;

  /// Người ở đầu bên kia: khách thấy tên cửa hàng, cửa hàng thấy tên khách.
  String get counterpartName => isCustomerView ? storeName : customerName;

  bool get lastSentByMe => lastSenderSide == mySide;

  @override
  List<Object?> get props => [
        id,
        storeId,
        storeName,
        storeAddress,
        storePhone,
        storeImageUrl,
        customerId,
        customerName,
        customerPhone,
        customerAvatarUrl,
        lastMessage,
        lastSenderSide,
        lastMessageAt,
        mySide,
        unread,
        needsStaff,
        handoffReason,
      ];
}

class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderSide,
    required this.content,
    required this.sentAt,
    this.senderUserId,
    this.senderName = '',
    this.senderRole,
    this.aiGenerated = false,
    this.products = const [],
    this.images = const [],
  });

  final int id;
  final int conversationId;
  final ChatSide senderSide;
  final int? senderUserId;
  final String senderName;
  final Role? senderRole;
  final String content;
  final DateTime sentAt;

  /// Trợ lý AI trả lời thay cửa hàng (không có tài khoản gửi).
  final bool aiGenerated;
  final List<ChatProduct> products;

  /// Ảnh gửi kèm (đường dẫn `/uploads/chat/...`).
  final List<String> images;

  @override
  List<Object?> get props => [
        id,
        conversationId,
        senderSide,
        senderUserId,
        senderName,
        senderRole,
        content,
        sentAt,
        aiGenerated,
        products,
        images,
      ];
}

enum ChatEventType { connected, message, read }

/// Sự kiện đẩy qua WebSocket `/ws/chat`.
class ChatEvent extends Equatable {
  const ChatEvent({required this.type, this.conversation, this.message});

  final ChatEventType type;

  /// Cuộc trò chuyện sau thay đổi, nhìn từ phía người nhận sự kiện.
  final Conversation? conversation;
  final ChatMessage? message;

  @override
  List<Object?> get props => [type, conversation, message];
}
