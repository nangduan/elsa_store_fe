import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../../core/network/api_response.dart';
import '../models/login_request.dart';
import '../models/register_request.dart';

part 'auth_api.g.dart';

@RestApi()
abstract class AuthApi {
  factory AuthApi(Dio dio, {String? baseUrl}) = _AuthApi;

  @POST('/auth/login')
  Future<ApiResponse> login(@Body() LoginRequest body);

  @POST('/auth/logout')
  Future<ApiResponse> logout();

  @POST('/users')
  Future<ApiResponse> register(@Body() RegisterRequest body);
}

@module
abstract class AuthApiModule {
  @lazySingleton
  AuthApi authApi(Dio dio) => AuthApi(dio);
}
