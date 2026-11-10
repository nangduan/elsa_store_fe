part of 'supplier_cubit.dart';

enum SupplierStatus { initial, loading, success, failure }

extension SupplierStatusX on SupplierStatus {
  bool get isLoading => this == SupplierStatus.loading;
  bool get isSuccess => this == SupplierStatus.success;
  bool get isFailure => this == SupplierStatus.failure;
  bool get isInitial => this == SupplierStatus.initial;
}

@freezed
abstract class SupplierState with _$SupplierState {
  const factory SupplierState({
    @Default(SupplierStatus.initial) SupplierStatus status,
    @Default([]) List<SupplierResponse> suppliers,
    String? errorMessage,

    /// Lỗi khi tải danh sách (khác lỗi thao tác thêm / sửa / xoá): chưa có dữ liệu thì màn hiện component lỗi.
    AppException? loadError,
  }) = _Initial;
}
