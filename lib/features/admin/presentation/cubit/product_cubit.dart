import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/bloc/safe_emit.dart';
import '../../../../core/network/app_exception.dart';
import '../../../../core/utils/text_search.dart';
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

  /// Từ khoá ô tìm kiếm (lọc trên máy theo tên, danh mục, mô tả; không phân biệt dấu).
  final String query;

  const ProductState({
    this.status = ProductStatus.initial,
    this.products = const [],
    this.errorMessage,
    this.loadError,
    this.query = '',
  });

  List<ProductResponse> get visible => query.trim().isEmpty
      ? products
      : products.where((p) => TextSearch.matches(query, [p.name, p.categoryName, p.description])).toList();

  ProductState copyWith({
    ProductStatus? status,
    List<ProductResponse>? products,
    String? errorMessage,
    AppException? loadError,
    bool clearLoadError = false,
    String? query,
  }) {
    return ProductState(
      status: status ?? this.status,
      products: products ?? this.products,
      errorMessage: errorMessage ?? this.errorMessage,
      loadError: clearLoadError ? null : loadError ?? this.loadError,
      query: query ?? this.query,
    );
  }
}

@injectable
class ProductCubit extends Cubit<ProductState> with SafeEmit<ProductState> {
  final GetProductsUseCase _getProducts;
  final CreateProductUseCase _createProduct;
  final UpdateProductUseCase _updateProduct;
  final DeleteProductUseCase _deleteProduct;

  ProductCubit(
    this._getProducts,
    this._createProduct,
    this._updateProduct,
    this._deleteProduct,
  ) : super(const ProductState());

  void search(String query) => emit(state.copyWith(query: query));

  Future<void> load() async {
    emit(state.copyWith(status: ProductStatus.loading));
    try {
      final items = await _getProducts.call();
      emit(state.copyWith(status: ProductStatus.success, products: items, clearLoadError: true));
    } on AppException catch (e) {
      emit(
        state.copyWith(status: ProductStatus.failure, errorMessage: e.message, loadError: e),
      );
    }
  }

  Future<void> create(ProductRequest request) async {
    emit(state.copyWith(status: ProductStatus.loading));
    try {
      await _createProduct(request);
      await load();
    } on AppException catch (e) {
      emit(
        state.copyWith(status: ProductStatus.failure, errorMessage: e.message),
      );
    }
  }

  Future<void> update(int id, ProductRequest request) async {
    emit(state.copyWith(status: ProductStatus.loading));
    try {
      await _updateProduct(id, request);
      await load();
    } on AppException catch (e) {
      emit(
        state.copyWith(status: ProductStatus.failure, errorMessage: e.message),
      );
    }
  }

  Future<void> remove(int id) async {
    emit(state.copyWith(status: ProductStatus.loading));
    try {
      await _deleteProduct(id);
      await load();
    } on AppException catch (e) {
      emit(
        state.copyWith(status: ProductStatus.failure, errorMessage: e.message),
      );
    }
  }
}
