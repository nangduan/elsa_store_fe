import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../core/network/api_response.dart';
import '../../../core/network/json_reader.dart';
import '../../../core/utils/image_file_picker.dart';
import '../domain/product_image.dart';

part 'product_image_data.g.dart';

@RestApi()
abstract class ProductImageApi {
  factory ProductImageApi(Dio dio, {String? baseUrl}) = _ProductImageApi;

  @GET('/products/{id}/images')
  Future<ApiResponse> images(@Path('id') int productId);

  @POST('/products/{id}/images')
  @MultiPart()
  Future<ApiResponse> upload(@Path('id') int productId, @Part(name: 'files') List<MultipartFile> files);

  @PUT('/products/{id}/images/{imageId}/cover')
  Future<ApiResponse> setCover(@Path('id') int productId, @Path('imageId') int imageId);

  @DELETE('/products/{id}/images/{imageId}')
  Future<ApiResponse> delete(@Path('id') int productId, @Path('imageId') int imageId);

  @POST('/product-variants/{id}/images')
  @MultiPart()
  Future<ApiResponse> uploadVariant(@Path('id') int variantId, @Part(name: 'files') List<MultipartFile> files);
}

@module
abstract class ProductImageApiModule {
  @lazySingleton
  ProductImageApi productImageApi(Dio dio) => ProductImageApi(dio);
}

@LazySingleton(as: ProductImageRepository)
class ProductImageRepositoryImpl implements ProductImageRepository {
  ProductImageRepositoryImpl(this._api);

  final ProductImageApi _api;

  static ProductImage _image(Json json) =>
      ProductImage(id: json.integer('id'), url: json.str('url'), cover: json.flag('cover'));

  static List<ProductImage> _list(ApiResponse response) => response.parseList(_image);

  static MultipartFile _part(PickedImage file) => MultipartFile.fromBytes(file.bytes, filename: file.name);

  @override
  Future<List<ProductImage>> images(int productId) async => _list(await _api.images(productId));

  @override
  Future<List<ProductImage>> upload(int productId, List<PickedImage> files) async {
    // Từng ảnh một: ảnh điện thoại vài MB, gửi chung một request dễ vượt giới hạn 30MB của BE.
    for (final file in files) {
      (await _api.upload(productId, [_part(file)])).stringList;
    }
    return images(productId);
  }

  @override
  Future<List<ProductImage>> setCover(int productId, int imageId) async =>
      _list(await _api.setCover(productId, imageId));

  @override
  Future<List<ProductImage>> delete(int productId, int imageId) async => _list(await _api.delete(productId, imageId));

  @override
  Future<String> uploadVariantImage(int variantId, PickedImage file) async {
    final urls = (await _api.uploadVariant(variantId, [_part(file)])).stringList;
    return urls.isEmpty ? '' : urls.first;
  }
}
