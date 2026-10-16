import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../core/network/api_response.dart';
import '../../../core/network/json_reader.dart';
import '../../../core/network/paged.dart';
import '../domain/question.dart';

part 'question_data.g.dart';

@RestApi()
abstract class QuestionApi {
  factory QuestionApi(Dio dio, {String? baseUrl}) = _QuestionApi;

  @GET('/products/{id}/questions')
  Future<ApiResponse> productQuestions(@Path('id') int productId, @Query('page') int page, @Query('size') int size);

  @POST('/products/{id}/questions')
  Future<ApiResponse> ask(@Path('id') int productId, @Body() Map<String, dynamic> body);

  @DELETE('/questions/{id}')
  Future<ApiResponse> delete(@Path('id') int questionId);

  @GET('/questions/store')
  Future<ApiResponse> storeQuestions(
    @Query('unanswered') bool unanswered,
    @Query('page') int page,
    @Query('size') int size,
  );

  @PUT('/questions/{id}/answer')
  Future<ApiResponse> answer(@Path('id') int questionId, @Body() Map<String, dynamic> body);
}

@module
abstract class QuestionApiModule {
  @lazySingleton
  QuestionApi questionApi(Dio dio) => QuestionApi(dio);
}

abstract final class QuestionModels {
  static Question question(Json json) => Question(
        id: json.integer('id'),
        productId: json.integer('productId'),
        productName: json.strOrNull('productName'),
        productImageUrl: json.strOrNull('productImageUrl'),
        question: json.str('question'),
        askerName: json.strOrNull('askerName'),
        askerAvatarUrl: json.strOrNull('askerAvatarUrl'),
        createdAt: json.dateTime('createdAt'),
        answer: json.strOrNull('answer'),
        answeredAt: json.dateTime('answeredAt'),
        storeName: json.strOrNull('storeName'),
        mine: json.flag('mine'),
      );
}

@LazySingleton(as: QuestionRepository)
class QuestionRepositoryImpl implements QuestionRepository {
  QuestionRepositoryImpl(this._api);

  final QuestionApi _api;

  @override
  Future<Paged<Question>> productQuestions(int productId, {required int page, required int size}) async =>
      (await _api.productQuestions(productId, page, size)).parsePage(QuestionModels.question);

  @override
  Future<Question> ask(int productId, String question) async =>
      (await _api.ask(productId, {'question': question.trim()})).parse(QuestionModels.question);

  @override
  Future<void> delete(int questionId) async => (await _api.delete(questionId)).ensureSuccess();

  @override
  Future<Paged<Question>> storeQuestions({bool unanswered = true, required int page, required int size}) async =>
      (await _api.storeQuestions(unanswered, page, size)).parsePage(QuestionModels.question);

  @override
  Future<Question> answer(int questionId, String answer) async =>
      (await _api.answer(questionId, {'answer': answer.trim()})).parse(QuestionModels.question);
}
