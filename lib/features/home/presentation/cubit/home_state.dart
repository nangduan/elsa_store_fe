part of 'home_cubit.dart';

enum HomeStatus { initial, loading, success, failure }

extension HomeStatusX on HomeStatus {
  bool get isLoading => this == HomeStatus.loading;
  bool get isSuccess => this == HomeStatus.success;
  bool get isFailure => this == HomeStatus.failure;
  bool get isInitial => this == HomeStatus.initial;
}

@freezed
abstract class HomeState with _$HomeState {
  const factory HomeState({
    @Default(HomeStatus.initial) HomeStatus status,
    @Default([]) List<CategoryResponse> categories,
    @Default([]) List<ProductResponse> products,
    int? selectedCategoryId,

    /// Trang sản phẩm đã tải gần nhất (từ 0), còn trang sau không, đang tải thêm không.
    @Default(0) int page,
    @Default(false) bool hasMore,
    @Default(false) bool loadingMore,

    /// Lỗi lúc mở trang (chưa có gì để hiện): cả trang hiện component lỗi theo nhóm lỗi, có nút tải lại.
    AppException? loadError,

    /// Lỗi khi đổi danh mục: chỉ khối "Hàng mới" hiện lỗi, phần còn lại của trang giữ nguyên.
    AppException? productsError,
  }) = _Initial;
}
