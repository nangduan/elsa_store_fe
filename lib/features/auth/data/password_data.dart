import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../core/network/api_response.dart';
import '../../../core/network/json_reader.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/repositories/password_repository.dart';

part 'password_data.g.dart';

/// Quên mật khẩu (công khai) và đổi mật khẩu (đã đăng nhập).
@RestApi()
abstract class PasswordApi {
  factory PasswordApi(Dio dio, {String? baseUrl}) = _PasswordApi;

  @POST('/auth/password/forgot')
  Future<ApiResponse> forgot(@Body() Map<String, dynamic> body);

  @POST('/auth/password/verify')
  Future<ApiResponse> verify(@Body() Map<String, dynamic> body);

  @POST('/auth/password/reset')
  Future<ApiResponse> reset(@Body() Map<String, dynamic> body);

  @PUT('/users/me/password')
  Future<ApiResponse> change(@Body() Map<String, dynamic> body);

  @POST('/users/me/delete')
  Future<ApiResponse> deleteAccount(@Body() Map<String, dynamic> body);
}

@module
abstract class PasswordApiModule {
  @lazySingleton
  PasswordApi passwordApi(Dio dio) => PasswordApi(dio);
}

@LazySingleton(as: PasswordRepository)
class PasswordRepositoryImpl implements PasswordRepository {
  PasswordRepositoryImpl(this._api, this._tokens);

  final PasswordApi _api;
  final TokenStorage _tokens;

  @override
  Future<ResetCodeSent> requestCode(String identifier) async {
    final json = (await _api.forgot({'identifier': identifier.trim()})).json;
    return ResetCodeSent(
      resendAfterSeconds: json.integer('resendAfterSeconds', 60),
      validMinutes: json.integer('validMinutes', 10),
    );
  }

  @override
  Future<void> verifyCode(String identifier, String code) async =>
      (await _api.verify({'identifier': identifier.trim(), 'code': code})).ensureSuccess();

  @override
  Future<void> resetPassword(String identifier, String code, String newPassword) async =>
      (await _api.reset({'identifier': identifier.trim(), 'code': code, 'newPassword': newPassword})).ensureSuccess();

  /// BE đăng xuất mọi thiết bị khi đổi mật khẩu và trả cặp token mới cho máy này — phải lưu ngay, token cũ đã hết hiệu lực.
  @override
  Future<void> changePassword({required String currentPassword, required String newPassword}) async {
    final json = (await _api.change({'currentPassword': currentPassword, 'newPassword': newPassword})).json;
    final access = json.strOrNull('accessToken');
    final refresh = json.strOrNull('refreshToken');
    if (access != null && refresh != null) {
      await _tokens.save(accessToken: access, refreshToken: refresh);
    }
  }

  @override
  Future<void> deleteAccount(String password) async =>
      (await _api.deleteAccount({'password': password})).ensureSuccess();
}
