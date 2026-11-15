import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/bloc/safe_emit.dart';
import '../../../../core/network/app_exception.dart';
import '../../data/models/category_request.dart';
import '../../data/models/category_response.dart';
import '../../domain/usecases/create_category_use_case.dart';
import '../../domain/usecases/delete_category_use_case.dart';
import '../../domain/usecases/get_categories_use_case.dart';
import '../../domain/usecases/update_category_use_case.dart';

part 'category_state.dart';
part 'category_cubit.freezed.dart';

@injectable
class CategoryCubit extends Cubit<CategoryState> with SafeEmit<CategoryState> {
  final GetCategoriesUseCase _getCategories;
  final CreateCategoryUseCase _createCategory;
  final UpdateCategoryUseCase _updateCategory;
  final DeleteCategoryUseCase _deleteCategory;

  CategoryCubit(
    this._getCategories,
    this._createCategory,
    this._updateCategory,
    this._deleteCategory,
  ) : super(CategoryState());

  Future<void> load() async {
    emit(state.copyWith(status: CategoryStatus.loading));
    try {
      final items = await _getCategories();
      emit(state.copyWith(status: CategoryStatus.success, categories: items, loadError: null));
    } on AppException catch (e) {
      emit(state.copyWith(status: CategoryStatus.failure, errorMessage: e.message, loadError: e));
    }
  }

  /// Tạo / sửa / xoá trả kết quả để màn báo lỗi rõ (vd. tên trùng, còn danh mục con); thành công thì tải lại danh sách.
  Future<ActionResult<void>> create(CategoryRequest request) => _mutate(() => _createCategory(request));

  Future<ActionResult<void>> update(int id, CategoryRequest request) => _mutate(() => _updateCategory(id, request));

  Future<ActionResult<void>> remove(int id) => _mutate(() => _deleteCategory(id));

  Future<ActionResult<void>> _mutate(Future<Object?> Function() task) async {
    final result = await runAction(task);
    if (result.isSuccess) await load();
    return result.isSuccess ? const ActionResult<void>.success() : ActionResult<void>.failure(result.error!);
  }
}
