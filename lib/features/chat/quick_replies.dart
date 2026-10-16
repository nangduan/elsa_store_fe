import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../core/network/api_response.dart';
import '../../core/network/json_reader.dart';

part 'quick_replies.g.dart';

/// Số mẫu tối đa mỗi cửa hàng (BE chặn cùng giới hạn).
const maxQuickReplies = 30;

/// Câu trả lời nhanh: mẫu tin nhắn hay dùng của cửa hàng.
class QuickReply {
  const QuickReply({required this.id, required this.title, required this.content});

  final int id;
  final String title;
  final String content;
}

abstract interface class QuickReplyRepository {
  Future<List<QuickReply>> list();

  /// [id] null = tạo mới.
  Future<QuickReply> save({int? id, required String title, required String content});

  Future<void> delete(int id);
}

@RestApi()
abstract class QuickReplyApi {
  factory QuickReplyApi(Dio dio, {String? baseUrl}) = _QuickReplyApi;

  @GET('/chat/quick-replies')
  Future<ApiResponse> list();

  @POST('/chat/quick-replies')
  Future<ApiResponse> create(@Body() Map<String, dynamic> body);

  @PUT('/chat/quick-replies/{id}')
  Future<ApiResponse> update(@Path('id') int id, @Body() Map<String, dynamic> body);

  @DELETE('/chat/quick-replies/{id}')
  Future<ApiResponse> delete(@Path('id') int id);
}

@module
abstract class QuickReplyApiModule {
  @lazySingleton
  QuickReplyApi quickReplyApi(Dio dio) => QuickReplyApi(dio);
}

@LazySingleton(as: QuickReplyRepository)
class QuickReplyRepositoryImpl implements QuickReplyRepository {
  QuickReplyRepositoryImpl(this._api);

  final QuickReplyApi _api;

  static QuickReply fromJson(Json json) =>
      QuickReply(id: json.integer('id'), title: json.str('title'), content: json.str('content'));

  @override
  Future<List<QuickReply>> list() async => (await _api.list()).parseList(fromJson);

  @override
  Future<QuickReply> save({int? id, required String title, required String content}) async {
    final body = {'title': title.trim(), 'content': content.trim()};
    final response = id == null ? await _api.create(body) : await _api.update(id, body);
    return response.parse(fromJson);
  }

  @override
  Future<void> delete(int id) async => (await _api.delete(id)).ensureSuccess();
}
