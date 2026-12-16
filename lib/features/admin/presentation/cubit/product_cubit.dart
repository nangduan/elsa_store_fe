import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/bloc/safe_emit.dart';
import '../../../../core/network/app_exception.dart';
import '../../data/models/product_request.dart';
import '../../data/models/product_response.dart';
import '../../domain/usecases/create_product_use_case.dart';
import '../../domain/usecases/delete_product_use_case.dart';
import '../../domain/usecases/get_products_use_case.dart';
import '../../domain/usecases/update_product_use_case.dart';

enum ProductStatus { initial, loading, success, failure }

extension ProductStatusX on ProductStatus {
  bool get isLoading => this == ProductStatus.loading;
  bool get isSuccess => this == ProductStatus.success;
  bool get isFailure => this == ProductStatus.failure;
  bool get isInitial => this == ProductStatus.initial;
}

class ProductState {
  final ProductStatus status;
  final List<ProductResponse> products;
  final String? errorMessage;

  /// Lỗi khi tải danh sách (khác lỗi thao tác thêm / sửa / xoá): chưa có dữ liệu thì màn hiện component lỗi.
  final AppException? loadError;

  /// Từ khoá ô tìm kiếm: máy chủ tìm theo tên, danh mục, mô tả (không phân biệt hoa thường, không phân biệt dấu).
  final String query;

  /// Trang đã tải gần nhất (từ 0), tổng số sản phẩm khớp, còn trang sau không, đang tải thêm không.
  final int page;
  final int total;
  final bool hasMore;
  final bool loadingMore;

  const ProductState({
    this.status = ProductStatus.initial,
    this.products = const [],
    this.errorMessage,
    this.loadError,
    this.query = '',
    this.page = 0,
    this.total = 0,
    this.hasMore = false,
    this.loadingMore = false,
  });

  /// Máy chủ đã lọc theo [query]: danh sách đang hiện chính là các trang đã tải.
  List<ProductResponse> get visible => products;

  ProductState copyWith({
    ProductStatus? status,
    List<ProductResponse>? products,
    String? errorMessage,
    AppException? loadError,
    bool clearLoadError = false,
    String? query,
    int? page,
    int? total,
    bool? hasMore,
    bool? loadingMore,
  }) {
    return ProductState(
      status: status ?? this.status,
      products: products ?? this.products,
      errorMessage: errorMessage ?? this.errorMessage,
      loadError: clearLoadError ? null : loadError ?? this.loadError,
      query: query ?? this.query,
      page: page ?? this.page,
      total: total ?? this.total,
      hasMore: hasMore ?? this.hasMore,
      loadingMore: loadingMore ?? this.loadingMore,
    );
  }
}

@injectable
class ProductCubit extends Cubit<ProductState> with SafeEmit<ProductState> {
  final GetProductsUseCase _getProducts;
  final CreateProductUseCase _createProduct;
  final UpdateProductUseCase _updateProduct;
  final DeleteProductUseCase _deleteProduct;

  ProductCubit(this._getProducts, this._createProduct, this._updateProduct, this._deleteProduct)
    : super(const ProductState());

  static const pageSize = 20;
  Timer? _debounce;

  /// Gõ xong 350 ms mới tìm (trên máy chủ), để không gọi API theo từng ký tự.
  void search(String query) {
    emit(state.copyWith(query: query));
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), load);
  }

  /// Tải lại từ trang đầu với từ khoá đang có.
  Future<void> load() async {
    final query = state.query;
    emit(state.copyWith(status: ProductStatus.loading));
    try {
      final result = await _getProducts.page(keyword: query, page: 0, size: pageSize);
      if (state.query != query) return; // đã gõ từ khoá khác trong lúc chờ
      emit(
        state.copyWith(
          status: ProductStatus.success,
          products: result.items,
          page: result.page,
          total: result.totalElements,
          hasMore: result.hasMore,
          clearLoadError: true,
        ),
      );
    } on AppException catch (e) {
      emit(state.copyWith(status: ProductStatus.failure, errorMessage: e.message, loadError: e));
    }
  }

  /// Cuộn gần cuối danh sách: nối trang kế tiếp.
  Future<void> loadMore() async {
    if (!state.hasMore || state.loadingMore || state.status.isLoading) return;
    final query = state.query;
    emit(state.copyWith(loadingMore: true));
    try {
      final result = await _getProducts.page(keyword: query, page: state.page + 1, size: pageSize);
      if (state.query != query) return;
      emit(
        state.copyWith(
          products: [...state.products, ...result.items],
          page: result.page,
          total: result.totalElements,
          hasMore: result.hasMore,
          loadingMore: false,
        ),
      );
    } on AppException catch (e) {
      emit(state.copyWith(loadingMore: false, errorMessage: e.message));
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }

  Future<void> create(ProductRequest request) async {
    emit(state.copyWith(status: ProductStatus.loading));
    try {
      await _createProduct(request);
      await load();
    } on AppException catch (e) {
      emit(state.copyWith(status: ProductStatus.failure, errorMessage: e.message));
    }
  }

  Future<void> update(int id, ProductRequest request) async {
    emit(state.copyWith(status: ProductStatus.loading));
    try {
      await _updateProduct(id, request);
      await load();
    } on AppException catch (e) {
      emit(state.copyWith(status: ProductStatus.failure, errorMessage: e.message));
    }
  }

  Future<void> remove(int id) async {
    emit(state.copyWith(status: ProductStatus.loading));
    try {
      await _deleteProduct(id);
      await load();
    } on AppException catch (e) {
      emit(state.copyWith(status: ProductStatus.failure, errorMessage: e.message));
    }
  }
}
