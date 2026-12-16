import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/bloc/safe_emit.dart';
import '../../../../core/network/app_exception.dart';
import '../../data/models/category_response.dart';
import '../../data/models/product_response.dart';
import '../../domain/usecases/get_categories_use_case.dart';
import '../../domain/usecases/get_products_use_case.dart';

part 'home_state.dart';
part 'home_cubit.freezed.dart';

@injectable
class HomeCubit extends Cubit<HomeState> with SafeEmit<HomeState> {
  final GetCategoriesUseCase _getCategories;
  final GetProductsUseCase _getProducts;

  HomeCubit(this._getCategories, this._getProducts) : super(HomeState());

  /// Số sản phẩm mỗi trang của khối "Hàng mới".
  static const pageSize = 20;

  Future<void> load({int? categoryId}) async {
    emit(state.copyWith(status: HomeStatus.loading));
    try {
      final categories = await _getCategories();
      final first = await _getProducts.page(categoryId: categoryId, page: 0, size: pageSize);
      // Dải chip chỉ hiện danh mục gốc; chọn danh mục gốc thì BE trả cả sản phẩm của danh mục con.
      emit(
        state.copyWith(
          status: HomeStatus.success,
          categories: categories.roots,
          products: first.items,
          page: first.page,
          hasMore: first.hasMore,
          loadError: null,
          productsError: null,
        ),
      );
    } on AppException catch (e) {
      emit(state.copyWith(status: HomeStatus.failure, loadError: e));
    }
  }

  /// Nút "Tải lại" của trang lỗi: tải lại cả trang, giữ danh mục đang chọn.
  Future<void> retry() => load(categoryId: state.selectedCategoryId);

  /// Làm mới tại chỗ (kéo xuống, nút "Tải lại" của khối sản phẩm): tải lại danh mục và sản phẩm của chip đang chọn,
  /// không hiện vòng tải toàn màn. Lỗi thì khối sản phẩm hiện component lỗi.
  Future<void> refresh() async {
    final categoryId = state.selectedCategoryId;
    emit(state.copyWith(productsError: null));
    try {
      final categories = await _getCategories();
      final first = await _getProducts.page(categoryId: categoryId, page: 0, size: pageSize);
      if (state.selectedCategoryId != categoryId) return;
      emit(state.copyWith(
        status: HomeStatus.success,
        categories: categories.roots,
        products: first.items,
        page: first.page,
        hasMore: first.hasMore,
      ));
    } on AppException catch (e) {
      if (state.selectedCategoryId != categoryId) return;
      emit(state.copyWith(products: const [], hasMore: false, productsError: e));
    }
  }

  /// Đổi chip ngay và giữ nguyên trang (không hiện vòng tải toàn màn), để trang không nhảy về đầu khi chọn danh mục.
  Future<void> selectedCategory({int? categoryId}) async {
    emit(state.copyWith(selectedCategoryId: categoryId, productsError: null));
    try {
      final first = await _getProducts.page(categoryId: categoryId, page: 0, size: pageSize);
      // Đã bấm chip khác trong lúc chờ: bỏ kết quả cũ.
      if (state.selectedCategoryId != categoryId) return;
      emit(state.copyWith(
        status: HomeStatus.success,
        products: first.items,
        page: first.page,
        hasMore: first.hasMore,
      ));
    } on AppException catch (e) {
      if (state.selectedCategoryId != categoryId) return;
      // Trang đã hiện được thì chỉ báo lỗi ở khối sản phẩm; chưa hiện được gì (kéo làm mới khi đang lỗi) thì lỗi cả trang.
      emit(state.status == HomeStatus.success
          ? state.copyWith(products: const [], hasMore: false, productsError: e)
          : state.copyWith(status: HomeStatus.failure, loadError: e));
    }
  }

  /// Cuộn gần cuối trang chủ: nối trang sản phẩm kế tiếp của chip đang chọn.
  Future<void> loadMore() async {
    if (!state.hasMore || state.loadingMore || !state.status.isSuccess) return;
    final categoryId = state.selectedCategoryId;
    emit(state.copyWith(loadingMore: true));
    try {
      final next = await _getProducts.page(categoryId: categoryId, page: state.page + 1, size: pageSize);
      if (state.selectedCategoryId != categoryId) return;
      emit(state.copyWith(
        products: [...state.products, ...next.items],
        page: next.page,
        hasMore: next.hasMore,
        loadingMore: false,
      ));
    } on AppException {
      emit(state.copyWith(loadingMore: false));
    }
  }
}
