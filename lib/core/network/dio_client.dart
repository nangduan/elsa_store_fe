import 'package:dio/dio.dart';

import 'app_exception.dart';

class DioClient {
  final Dio _dio;

  DioClient(this._dio);

  Dio get dio => _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  /// Chuẩn hoá lỗi Dio thành [AppException] (đã dịch tiếng Việt, kèm nhóm lỗi
  /// để màn hình chọn component mất mạng / lỗi hệ thống / lỗi yêu cầu).
  AppException handleDioError(DioException e) => AppException.fromDio(e);
}
