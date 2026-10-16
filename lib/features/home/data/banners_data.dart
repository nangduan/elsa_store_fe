import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../core/network/api_response.dart';
import '../../../core/network/json_reader.dart';
import '../../../core/utils/image_file_picker.dart';

part 'banners_data.g.dart';

/// Banner chạm vào thì mở đâu (khớp BE `BannerLinkType`).
enum BannerLinkType {
  none('NONE', 'Không mở gì'),
  product('PRODUCT', 'Sản phẩm (id)'),
  store('STORE', 'Cửa hàng (id)'),
  category('CATEGORY', 'Danh mục (id)'),
  search('SEARCH', 'Tìm kiếm (từ khoá)');

  const BannerLinkType(this.value, this.label);

  final String value;
  final String label;

  bool get needsValue => this != none;

  static BannerLinkType parse(String? raw) => values.firstWhere((t) => t.value == raw, orElse: () => none);
}

/// Banner băng chuyền ở đầu trang chủ.
class HomeBanner {
  const HomeBanner({
    required this.id,
    required this.title,
    this.subtitle,
    this.imageUrl,
    this.linkType = BannerLinkType.none,
    this.linkValue,
    this.sortOrder = 0,
    this.active = true,
    this.startsAt,
    this.endsAt,
  });

  final int id;
  final String title;
  final String? subtitle;
  final String? imageUrl;
  final BannerLinkType linkType;
  final String? linkValue;
  final int sortOrder;
  final bool active;
  final DateTime? startsAt;
  final DateTime? endsAt;

  /// id đích khi liên kết tới sản phẩm / cửa hàng / danh mục.
  int? get targetId => int.tryParse(linkValue ?? '');
}

/// Dữ liệu ADMIN nhập khi thêm / sửa banner.
class BannerDraft {
  const BannerDraft({
    required this.title,
    this.subtitle,
    this.linkType = BannerLinkType.none,
    this.linkValue,
    this.sortOrder = 0,
    this.active = true,
    this.endsAt,
    this.image,
  });

  final String title;
  final String? subtitle;
  final BannerLinkType linkType;
  final String? linkValue;
  final int sortOrder;
  final bool active;
  final DateTime? endsAt;

  /// Ảnh mới chọn (null = giữ ảnh cũ).
  final PickedImage? image;

  Map<String, dynamic> toJson() => {
        'title': title.trim(),
        'subtitle': subtitle?.trim(),
        'linkType': linkType.value,
        'linkValue': linkType.needsValue ? linkValue?.trim() : null,
        'sortOrder': sortOrder,
        'active': active,
        'endsAt': endsAt?.toIso8601String(),
      };
}

abstract interface class BannerRepository {
  /// Banner đang hiện (công khai).
  Future<List<HomeBanner>> showing();

  /// Mọi banner (ADMIN).
  Future<List<HomeBanner>> all();

  /// [id] null = thêm mới; có ảnh thì tải lên sau khi lưu.
  Future<HomeBanner> save(BannerDraft draft, {int? id});

  Future<void> delete(int id);
}

@RestApi()
abstract class BannerApi {
  factory BannerApi(Dio dio, {String? baseUrl}) = _BannerApi;

  @GET('/home/banners')
  Future<ApiResponse> showing();

  @GET('/banners')
  Future<ApiResponse> all();

  @POST('/banners')
  Future<ApiResponse> create(@Body() Map<String, dynamic> body);

  @PUT('/banners/{id}')
  Future<ApiResponse> update(@Path('id') int id, @Body() Map<String, dynamic> body);

  @POST('/banners/{id}/image')
  @MultiPart()
  Future<ApiResponse> image(@Path('id') int id, @Part(name: 'files') List<MultipartFile> files);

  @DELETE('/banners/{id}')
  Future<ApiResponse> delete(@Path('id') int id);
}

@module
abstract class BannerApiModule {
  @lazySingleton
  BannerApi bannerApi(Dio dio) => BannerApi(dio);
}

@LazySingleton(as: BannerRepository)
class BannerRepositoryImpl implements BannerRepository {
  BannerRepositoryImpl(this._api);

  final BannerApi _api;

  static HomeBanner fromJson(Json json) => HomeBanner(
        id: json.integer('id'),
        title: json.str('title'),
        subtitle: json.strOrNull('subtitle'),
        imageUrl: json.strOrNull('imageUrl'),
        linkType: BannerLinkType.parse(json.strOrNull('linkType')),
        linkValue: json.strOrNull('linkValue'),
        sortOrder: json.integer('sortOrder'),
        active: json.flag('active', true),
        startsAt: json.dateTime('startsAt'),
        endsAt: json.dateTime('endsAt'),
      );

  @override
  Future<List<HomeBanner>> showing() async => (await _api.showing()).parseList(fromJson);

  @override
  Future<List<HomeBanner>> all() async => (await _api.all()).parseList(fromJson);

  @override
  Future<HomeBanner> save(BannerDraft draft, {int? id}) async {
    final body = draft.toJson();
    var banner = (id == null ? await _api.create(body) : await _api.update(id, body)).parse(fromJson);
    final image = draft.image;
    if (image != null) {
      banner = (await _api.image(banner.id, [MultipartFile.fromBytes(image.bytes, filename: image.name)])).parse(fromJson);
    }
    return banner;
  }

  @override
  Future<void> delete(int id) async => (await _api.delete(id)).ensureSuccess();
}
