import '../../../core/network/paged.dart';
import '../../home/data/models/product_response.dart';

/// Cách sắp xếp kết quả — khớp `sortBy` / `sortDir` của `POST /products/search`.
enum SearchSort {
  newest('Mới nhất', null, null),
  priceAsc('Giá thấp đến cao', 'price', 'asc'),
  priceDesc('Giá cao đến thấp', 'price', 'desc'),
  name('Tên từ A đến Z', 'name', 'asc');

  const SearchSort(this.label, this.sortBy, this.sortDir);

  final String label;
  final String? sortBy;
  final String? sortDir;
}

/// Một lần tìm: từ khoá và bộ lọc. [isEmpty] = chưa tìm gì (hiện lịch sử, gợi ý).
class SearchQuery {
  const SearchQuery({
    this.keyword = '',
    this.categoryId,
    this.categoryName,
    this.minPrice,
    this.maxPrice,
    this.sort = SearchSort.newest,
    this.showAll = false,
    this.storeId,
  });

  final String keyword;
  final int? categoryId;
  final String? categoryName;
  final double? minPrice;
  final double? maxPrice;
  final SearchSort sort;

  /// Xem toàn bộ sản phẩm (không từ khoá, không lọc) — "Xem tất cả" ở trang chủ.
  final bool showAll;

  /// Chỉ sản phẩm của một cửa hàng (trang cửa hàng).
  final int? storeId;

  bool get isEmpty => !showAll && keyword.trim().isEmpty && categoryId == null && minPrice == null && maxPrice == null;

  /// Số bộ lọc đang bật (không tính từ khoá và cách sắp xếp).
  int get filterCount => (categoryId == null ? 0 : 1) + (minPrice == null && maxPrice == null ? 0 : 1);

  SearchQuery copyWith({
    String? keyword,
    int? Function()? categoryId,
    String? Function()? categoryName,
    double? Function()? minPrice,
    double? Function()? maxPrice,
    SearchSort? sort,
    bool? showAll,
    int? Function()? storeId,
  }) =>
      SearchQuery(
        keyword: keyword ?? this.keyword,
        categoryId: categoryId == null ? this.categoryId : categoryId(),
        categoryName: categoryName == null ? this.categoryName : categoryName(),
        minPrice: minPrice == null ? this.minPrice : minPrice(),
        maxPrice: maxPrice == null ? this.maxPrice : maxPrice(),
        sort: sort ?? this.sort,
        showAll: showAll ?? this.showAll,
        storeId: storeId == null ? this.storeId : storeId(),
      );

  Map<String, dynamic> toJson({required int page, required int size}) {
    final term = keyword.trim();
    return {
      if (term.isNotEmpty) 'keyword': term,
      if (categoryId != null) 'categoryId': categoryId,
      if (storeId != null) 'storeId': storeId,
      if (minPrice != null) 'minPrice': minPrice,
      if (maxPrice != null) 'maxPrice': maxPrice,
      if (sort.sortBy != null) 'sortBy': sort.sortBy,
      if (sort.sortDir != null) 'sortDir': sort.sortDir,
      'page': page,
      'sizePage': size,
    };
  }
}

abstract interface class SearchRepository {
  Future<Paged<ProductResponse>> search(SearchQuery query, {required int page, required int size});
}

/// Lịch sử từ khoá đã tìm, lưu trên máy (không gửi lên BE).
abstract interface class SearchHistory {
  List<String> read();

  Future<List<String>> add(String keyword);

  Future<List<String>> remove(String keyword);

  Future<void> clear();
}
