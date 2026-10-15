import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/network/json_reader.dart';
import '../../../../core/network/paged.dart';
import '../../../../core/utils/image_file_picker.dart';
import '../../domain/entities/chat.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_api.dart';
import '../models/chat_models.dart';

@LazySingleton(as: ChatRepository)
class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl(this._api);

  final ChatApi _api;

  @override
  Future<Conversation> open(int storeId) async =>
      (await _api.open({'storeId': storeId})).parse(ConversationModel.fromJson);

  @override
  Future<Paged<Conversation>> mine({required int page, required int size}) async =>
      (await _api.mine(page, size)).parsePage(ConversationModel.fromJson);

  @override
  Future<Paged<Conversation>> inbox({required int page, required int size}) async =>
      (await _api.inbox(page, size)).parsePage(ConversationModel.fromJson);

  @override
  Future<int> unreadCount() async => (await _api.unreadCount()).parse((json) => json.integer('unread'));

  @override
  Future<Conversation> getById(int id) async => (await _api.getById(id)).parse(ConversationModel.fromJson);

  @override
  Future<List<ChatMessage>> messages(int conversationId, {int? beforeId, int size = 30}) async =>
      (await _api.messages(conversationId, beforeId, size)).parseList(ChatMessageModel.fromJson);

  @override
  Future<ChatMessage> send(
    int conversationId,
    String content, {
    List<int> productIds = const [],
    bool askAi = false,
  }) async =>
      (await _api.send(conversationId, {
        'content': content,
        if (productIds.isNotEmpty) 'productIds': productIds,
        if (askAi) 'askAi': true,
      }))
          .parse(ChatMessageModel.fromJson);

  @override
  Future<ChatMessage> sendImages(int conversationId, List<PickedImage> images, {String? caption}) async {
    final text = caption?.trim();
    return (await _api.sendImages(
      conversationId,
      [for (final image in images) MultipartFile.fromBytes(image.bytes, filename: image.name)],
      text == null || text.isEmpty ? null : text,
    ))
        .parse(ChatMessageModel.fromJson);
  }

  @override
  Future<Conversation> markRead(int conversationId) async =>
      (await _api.markRead(conversationId)).parse(ConversationModel.fromJson);
}
