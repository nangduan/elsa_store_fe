import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_skeleton/core/network/api_response.dart';
import 'package:flutter_skeleton/features/notification/data/datasources/notification_api.dart';
import 'package:flutter_skeleton/features/notification/data/repositories/notification_repository_impl.dart';
import 'package:flutter_skeleton/features/notification/domain/usecases/notification_usecases.dart';
import 'package:flutter_skeleton/features/notification/services/background_delivery.dart';
import 'package:flutter_test/flutter_test.dart';

/// Nhận thông báo khi app chạy nền / đã tắt: trạng thái máy (kênh native) và nút "Gửi thông báo thử".
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel(BackgroundDelivery.channelName);

  setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.android);
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  void nativeReturns(Map<String, Object> status, {List<String>? calls}) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async {
        calls?.add(call.method);
        return call.method == 'status' ? status : true;
      },
    );
  }

  group('BackgroundDelivery', () {
    test('kênh native trùng tên với NotificationSetup.kt', () {
      expect(BackgroundDelivery.channelName, 'elsa_store/notification_setup');
    });

    test('Xiaomi chưa bật Tự khởi chạy: chưa sẵn sàng', () async {
      nativeReturns({
        'manufacturer': 'Xiaomi',
        'notificationsEnabled': true,
        'batteryUnrestricted': false,
        'autoStart': 'denied',
      });
      final status = await BackgroundDelivery().status();
      expect(status!.manufacturer, 'Xiaomi');
      expect(status.hasAutoStart, isTrue);
      expect(status.autoStartOk, isFalse);
      expect(status.ready, isFalse);
    });

    test('Xiaomi đã bật đủ: sẵn sàng', () async {
      nativeReturns({
        'manufacturer': 'Xiaomi',
        'notificationsEnabled': true,
        'batteryUnrestricted': true,
        'autoStart': 'allowed',
      });
      expect((await BackgroundDelivery().status())!.ready, isTrue);
    });

    test('Pixel / Samsung không có mục Tự khởi chạy: chỉ cần thông báo + pin', () async {
      nativeReturns({
        'manufacturer': 'Google',
        'notificationsEnabled': true,
        'batteryUnrestricted': true,
        'autoStart': 'notNeeded',
      });
      final status = (await BackgroundDelivery().status())!;
      expect(status.hasAutoStart, isFalse);
      expect(status.ready, isTrue);
    });

    test('thiếu quyền thông báo hoặc bị giới hạn pin: chưa sẵn sàng dù máy không cần Tự khởi chạy', () async {
      nativeReturns({
        'manufacturer': 'Google',
        'notificationsEnabled': false,
        'batteryUnrestricted': true,
        'autoStart': 'notNeeded',
      });
      expect((await BackgroundDelivery().status())!.ready, isFalse);
      nativeReturns({
        'manufacturer': 'Google',
        'notificationsEnabled': true,
        'batteryUnrestricted': false,
        'autoStart': 'notNeeded',
      });
      expect((await BackgroundDelivery().status())!.ready, isFalse);
    });

    test('Oppo không đọc được Tự khởi chạy: coi là cần kiểm tra', () async {
      nativeReturns({
        'manufacturer': 'OPPO',
        'notificationsEnabled': true,
        'batteryUnrestricted': true,
        'autoStart': 'unknown',
      });
      final status = (await BackgroundDelivery().status())!;
      expect(status.autoStart, AutoStartState.unknown);
      expect(status.ready, isFalse);
    });

    test('giá trị lạ từ native: coi là chưa biết, không làm app lỗi', () {
      expect(AutoStartState.parse('whatever'), AutoStartState.unknown);
      expect(AutoStartState.parse(null), AutoStartState.unknown);
    });

    test('mở các trang cài đặt gọi đúng phương thức native', () async {
      final calls = <String>[];
      nativeReturns({}, calls: calls);
      final delivery = BackgroundDelivery();
      await delivery.openNotificationSettings();
      await delivery.openAutoStart();
      await delivery.requestUnrestrictedBattery();
      expect(calls, ['openNotificationSettings', 'openAutoStart', 'requestUnrestrictedBattery']);
    });

    test('native không có phương thức / lỗi: trả null hoặc bỏ qua, không ném', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        (call) async => throw PlatformException(code: 'boom'),
      );
      final delivery = BackgroundDelivery();
      expect(await delivery.status(), isNull);
      await delivery.openAutoStart();
    });

    test('ngoài Android: không đọc, không gọi native', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final calls = <String>[];
      nativeReturns({}, calls: calls);
      final delivery = BackgroundDelivery();
      expect(delivery.supported, isFalse);
      expect(await delivery.status(), isNull);
      await delivery.openAutoStart();
      expect(calls, isEmpty);
    });
  });

  group('SendTestPush', () {
    test('đọc kết quả BE và gửi đúng delaySeconds', () async {
      final api = _FakeNotificationApi(
        const ApiResponse(
          success: true,
          code: 1000,
          data: {'pushEnabled': true, 'devices': 2, 'delaySeconds': 10},
        ),
      );
      final result = await SendTestPush(NotificationRepositoryImpl(api))(delaySeconds: 10);
      expect(api.lastDelay, 10);
      expect(result.pushEnabled, isTrue);
      expect(result.devices, 2);
      expect(result.delaySeconds, 10);
    });

    test('BE chưa bật FCM / máy chưa đăng ký: báo đúng để màn hình nói rõ lý do', () async {
      final api = _FakeNotificationApi(
        const ApiResponse(
          success: true,
          code: 1000,
          data: {'pushEnabled': false, 'devices': 0, 'delaySeconds': 0},
        ),
      );
      final result = await SendTestPush(NotificationRepositoryImpl(api))(delaySeconds: 0);
      expect(result.pushEnabled, isFalse);
      expect(result.devices, 0);
    });
  });
}

class _FakeNotificationApi implements NotificationApi {
  _FakeNotificationApi(this._testResponse);

  final ApiResponse _testResponse;
  int? lastDelay;

  @override
  Future<ApiResponse> sendTestPush(int delaySeconds) async {
    lastDelay = delaySeconds;
    return _testResponse;
  }

  @override
  Future<ApiResponse> getMine(int page, int size) => throw UnimplementedError();

  @override
  Future<ApiResponse> unreadCount() => throw UnimplementedError();

  @override
  Future<ApiResponse> markRead(int id) => throw UnimplementedError();

  @override
  Future<ApiResponse> markAllRead() => throw UnimplementedError();

  @override
  Future<ApiResponse> registerDevice(Map<String, dynamic> body) => throw UnimplementedError();

  @override
  Future<ApiResponse> unregisterDevice(String token) => throw UnimplementedError();

  @override
  Future<ApiResponse> settings() => throw UnimplementedError();

  @override
  Future<ApiResponse> updateSettings(Map<String, dynamic> body) => throw UnimplementedError();
}
