import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../core/network/api_response.dart';
import '../../../core/network/json_reader.dart';
import '../../../core/network/paged.dart';
import '../../../core/storage/app_preferences.dart';
import '../../home/data/models/product_response.dart';
import '../domain/search.dart';

part 'search_data.g.dart';

@RestApi()
abstract class SearchApi {
  factory SearchApi(Dio dio, {String? baseUrl}) = _SearchApi;

  /// Công khai: chỉ sản phẩm đang bán của cửa hàng đã duyệt; kèm giá khuyến mãi và tình trạng còn hàng.
  @POST('/products/search')
  Future<ApiResponse> search(@Body() Map<String, dynamic> body);

  /// Công khai: gợi ý khi gõ (tên sản phẩm, cửa hàng).
  @GET('/search/suggestions')
  Future<ApiResponse> suggestions(@Query('keyword') String keyword, @Query('size') int size);
}

@module
abstract class SearchApiModule {
  @lazySingleton
  SearchApi searchApi(Dio dio) => SearchApi(dio);
}

@LazySingleton(as: SearchRepository)
class SearchRepositoryImpl implements SearchRepository {
  SearchRepositoryImpl(this._api);

  final SearchApi _api;

  @override
  Future<Paged<ProductResponse>> search(SearchQuery query, {required int page, required int size}) async =>
      (await _api.search(query.toJson(page: page, size: size))).parsePage(ProductResponse.fromJson);
}

@LazySingleton(as: SearchSuggestionRepository)
class SearchSuggestionRepositoryImpl implements SearchSuggestionRepository {
  SearchSuggestionRepositoryImpl(this._api);

  final SearchApi _api;

  @override
  Future<SearchSuggestions> suggestions(String keyword) async {
    final json = (await _api.suggestions(keyword.trim(), 8)).json;
    return SearchSuggestions(
      keywords: json.strings('keywords'),
      stores: json.listOf(
        'stores',
        (s) => StoreSuggestion(id: s.integer('id'), name: s.str('name'), imageUrl: s.strOrNull('imageUrl')),
      ),
    );
  }
}

@LazySingleton(as: SearchHistory)
class SearchHistoryStore implements SearchHistory {
  SearchHistoryStore(this._prefs);

  static const _key = 'search.history';
  static const max = 10;

  final AppPreferences _prefs;

  @override
  List<String> read() => _prefs.getStringList(_key);

  /// Mới nhất lên đầu, không trùng (không phân biệt hoa thường), tối đa [max] mục.
  @override
  Future<List<String>> add(String keyword) async {
    final term = keyword.trim();
    if (term.isEmpty) return read();
    final next = [term, ...read().where((e) => e.toLowerCase() != term.toLowerCase())].take(max).toList();
    await _prefs.setStringList(_key, next);
    return next;
  }

  @override
  Future<List<String>> remove(String keyword) async {
    final next = read().where((e) => e != keyword).toList();
    await _prefs.setStringList(_key, next);
    return next;
  }

  @override
  Future<void> clear() => _prefs.remove(_key);
}
