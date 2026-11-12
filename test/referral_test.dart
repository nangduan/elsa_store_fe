import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/enums/app_enums.dart';
import 'package:flutter_skeleton/core/network/app_exception.dart';
import 'package:flutter_skeleton/core/text/error_strings.dart';
import 'package:flutter_skeleton/features/auth/data/models/register_request.dart';
import 'package:flutter_skeleton/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_skeleton/features/auth/domain/usecases/register_use_case.dart';
import 'package:flutter_skeleton/features/auth/presentation/screens/register_screen.dart';
import 'package:flutter_skeleton/features/coins/coin_wallet.dart';
import 'package:flutter_skeleton/features/referral/referral.dart';
import 'package:flutter_skeleton/features/referral/referral_screen.dart';
import 'package:flutter_test/flutter_test.dart';

/// Giới thiệu bạn bè: mã, sao chép lời mời, nhập mã của bạn bè, ô mã ở màn đăng ký.
Map<String, dynamic> _json({bool canApply = true, String? referredBy, int invited = 4, int rewarded = 1}) => {
      'code': 'ABC234',
      'invited': invited,
      'rewarded': rewarded,
      'coinsEarned': rewarded * 5000,
      'referrerReward': 5000,
      'friendReward': 2000,
      'minOrderValue': 100000,
      'referredBy': referredBy,
      'canApply': canApply,
    };

class _Referrals implements ReferralRepository {
  _Referrals(this.json);

  Map<String, dynamic> json;
  final applied = <String>[];

  @override
  Future<Referral> mine() async => Referral.fromJson(json);

  @override
  Future<Referral> apply(String code) async {
    applied.add(code);
    if (code.trim().toUpperCase() != 'XYZ789') {
      throw const AppException('Mã giới thiệu không đúng. Kiểm tra lại với bạn bè nhé.', kind: AppErrorKind.badRequest);
    }
    json = _json(canApply: false, referredBy: 'Lê C***');
    return Referral.fromJson(json);
  }
}

class _Auth implements AuthRepository {
  final requests = <Map<String, dynamic>>[];

  /// Ghi request rồi treo (không trả về) để màn không chuyển sang khung chính — test chỉ cần nội dung gửi đi.
  @override
  Future<void> register(RegisterRequest request) {
    requests.add(request.toJson());
    return Completer<void>().future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<_Referrals> _pump(WidgetTester tester, Map<String, dynamic> json) async {
  final repo = _Referrals(json);
  getIt.registerFactory<ReferralCubit>(() => ReferralCubit(repo));
  addTearDown(getIt.reset);
  await tester.binding.setSurfaceSize(const Size(340, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const MaterialApp(home: ReferralScreen()));
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  test('đọc dữ liệu giới thiệu, loại xu và loại thông báo mới', () {
    final r = Referral.fromJson(_json(referredBy: 'Nguyễn V** A**'));
    expect((r.code, r.invited, r.rewarded, r.coinsEarned, r.referredBy, r.canApply),
        ('ABC234', 4, 1, 5000, 'Nguyễn V** A**', true));
    expect(ReferralScreen.invitation(r), contains('ABC234'));
    expect(ReferralScreen.invitation(r), contains('2.000 xu'));
    expect(CoinEntryType.parse('REFERRAL_REWARD').label, 'Thưởng giới thiệu bạn bè');
    expect(CoinEntryType.parse('REFERRAL_WELCOME').label, 'Quà chào mừng bạn mới');
    expect(NotificationType.values.any((t) => t.value == 'REFERRAL_REWARD'), isTrue);
    expect(ErrorStrings.translate('Referral code is invalid', code: 1031, status: 400), contains('Mã giới thiệu không đúng'));
  });

  test('đăng ký: chỉ gửi referralCode khi có nhập', () {
    RegisterRequest make([String? code]) =>
        RegisterRequest(username: 'u', password: 'p', email: 'e', phone: '1', fullName: 'n', referralCode: code);
    expect(make().toJson().containsKey('referralCode'), isFalse);
    expect(make('ABC234').toJson()['referralCode'], 'ABC234');
  });

  testWidgets('màn Mời bạn bè: mã, số liệu, quy tắc, sao chép lời mời; máy hẹp không tràn', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String?;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

    await _pump(tester, _json());
    expect(find.text('ABC234'), findsOneWidget);
    expect(find.text('Đã mời'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('5.000'), findsOneWidget, reason: 'xu đã nhận');
    expect(find.textContaining('hoàn thành đơn đầu tiên'), findsOneWidget);

    await tester.tap(find.text('Sao chép lời mời'));
    await tester.pump();
    expect(copied, contains('ABC234'));
    expect(find.textContaining('Đã sao chép lời mời'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('nhập mã của bạn bè: mã sai báo lỗi, mã đúng thì hiện người giới thiệu và ẩn ô nhập', (tester) async {
    final repo = await _pump(tester, _json(invited: 0, rewarded: 0));
    await tester.scrollUntilVisible(find.text('Có mã của bạn bè?'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Có mã của bạn bè?'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'sai 999');
    await tester.pump();
    await tester.tap(find.text('Áp dụng mã'));
    await tester.pumpAndSettle();
    expect(repo.applied, ['sai999'], reason: 'chặn khoảng trắng khi gõ');
    expect(find.textContaining('Mã giới thiệu không đúng'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));

    await tester.enterText(find.byType(TextField), 'xyz789');
    await tester.pump();
    await tester.tap(find.text('Áp dụng mã'));
    await tester.pumpAndSettle();
    expect(find.text('Bạn được Lê C*** giới thiệu.'), findsOneWidget);
    expect(find.text('Có mã của bạn bè?'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('đã quá hạn nhập mã và chưa có người giới thiệu thì không hiện ô nhập', (tester) async {
    await _pump(tester, _json(canApply: false));
    expect(find.text('Có mã của bạn bè?'), findsNothing);
    expect(find.textContaining('giới thiệu.'), findsNothing);
  });

  Future<_Auth> pumpRegister(WidgetTester tester, {String? referral}) async {
    final auth = _Auth();
    getIt.registerSingleton<RegisterUseCase>(RegisterUseCase(auth));
    addTearDown(getIt.reset);
    await tester.binding.setSurfaceSize(const Size(400, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Mã giới thiệu (nếu có)'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'không tràn bố cục');

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'khach123');
    await tester.enterText(fields.at(1), 'Khách Mới');
    await tester.enterText(fields.at(2), 'moi@example.com');
    await tester.enterText(fields.at(3), '0901234567');
    await tester.enterText(fields.at(4), '123456');
    if (referral != null) await tester.enterText(fields.at(5), referral);
    final button = find.byWidgetPredicate((w) => w is ElevatedButton).first;
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
    return auth;
  }

  testWidgets('màn đăng ký: ô mã giới thiệu không bắt buộc', (tester) async {
    final auth = await pumpRegister(tester);
    expect(auth.requests.single.containsKey('referralCode'), isFalse);
  });

  testWidgets('màn đăng ký: có nhập mã thì gửi kèm (đã cắt khoảng trắng)', (tester) async {
    final auth = await pumpRegister(tester, referral: ' ABC234 ');
    expect(auth.requests.single['referralCode'], 'ABC234');
  });
}
