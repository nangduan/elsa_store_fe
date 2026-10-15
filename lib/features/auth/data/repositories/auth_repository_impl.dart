import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../../core/utils/jwt_decoder.dart';
import '../../../store/data/models/store_model.dart';
import '../../../store/domain/entities/store.dart';
import '../../domain/entities/auth.dart';
import '../../domain/entities/session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_api.dart';
import '../models/login_request.dart';
import '../models/login_response.dart';
import '../models/register_request.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthApi apiService;
  final DioClient dioClient;
  final FlutterSecureStorage secureStorage;
  final TokenStorage tokens;

  AuthRepositoryImpl(
    this.apiService,
    this.dioClient,
    this.secureStorage,
    this.tokens,
  );

  @override
  Future<AuthResponse> login(LoginRequest request) async {
    try {
      final apiResp = await apiService.login(request);

      final data = apiResp.json;
      final loginResp = LoginResponse.fromJson(data);

      await tokens.save(
        accessToken: loginResp.accessToken ?? '',
        refreshToken: loginResp.refreshToken ?? '',
      );
      await secureStorage.write(key: AppConstants.role, value: loginResp.role);
      final user = loginResp.user;
      if (user?.id != null) {
        await secureStorage.write(
          key: AppConstants.userId,
          value: user!.id.toString(),
        );
      }
      await _writeOrDelete(AppConstants.username, user?.username);
      await _writeOrDelete(AppConstants.fullName, user?.fullName);
      await _writeStore(loginResp.store);

      return AuthResponse(
        authenticated: loginResp.authenticated,
        accessToken: loginResp.accessToken,
        refreshToken: loginResp.refreshToken,
        role: loginResp.role,
        user: loginResp.user,
        store: loginResp.store,
      );
    } on DioException catch (e) {
      throw dioClient.handleDioError(e);
    }
  }

  @override
  Future<void> logout({void Function()? onSuccess}) async {
    try {
      await apiService.logout();
    } catch (_) {
      // Mất mạng hoặc token đã hết hạn — vẫn xoá phiên trên máy.
    } finally {
      await _clearSession();
    }
    onSuccess?.call();
  }

  @override
  Future<void> register(RegisterRequest request) async {
    try {
      await apiService.register(request);
    } on DioException catch (e) {
      throw dioClient.handleDioError(e);
    }
  }

  @override
  Future<Session?> restoreSession() async {
    await tokens.load();
    final refresh = tokens.refreshToken;
    if (refresh == null ||
        refresh.isEmpty ||
        JwtDecoder.isExpired(refresh, leeway: Duration.zero)) {
      await _clearSession();
      return null;
    }
    final userId = int.tryParse(
      await secureStorage.read(key: AppConstants.userId) ?? '',
    );
    if (userId == null) {
      await _clearSession();
      return null;
    }
    final username = await secureStorage.read(key: AppConstants.username);
    return Session(
      userId: userId,
      role: Role.fromString(await secureStorage.read(key: AppConstants.role)),
      // Phiên đăng nhập từ bản cũ chưa lưu username — lấy từ `sub` của token.
      username: username ?? JwtDecoder.subject(tokens.accessToken ?? refresh) ?? '',
      fullName: await secureStorage.read(key: AppConstants.fullName),
      store: await _readStore(),
    );
  }

  @override
  Future<void> saveSession(Session session) => _writeStore(session.store);

  Future<void> _clearSession() async {
    await tokens.clear();
    for (final key in [
      AppConstants.role,
      AppConstants.userId,
      AppConstants.username,
      AppConstants.fullName,
      AppConstants.store,
    ]) {
      await secureStorage.delete(key: key);
    }
  }

  Future<void> _writeStore(Store? store) => _writeOrDelete(
        AppConstants.store,
        store == null ? null : jsonEncode(StoreModel.toJson(store)),
      );

  Future<Store?> _readStore() async {
    final raw = await secureStorage.read(key: AppConstants.store);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map ? StoreModel.fromJson(Map<String, dynamic>.from(decoded)) : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeOrDelete(String key, String? value) => value == null
      ? secureStorage.delete(key: key)
      : secureStorage.write(key: key, value: value);
}
