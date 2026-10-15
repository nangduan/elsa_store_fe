import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/bloc/load_state.dart';
import '../../domain/repositories/password_repository.dart';

/// Gửi mã khôi phục và đếm ngược thời gian được gửi lại. State = số giây còn phải chờ (0 = gửi lại được).
@injectable
class ResetCodeCubit extends Cubit<int> {
  ResetCodeCubit(this._repository) : super(0);

  final PasswordRepository _repository;
  Timer? _timer;
  int validMinutes = 10;

  Future<ActionResult<ResetCodeSent>> send(String identifier) async {
    final result = await runAction(() => _repository.requestCode(identifier));
    if (result.isSuccess) {
      validMinutes = result.value!.validMinutes;
      startCooldown(result.value!.resendAfterSeconds);
    }
    return result;
  }

  void startCooldown(int seconds) {
    _timer?.cancel();
    if (isClosed) return;
    emit(seconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isClosed) return timer.cancel();
      final left = state - 1;
      emit(left < 0 ? 0 : left);
      if (left <= 0) timer.cancel();
    });
  }

  Future<ActionResult<void>> verify(String identifier, String code) =>
      runAction(() => _repository.verifyCode(identifier, code));

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}

/// Đặt mật khẩu mới bằng mã, hoặc đổi mật khẩu khi đang đăng nhập.
@injectable
class PasswordCubit extends Cubit<bool> {
  PasswordCubit(this._repository) : super(false);

  final PasswordRepository _repository;

  /// State = đang gửi.
  Future<ActionResult<void>> reset(String identifier, String code, String newPassword) =>
      _run(() => _repository.resetPassword(identifier, code, newPassword));

  Future<ActionResult<void>> change({required String currentPassword, required String newPassword}) =>
      _run(() => _repository.changePassword(currentPassword: currentPassword, newPassword: newPassword));

  Future<ActionResult<void>> _run(Future<void> Function() task) async {
    emit(true);
    final result = await runAction(task);
    if (!isClosed) emit(false);
    return result;
  }
}
