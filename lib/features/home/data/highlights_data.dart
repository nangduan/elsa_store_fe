import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../core/network/api_response.dart';
import '../../../core/network/json_reader.dart';
import 'models/product_response.dart';

part 'highlights_data.g.dart';

/// Hai dải ở trang chủ lấy từ BE: sản phẩm đang giảm giá (giảm nhiều trước) và bán chạy.
class HomeHighlights {
  const HomeHighlights({this.onSale = const [], this.bestSellers = const []});

  final List<ProductResponse> onSale;
  final List<ProductResponse> bestSellers;

  /// Mức giảm lớn nhất đang có, để ghi "Giảm đến 40%".
  int? get maxDiscount {
    final percents = onSale.map((p) => p.discountPercent).whereType<int>();
    return percents.isEmpty ? null : percents.reduce((a, b) => a > b ? a : b);
  }
}

abstract interface class HomeHighlightsRepository {
  Future<HomeHighlights> highlights({int size = 10});
}

@RestApi()
abstract class HighlightsApi {
  factory HighlightsApi(Dio dio, {String? baseUrl}) = _HighlightsApi;

  /// Công khai.
  @GET('/home/highlights')
  Future<ApiResponse> highlights(@Query('size') int size);
}

@module
abstract class HighlightsApiModule {
  @lazySingleton
  HighlightsApi highlightsApi(Dio dio) => HighlightsApi(dio);
}

@LazySingleton(as: HomeHighlightsRepository)
class HomeHighlightsRepositoryImpl implements HomeHighlightsRepository {
  HomeHighlightsRepositoryImpl(this._api);

  final HighlightsApi _api;

  @override
  Future<HomeHighlights> highlights({int size = 10}) async {
    final json = (await _api.highlights(size)).json;
    return HomeHighlights(
      onSale: json.listOf('onSale', ProductResponse.fromJson),
      bestSellers: json.listOf('bestSellers', ProductResponse.fromJson),
    );
  }
}
