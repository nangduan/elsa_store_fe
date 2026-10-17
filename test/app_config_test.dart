import 'package:flutter/foundation.dart';
import 'package:flutter_skeleton/core/config/app_config.dart';
import 'package:flutter_skeleton/core/config/dev_host.dart';
import 'package:flutter_test/flutter_test.dart';

/// Địa chỉ BE tự chọn theo nơi chạy app: emulator `10.0.2.2`, máy thật IPv4 Wi-Fi của laptop, còn lại `localhost`.
void main() {
  const fromEnv = String.fromEnvironment('API_BASE_URL');

  tearDown(() {
    AppConfig.physicalPhone = false;
    debugDefaultTargetPlatformOverride = null;
  });

  group('không truyền API_BASE_URL', skip: fromEnv.isNotEmpty ? 'đang chạy với API_BASE_URL' : null, () {
    test('Android emulator gọi máy tính qua 10.0.2.2', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(AppConfig.baseUrl, 'http://10.0.2.2:8080/elsa-store/api');
    });

    test('iOS simulator / desktop dùng localhost', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(AppConfig.baseUrl, 'http://localhost:8080/elsa-store/api');
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      expect(AppConfig.baseUrl, 'http://localhost:8080/elsa-store/api');
    });

    test('điện thoại thật dùng IPv4 Gradle ghi vào dev_host.dart; chưa có thì như emulator', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      AppConfig.physicalPhone = true;
      expect(
        AppConfig.baseUrl,
        devHost == null ? 'http://10.0.2.2:8080/elsa-store/api' : 'http://$devHost:8080/elsa-store/api',
      );
    });

    test('ảnh tương đối ghép dưới địa chỉ BE, URL đầy đủ giữ nguyên', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(AppConfig.resolveImageUrl('/uploads/products/a.png'),
          'http://10.0.2.2:8080/elsa-store/api/uploads/products/a.png');
      expect(AppConfig.resolveImageUrl('uploads/b.png'), 'http://10.0.2.2:8080/elsa-store/api/uploads/b.png');
      expect(AppConfig.resolveImageUrl('https://cdn.example.com/c.png'), 'https://cdn.example.com/c.png');
      expect(AppConfig.resolveImageUrl('  '), isNull);
    });
  });

  test('API_BASE_URL ghi đè mọi trường hợp', skip: fromEnv.isEmpty ? 'chỉ chạy khi truyền API_BASE_URL' : null, () {
    AppConfig.physicalPhone = true;
    expect(AppConfig.baseUrl, fromEnv);
  });
}
