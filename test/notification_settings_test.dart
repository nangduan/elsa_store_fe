import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/network/api_response.dart';
import 'package:flutter_skeleton/core/network/app_exception.dart';
import 'package:flutter_skeleton/features/notification/data/datasources/notification_api.dart';
import 'package:flutter_skeleton/features/notification/data/repositories/notification_repository_impl.dart';
import 'package:flutter_skeleton/features/notification/domain/entities/notification_setting.dart';
import 'package:flutter_skeleton/features/notification/domain/repositories/notification_repository.dart';
import 'package:flutter_skeleton/features/notification/presentation/notification_settings_screen.dart';
import 'package:flutter_test/flutter_test.dart';

class _Api implements NotificationApi {
  Map<String, dynamic>? sent;

  @override
  Future<ApiResponse> settings() async => const ApiResponse(success: true, code: 1000, data: {
        'groups': [
          {'group': 'PRICE_DROP', 'enabled': true},
          {'group': 'SOMETHING_NEW', 'enabled': false},
          {'group': 'NEW_PRODUCT', 'enabled': false},
        ],
      });

  @override
  Future<ApiResponse> updateSettings(Map<String, dynamic> body) async {
    sent = body;
    return settings();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Repo implements NotificationRepository {
  _Repo({this.fails = false});

  final bool fails;
  final updates = <(NotificationGroup, bool)>[];
  var _items = const [
    NotificationSetting(NotificationGroup.priceDrop, enabled: true),
    NotificationSetting(NotificationGroup.newProduct, enabled: true),
  ];

  @override
  Future<List<NotificationSetting>> settings() async => _items;

  @override
  Future<List<NotificationSetting>> updateSetting(NotificationGroup group, {required bool enabled}) async {
    updates.add((group, enabled));
    if (fails) throw const AppException('Mất mạng');
    _items = [for (final s in _items) s.group == group ? s.withEnabled(enabled) : s];
    return _items;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  tearDown(getIt.reset);

  test('đọc tuỳ chọn từ BE, bỏ qua nhóm app chưa biết; gửi đúng một nhóm khi bật / tắt', () async {
    final api = _Api();
    final repo = NotificationRepositoryImpl(api);
    expect(await repo.settings(), const [
      NotificationSetting(NotificationGroup.priceDrop, enabled: true),
      NotificationSetting(NotificationGroup.newProduct, enabled: false),
    ]);
    await repo.updateSetting(NotificationGroup.newProduct, enabled: true);
    expect(api.sent, {
      'groups': {'NEW_PRODUCT': true},
    });
  });

  test('tắt thất bại thì công tắc trở lại như cũ', () async {
    final cubit = NotificationSettingsCubit(_Repo(fails: true));
    await cubit.load();
    final result = await cubit.toggle(NotificationGroup.priceDrop, false);
    expect(result.isSuccess, isFalse);
    expect(cubit.state.data!.first.enabled, isTrue);
  });

  testWidgets('màn tuỳ chọn: gạt công tắc lưu ngay nhóm tương ứng', (tester) async {
    final repo = _Repo();
    getIt.registerFactory<NotificationSettingsCubit>(() => NotificationSettingsCubit(repo));
    await tester.pumpWidget(const MaterialApp(home: NotificationSettingsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Sản phẩm yêu thích giảm giá'), findsOneWidget);
    expect(find.text('Sản phẩm mới'), findsOneWidget);
    await tester.tap(find.text('Sản phẩm mới'));
    await tester.pumpAndSettle();
    expect(repo.updates, [(NotificationGroup.newProduct, false)]);
    final switches = tester.widgetList<SwitchListTile>(find.byType(SwitchListTile)).map((s) => s.value);
    expect(switches, [true, false]);
  });
}
