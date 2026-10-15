import 'package:flutter_skeleton/core/bloc/load_state.dart';
import 'package:flutter_skeleton/core/network/paged.dart';
import 'package:flutter_skeleton/core/storage/app_preferences.dart';
import 'package:flutter_skeleton/features/home/data/models/product_response.dart';
import 'package:flutter_skeleton/features/search/data/search_data.dart';
import 'package:flutter_skeleton/features/search/domain/search.dart';
import 'package:flutter_skeleton/features/search/presentation/search_cubits.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeRepository implements SearchRepository {
  final queries = <Map<String, dynamic>>[];

  @override
  Future<Paged<ProductResponse>> search(SearchQuery query, {required int page, required int size}) async {
    queries.add(query.toJson(page: page, size: size));
    return Paged(
      items: [ProductResponse.fromJson({'id': page * 10 + 1, 'name': 'Giay', 'basePrice': 100})],
      page: page,
      size: size,
      totalElements: 25,
      totalPages: 2,
    );
  }
}

void main() {
  test('truy vấn chỉ gửi phần có giá trị; sắp xếp khớp tham số BE', () {
    const empty = SearchQuery();
    expect(empty.isEmpty, isTrue);
    expect(empty.toJson(page: 0, size: 20), {'page': 0, 'sizePage': 20});
    expect(const SearchQuery(showAll: true).isEmpty, isFalse);

    final q = const SearchQuery(keyword: '  giay  ')
        .copyWith(categoryId: () => 3, categoryName: () => 'Giay', maxPrice: () => 500000, sort: SearchSort.priceDesc);
    expect(q.filterCount, 2);
    expect(q.toJson(page: 1, size: 20), {
      'keyword': 'giay',
      'categoryId': 3,
      'maxPrice': 500000,
      'sortBy': 'price',
      'sortDir': 'desc',
      'page': 1,
      'sizePage': 20,
    });
    expect(q.copyWith(categoryId: () => null).filterCount, 1, reason: 'gỡ danh mục, còn khoảng giá');
  });

  test('ô tìm trống thì không gọi BE; tìm xong cuộn thêm trang sau', () async {
    final repo = _FakeRepository();
    final cubit = SearchResultsCubit(repo);
    await cubit.apply(const SearchQuery());
    expect(repo.queries, isEmpty);

    await cubit.apply(const SearchQuery(keyword: 'giay'));
    expect(cubit.state.status, ViewStatus.success);
    expect(cubit.state.total, 25);
    expect(cubit.state.hasMore, isTrue);
    await cubit.loadMore();
    expect(cubit.state.items.length, 2);
    expect(repo.queries.last['page'], 1);
    await cubit.close();
  });

  test('lịch sử tìm: mới nhất lên đầu, không trùng, tối đa 10', () async {
    SharedPreferences.setMockInitialValues({});
    final store = SearchHistoryStore(AppPreferences(await SharedPreferences.getInstance()));
    final cubit = SearchHistoryCubit(store);
    await cubit.add('giay');
    await cubit.add('ao');
    await cubit.add('GIAY');
    expect(cubit.state, ['GIAY', 'ao']);
    await cubit.add('   ');
    expect(cubit.state.length, 2);
    for (var i = 0; i < 12; i++) {
      await cubit.add('tu khoa $i');
    }
    expect(cubit.state.length, 10);
    expect(cubit.state.first, 'tu khoa 11');
    await cubit.remove('tu khoa 11');
    expect(cubit.state.first, 'tu khoa 10');
    await cubit.clear();
    expect(store.read(), isEmpty);
    await cubit.close();
  });
}
