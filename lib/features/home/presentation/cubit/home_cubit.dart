import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/network/app_exception.dart';
import '../../data/models/category_response.dart';
import '../../data/models/product_response.dart';
import '../../domain/usecases/get_categories_use_case.dart';
import '../../domain/usecases/get_products_use_case.dart';

part 'home_state.dart';
part 'home_cubit.freezed.dart';

@injectable
class HomeCubit extends Cubit<HomeState> {
  final GetCategoriesUseCase _getCategories;
  final GetProductsUseCase _getProducts;

  HomeCubit(this._getCategories, this._getProducts) : super(HomeState());

  Future<void> load({int? categoryId}) async {
    emit(state.copyWith(status: HomeStatus.loading));
    try {
      final categories = await _getCategories();
      final products = await _getProducts(categoryId: categoryId);
      // Dải chip chỉ hiện danh mục gốc; chọn danh mục gốc thì BE trả cả sản phẩm của danh mục con.
      emit(
        state.copyWith(
          status: HomeStatus.success,
          categories: categories.roots,
          products: products,
        ),
      );
    } on AppException catch (e) {
      emit(state.copyWith(status: HomeStatus.failure, errorMessage: e.message));
    }
  }

  /// Đổi chip ngay và giữ nguyên trang (không hiện vòng tải toàn màn), để trang không nhảy về đầu khi chọn danh mục.
  Future<void> selectedCategory({int? categoryId}) async {
    emit(state.copyWith(selectedCategoryId: categoryId));
    try {
      final products = await _getProducts(categoryId: categoryId);
      // Đã bấm chip khác trong lúc chờ: bỏ kết quả cũ.
      if (state.selectedCategoryId != categoryId) return;
      emit(state.copyWith(status: HomeStatus.success, products: products));
    } on AppException catch (e) {
      emit(state.copyWith(status: HomeStatus.failure, errorMessage: e.message));
    }
  }
}
