import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/bloc/paged_cubit.dart';
import '../../../core/network/paged.dart';
import '../domain/question.dart';

/// Hỏi đáp của một sản phẩm (trang sản phẩm hiện 3 câu đầu, màn "Hỏi đáp" hiện đủ); khách đặt / xoá câu của mình.
@injectable
class ProductQuestionsCubit extends PagedCubit<Question> {
  ProductQuestionsCubit(this._repository) : super(pageSize: 15);

  final QuestionRepository _repository;
  late int productId;

  ProductQuestionsCubit init(int productId) {
    this.productId = productId;
    return this;
  }

  @override
  Future<Paged<Question>> fetch({required int page, required int size}) =>
      _repository.productQuestions(productId, page: page, size: size);

  /// Câu vừa hỏi (chưa được trả lời) hiện ngay đầu danh sách cho người hỏi.
  Future<ActionResult<Question>> ask(String text) async {
    final result = await runAction(() => _repository.ask(productId, text));
    if (result.isSuccess && !isClosed) {
      emit(state.copyWith(items: [result.value!, ...state.items], total: state.total + 1));
    }
    return result;
  }

  Future<ActionResult<void>> delete(Question question) async {
    final result = await runAction(() => _repository.delete(question.id));
    if (result.isSuccess && !isClosed) {
      emit(state.copyWith(
        items: state.items.where((q) => q.id != question.id).toList(),
        total: state.total - 1,
      ));
    }
    return result;
  }
}

/// Câu hỏi về sản phẩm của cửa hàng (phía cửa hàng): mặc định chỉ câu chưa trả lời; trả lời / gỡ tại chỗ.
@injectable
class StoreQuestionsCubit extends PagedCubit<Question> {
  StoreQuestionsCubit(this._repository) : super(pageSize: 20);

  final QuestionRepository _repository;
  bool unanswered = true;

  @override
  Future<Paged<Question>> fetch({required int page, required int size}) =>
      _repository.storeQuestions(unanswered: unanswered, page: page, size: size);

  Future<void> filter({required bool unanswered}) {
    this.unanswered = unanswered;
    return load();
  }

  Future<ActionResult<Question>> answer(Question question, String text) async {
    final result = await runAction(() => _repository.answer(question.id, text));
    if (result.isSuccess && !isClosed) {
      final updated = result.value!;
      emit(state.copyWith(
        // Đang lọc "chưa trả lời" thì câu vừa trả lời rời khỏi danh sách.
        items: unanswered
            ? state.items.where((q) => q.id != question.id).toList()
            : [for (final q in state.items) q.id == question.id ? updated : q],
        total: unanswered ? state.total - 1 : state.total,
      ));
    }
    return result;
  }

  Future<ActionResult<void>> remove(Question question) async {
    final result = await runAction(() => _repository.delete(question.id));
    if (result.isSuccess && !isClosed) {
      emit(state.copyWith(
        items: state.items.where((q) => q.id != question.id).toList(),
        total: state.total - 1,
      ));
    }
    return result;
  }
}
