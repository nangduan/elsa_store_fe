import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../core/network/api_response.dart';
import '../../../core/network/json_reader.dart';
import '../domain/entities/promotion.dart';
import '../domain/repositories/promotion_repository.dart';

part 'promotion_data.g.dart';

/// Khuyến mãi của cửa hàng (chủ / quản lý) và sản phẩm để chọn áp dụng.
@RestApi()
abstract class PromotionApi {
  factory PromotionApi(Dio dio, {String? baseUrl}) = _PromotionApi;

  @GET('/promotions')
  Future<ApiResponse> promotions();

  @POST('/promotions')
  Future<ApiResponse> create(@Body() Map<String, dynamic> body);

  @PUT('/promotions/{id}')
  Future<ApiResponse> update(@Path('id') int id, @Body() Map<String, dynamic> body);

  @DELETE('/promotions/{id}')
  Future<ApiResponse> delete(@Path('id') int id);

  @GET('/products/mine')
  Future<ApiResponse> myProducts();
}

@module
abstract class PromotionApiModule {
  @lazySingleton
  PromotionApi promotionApi(Dio dio) => PromotionApi(dio);
}

abstract final class PromotionModels {
  static Promotion promotion(Json json) => Promotion(
        id: json.integer('id'),
        name: json.str('name'),
        description: json.strOrNull('description'),
        kind: PromotionKind.fromValue(json.intOrNull('type')),
        value: json.decimal('value'),
        startDate: json.date('startDate'),
        endDate: json.date('endDate'),
        enabled: json.intOrNull('status') != 0,
        couponCode: json.strOrNull('couponCode'),
        minOrderValue: json.doubleOrNull('minOrderValue'),
        productIds: [
          for (final id in (json['productIds'] is List ? json['productIds'] as List : const []))
            if (id is num) id.toInt(),
        ],
        activeNow: json.boolOrNull('activeNow'),
      );

  static ProductOption product(Json json) => ProductOption(
        id: json.integer('id'),
        name: json.str('name'),
        imageUrl: json.strOrNull('imageUrl'),
        price: json.doubleOrNull('basePrice'),
        visible: json.intOrNull('status') != 0,
      );
}

@LazySingleton(as: PromotionRepository)
class PromotionRepositoryImpl implements PromotionRepository {
  PromotionRepositoryImpl(this._api);

  final PromotionApi _api;

  @override
  Future<List<Promotion>> promotions() async => (await _api.promotions()).parseList(PromotionModels.promotion);

  @override
  Future<Promotion> save(PromotionDraft draft, {int? id}) async {
    final body = draft.toJson();
    final response = id == null ? await _api.create(body) : await _api.update(id, body);
    return response.parse(PromotionModels.promotion);
  }

  @override
  Future<void> delete(int id) async => (await _api.delete(id)).ensureSuccess();

  @override
  Future<List<ProductOption>> products() async => (await _api.myProducts()).parseList(PromotionModels.product);
}
