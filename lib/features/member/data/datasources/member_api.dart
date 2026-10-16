import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../../core/network/api_response.dart';

part 'member_api.g.dart';

@RestApi()
abstract class MemberApi {
  factory MemberApi(Dio dio, {String? baseUrl}) = _MemberApi;

  /// Chủ tạo quản lý / nhân viên; quản lý chỉ tạo nhân viên.
  @POST('/store-members')
  Future<ApiResponse> create(@Body() Map<String, dynamic> body);

  @GET('/store-members')
  Future<ApiResponse> members();

  @PUT('/store-members/{id}')
  Future<ApiResponse> update(@Path('id') int id, @Body() Map<String, dynamic> body);

  /// Xoá tài khoản; nếu đã có đơn hàng thì BE khoá tài khoản thay vì xoá.
  @DELETE('/store-members/{id}')
  Future<ApiResponse> delete(@Path('id') int id);

  /// Hồ sơ của tài khoản đang đăng nhập.
  @GET('/users/me')
  Future<ApiResponse> me();

  /// Ảnh đại diện của tài khoản đang đăng nhập.
  @POST('/users/me/avatar')
  @MultiPart()
  Future<ApiResponse> updateAvatar(@Part(name: 'file') List<MultipartFile> file);

  @DELETE('/users/me/avatar')
  Future<ApiResponse> removeAvatar();

  /// ADMIN: danh sách mọi tài khoản, lọc theo vai trò.
  @GET('/users')
  Future<ApiResponse> accounts(
    @Query('role') String? role,
    @Query('keyword') String? keyword,
    @Query('page') int page,
    @Query('size') int size,
  );

  /// ADMIN khoá / mở tài khoản.
  @PUT('/users/{id}')
  Future<ApiResponse> setEnabled(@Path('id') int id, @Body() Map<String, dynamic> body);
}

@module
abstract class MemberApiModule {
  @lazySingleton
  MemberApi memberApi(Dio dio) => MemberApi(dio);
}
