import 'package:fake_async/fake_async.dart';
import 'package:flutter_skeleton/core/network/app_exception.dart';
import 'package:flutter_skeleton/core/text/error_strings.dart';
import 'package:flutter_skeleton/features/auth/domain/repositories/password_repository.dart';
import 'package:flutter_skeleton/features/auth/presentation/password/password_cubits.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepository implements PasswordRepository {
  final calls = <String>[];

  @override
  Future<ResetCodeSent> requestCode(String identifier) async {
    calls.add('request:$identifier');
    return const ResetCodeSent(resendAfterSeconds: 3, validMinutes: 10);
  }

  @override
  Future<void> verifyCode(String identifier, String code) async {
    calls.add('verify:$code');
    if (code != '123456') throw const AppException('Mã xác nhận không đúng hoặc đã hết hạn.');
  }

  @override
  Future<void> resetPassword(String identifier, String code, String newPassword) async =>
      calls.add('reset:$identifier:$code:$newPassword');

  @override
  Future<void> changePassword({required String currentPassword, required String newPassword}) async {
    calls.add('change:$currentPassword>$newPassword');
    if (currentPassword == 'sai') throw const AppException('Mật khẩu hiện tại không đúng.');
  }

  @override
  Future<void> deleteAccount(String password) async => calls.add('delete:$password');
}

void main() {
  test('gửi mã thì đếm ngược thời gian gửi lại', () {
    fakeAsync((async) {
      final repo = _FakeRepository();
      final cubit = ResetCodeCubit(repo);
      cubit.send('khach001');
      async.flushMicrotasks();
      expect(repo.calls, ['request:khach001']);
      expect(cubit.state, 3);
      async.elapse(const Duration(seconds: 2));
      expect(cubit.state, 1);
      async.elapse(const Duration(seconds: 5));
      expect(cubit.state, 0, reason: 'không xuống âm');
      cubit.close();
    });
  });

  test('kiểm mã sai báo lý do, mã đúng thì qua', () async {
    final cubit = ResetCodeCubit(_FakeRepository());
    final wrong = await cubit.verify('khach001', '000000');
    expect(wrong.isSuccess, isFalse);
    expect(wrong.error, 'Mã xác nhận không đúng hoặc đã hết hạn.');
    expect((await cubit.verify('khach001', '123456')).isSuccess, isTrue);
    await cubit.close();
  });

  test('đặt lại và đổi mật khẩu gửi đúng dữ liệu, báo trạng thái đang gửi', () async {
    final repo = _FakeRepository();
    final cubit = PasswordCubit(repo);
    final states = <bool>[];
    final sub = cubit.stream.listen(states.add);

    expect((await cubit.reset('khach001', '123456', 'moi12345')).isSuccess, isTrue);
    expect((await cubit.change(currentPassword: 'sai', newPassword: 'moi12345')).error, 'Mật khẩu hiện tại không đúng.');
    await Future<void>.delayed(Duration.zero);
    expect(repo.calls, ['reset:khach001:123456:moi12345', 'change:sai>moi12345']);
    expect(states, [true, false, true, false]);
    await sub.cancel();
    await cubit.close();
  });

  test('lỗi BE của luồng quên mật khẩu được dịch', () {
    expect(ErrorStrings.translate('Reset code is invalid or has expired'), 'Mã xác nhận không đúng hoặc đã hết hạn.');
    expect(ErrorStrings.translate('Too many password reset requests, try again later'),
        'Bạn yêu cầu mã quá nhiều lần. Vui lòng thử lại sau.');
  });
}
