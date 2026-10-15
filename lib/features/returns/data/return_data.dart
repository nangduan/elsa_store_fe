import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../core/network/api_response.dart';
import '../../../core/network/json_reader.dart';
import '../../../core/network/paged.dart';
import '../domain/return_request.dart';

part 'return_data.g.dart';

@RestApi()
abstract class ReturnApi {
  factory ReturnApi(Dio dio, {String? baseUrl}) = _ReturnApi;

  @POST('/returns')
  Future<ApiResponse> create(@Body() Map<String, dynamic> body);

  @GET('/returns/me')
  Future<ApiResponse> mine(@Query('orderId') int? orderId, @Query('page') int page, @Query('size') int size);

  @GET('/returns')
  Future<ApiResponse> forStore(@Query('status') String? status, @Query('page') int page, @Query('size') int size);

  @GET('/returns/{id}')
  Future<ApiResponse> get(@Path('id') int id);

  @PUT('/returns/{id}/cancel')
  Future<ApiResponse> cancel(@Path('id') int id);

  @PUT('/returns/{id}/approve')
  Future<ApiResponse> approve(@Path('id') int id, @Body() Map<String, dynamic> body);

  @PUT('/returns/{id}/reject')
  Future<ApiResponse> reject(@Path('id') int id, @Body() Map<String, dynamic> body);

  @PUT('/returns/{id}/refund')
  Future<ApiResponse> refund(@Path('id') int id, @Body() Map<String, dynamic> body);
}

@module
abstract class ReturnApiModule {
  @lazySingleton
  ReturnApi returnApi(Dio dio) => ReturnApi(dio);
}

abstract final class ReturnModels {
  static ReturnRequest request(Json json) {
    final actions = json['allowedActions'];
    return ReturnRequest(
      id: json.integer('id'),
      code: json.str('code'),
      orderId: json.integer('orderId'),
      orderCode: json.strOrNull('orderCode'),
      storeId: json.intOrNull('storeId'),
      storeName: json.strOrNull('storeName'),
      customerName: json.strOrNull('customerName'),
      customerPhone: json.strOrNull('customerPhone'),
      status: ReturnStatus.parse(json.strOrNull('status')),
      reason: json.str('reason'),
      note: json.strOrNull('note'),
      storeNote: json.strOrNull('storeNote'),
      suggestedRefund: json.doubleOrNull('suggestedRefund'),
      refundAmount: json.doubleOrNull('refundAmount'),
      createdAt: json.dateTime('createdAt'),
      decidedAt: json.dateTime('decidedAt'),
      decidedByName: json.strOrNull('decidedByName'),
      refundedAt: json.dateTime('refundedAt'),
      items: json.listOf('items', line),
      allowedActions: actions is List ? actions.map((e) => e.toString()).toList() : const [],
    );
  }

  static ReturnLine line(Json json) => ReturnLine(
        productVariantId: json.integer('productVariantId'),
        productId: json.intOrNull('productId'),
        productName: json.strOrNull('productName'),
        color: json.strOrNull('color'),
        size: json.strOrNull('size'),
        imageUrl: json.strOrNull('imageUrl'),
        quantity: json.integer('quantity'),
        unitRefund: json.doubleOrNull('unitRefund'),
        lineRefund: json.doubleOrNull('lineRefund'),
      );
}

@LazySingleton(as: ReturnRepository)
class ReturnRepositoryImpl implements ReturnRepository {
  ReturnRepositoryImpl(this._api);

  final ReturnApi _api;

  static String? _text(String? value) {
    final text = value?.trim();
    return text == null || text.isEmpty ? null : text;
  }

  @override
  Future<ReturnRequest> create({
    required int orderId,
    required List<ReturnPick> items,
    required String reason,
    String? note,
  }) async =>
      (await _api.create({
        'orderId': orderId,
        'reason': reason.trim(),
        'note': _text(note),
        'items': [
          for (final item in items) {'productVariantId': item.productVariantId, 'quantity': item.quantity},
        ],
      }))
          .parse(ReturnModels.request);

  @override
  Future<Paged<ReturnRequest>> mine({int? orderId, required int page, required int size}) async =>
      (await _api.mine(orderId, page, size)).parsePage(ReturnModels.request);

  @override
  Future<Paged<ReturnRequest>> forStore({ReturnStatus? status, required int page, required int size}) async =>
      (await _api.forStore(status?.value, page, size)).parsePage(ReturnModels.request);

  @override
  Future<ReturnRequest> get(int id) async => (await _api.get(id)).parse(ReturnModels.request);

  @override
  Future<ReturnRequest> cancel(int id) async => (await _api.cancel(id)).parse(ReturnModels.request);

  @override
  Future<ReturnRequest> approve(int id, {String? note}) async =>
      (await _api.approve(id, {'note': _text(note)})).parse(ReturnModels.request);

  @override
  Future<ReturnRequest> reject(int id, {required String note}) async =>
      (await _api.reject(id, {'note': note.trim()})).parse(ReturnModels.request);

  @override
  Future<ReturnRequest> refund(int id, {double? amount, String? note}) async =>
      (await _api.refund(id, {'refundAmount': amount, 'note': _text(note)})).parse(ReturnModels.request);
}
