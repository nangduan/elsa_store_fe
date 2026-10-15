import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bloc/paged_cubit.dart';
import '../../../core/network/paged.dart';
import '../../home/data/models/product_response.dart';
import '../domain/search.dart';

/// Kết quả tìm kiếm theo trang. Đổi từ khoá / bộ lọc / cách sắp xếp thì tải lại từ trang đầu.
@injectable
class SearchResultsCubit extends PagedCubit<ProductResponse> {
  SearchResultsCubit(this._repository) : super(pageSize: 20);

  final SearchRepository _repository;
  SearchQuery query = const SearchQuery();

  @override
  Future<Paged<ProductResponse>> fetch({required int page, required int size}) =>
      _repository.search(query, page: page, size: size);

  /// Áp truy vấn mới; truy vấn rỗng thì không gọi BE (màn hiện lịch sử / gợi ý).
  Future<void> apply(SearchQuery next) {
    query = next;
    if (next.isEmpty) {
      emit(PagedState<ProductResponse>());
      return Future.value();
    }
    return load();
  }
}

/// Lịch sử từ khoá đã tìm (lưu trên máy).
@injectable
class SearchHistoryCubit extends Cubit<List<String>> {
  SearchHistoryCubit(this._history) : super(_history.read());

  final SearchHistory _history;

  Future<void> add(String keyword) async => emit(await _history.add(keyword));

  Future<void> remove(String keyword) async => emit(await _history.remove(keyword));

  Future<void> clear() async {
    await _history.clear();
    emit(const []);
  }
}
