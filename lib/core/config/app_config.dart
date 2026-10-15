import 'package:flutter/foundation.dart';

/// Cấu hình kết nối BE.
///
/// Mặc định trỏ tới máy chạy BE trong mạng LAN. Đổi địa chỉ khi build/chạy:
/// `flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8080/elsa-store/api`
/// (Android emulator dùng `http://10.0.2.2:8080/elsa-store/api`).
abstract final class AppConfig {
  static const String _baseUrlFromEnv = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_baseUrlFromEnv.isNotEmpty) return _baseUrlFromEnv;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080/booking-app/api/v1';
    }
    return 'http://localhost:8080/booking-app/api/v1';
  }

  static const Duration connectTimeout = Duration(seconds: 60);
  static const Duration receiveTimeout = Duration(seconds: 60);
  static const Duration sendTimeout = Duration(seconds: 60);

  static const Map<String, String> standardHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  /// BE trả ảnh dạng `/uploads/products/...`; ảnh được phục vụ ngay dưới base URL.
  static String? resolveImageUrl(String? path) {
    if (path == null || path.trim().isEmpty) return null;
    final value = path.trim();
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }
    return value.startsWith('/') ? '$baseUrl$value' : '$baseUrl/$value';
  }
}
