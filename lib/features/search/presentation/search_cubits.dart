import 'dart:async';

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

/// Gợi ý khi gõ: chờ [debounce] sau lần gõ cuối mới gọi BE; kết quả của chữ cũ đến muộn thì bỏ.
@injectable
class SearchSuggestionsCubit extends Cubit<SearchSuggestions> {
  SearchSuggestionsCubit(this._repository) : super(SearchSuggestions.empty);

  static const debounce = Duration(milliseconds: 300);
  static const minLength = 2;

  final SearchSuggestionRepository _repository;
  Timer? _timer;
  String _latest = '';

  void typing(String text) {
    final term = text.trim();
    _latest = term;
    _timer?.cancel();
    if (term.length < minLength) {
      emit(SearchSuggestions.empty);
      return;
    }
    _timer = Timer(debounce, () async {
      try {
        final result = await _repository.suggestions(term);
        if (!isClosed && term == _latest) emit(result);
      } catch (_) {
        // Gợi ý chỉ để tiện; lỗi mạng thì thôi, người dùng vẫn bấm tìm được.
      }
    });
  }

  void clear() {
    _timer?.cancel();
    _latest = '';
    emit(SearchSuggestions.empty);
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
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
