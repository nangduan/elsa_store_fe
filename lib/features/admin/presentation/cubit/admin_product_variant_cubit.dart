import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/bloc/safe_emit.dart';
import '../../../../core/network/app_exception.dart';
import '../../data/models/product_variant_request.dart';
import '../../../product/data/models/product_variant_response.dart';
import '../../domain/usecases/create_product_variant_use_case.dart';
import '../../domain/usecases/delete_product_variant_use_case.dart';
import '../../domain/usecases/get_admin_product_variants_use_case.dart';
import '../../domain/usecases/update_product_variant_use_case.dart';

enum AdminProductVariantStatus { initial, loading, success, failure }

extension AdminProductVariantStatusX on AdminProductVariantStatus {
  bool get isLoading => this == AdminProductVariantStatus.loading;
  bool get isSuccess => this == AdminProductVariantStatus.success;
  bool get isFailure => this == AdminProductVariantStatus.failure;
  bool get isInitial => this == AdminProductVariantStatus.initial;
}

class AdminProductVariantState {
  final AdminProductVariantStatus status;
  final List<ProductVariantResponse> variants;
  final String? errorMessage;

  /// Lỗi khi tải danh sách (khác lỗi thao tác thêm / sửa / xoá): chưa có dữ liệu thì màn hiện component lỗi.
  final AppException? loadError;

  const AdminProductVariantState({
    this.status = AdminProductVariantStatus.initial,
    this.variants = const [],
    this.errorMessage,
    this.loadError,
  });

  AdminProductVariantState copyWith({
    AdminProductVariantStatus? status,
    List<ProductVariantResponse>? variants,
    String? errorMessage,
    AppException? loadError,
    bool clearLoadError = false,
  }) {
    return AdminProductVariantState(
      status: status ?? this.status,
      variants: variants ?? this.variants,
      errorMessage: errorMessage ?? this.errorMessage,
      loadError: clearLoadError ? null : loadError ?? this.loadError,
    );
  }
}

@injectable
class AdminProductVariantCubit extends Cubit<AdminProductVariantState> with SafeEmit<AdminProductVariantState> {
  final GetAdminProductVariantsUseCase _getVariants;
  final CreateProductVariantUseCase _createVariant;
  final UpdateProductVariantUseCase _updateVariant;
  final DeleteProductVariantUseCase _deleteVariant;
  int? _productId;

  AdminProductVariantCubit(
    this._getVariants,
    this._createVariant,
    this._updateVariant,
    this._deleteVariant,
  ) : super(const AdminProductVariantState());

  Future<void> load(int? productId) async {
    if (productId == null) {
      emit(
        state.copyWith(
          status: AdminProductVariantStatus.failure,
          errorMessage: 'Missing product id',
        ),
      );
      return;
    }

    _productId = productId;
    emit(state.copyWith(status: AdminProductVariantStatus.loading));
    try {
      final variants = await _getVariants(productId);
      emit(
        state.copyWith(
          status: AdminProductVariantStatus.success,
          variants: variants,
          clearLoadError: true,
        ),
      );
    } on AppException catch (e) {
      emit(
        state.copyWith(
          status: AdminProductVariantStatus.failure,
          errorMessage: e.message,
          loadError: e,
        ),
      );
    }
  }

  /// Nút "Tải lại" khi tải danh sách lỗi.
  Future<void> reload() => load(_productId);

  Future<void> create(ProductVariantRequest request) async {
    emit(state.copyWith(status: AdminProductVariantStatus.loading));
    try {
      await _createVariant(request);
      await load(_productId);
    } on AppException catch (e) {
      emit(
        state.copyWith(
          status: AdminProductVariantStatus.failure,
          errorMessage: e.message,
        ),
      );
    }
  }

  Future<void> update(int id, ProductVariantRequest request) async {
    emit(state.copyWith(status: AdminProductVariantStatus.loading));
    try {
      await _updateVariant(id, request);
      await load(_productId);
    } on AppException catch (e) {
      emit(
        state.copyWith(
          status: AdminProductVariantStatus.failure,
          errorMessage: e.message,
        ),
      );
    }
  }

  Future<void> remove(int id) async {
    emit(state.copyWith(status: AdminProductVariantStatus.loading));
    try {
      await _deleteVariant(id);
      await load(_productId);
    } on AppException catch (e) {
      emit(
        state.copyWith(
          status: AdminProductVariantStatus.failure,
          errorMessage: e.message,
        ),
      );
    }
  }
}
