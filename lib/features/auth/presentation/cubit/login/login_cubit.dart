import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../../core/bloc/safe_emit.dart';
import '../../../../../core/network/app_exception.dart';
import '../../../data/models/login_request.dart';
import '../../../domain/entities/auth.dart';
import '../../../domain/usecases/login_use_case.dart';

part 'login_state.dart';
part 'login_cubit.freezed.dart';

class LoginCubit extends Cubit<LoginState> with SafeEmit<LoginState> {
  final LoginUseCase _login;

  LoginCubit(this._login) : super(LoginState());

  Future<void> login(LoginRequest request) async {
    emit(state.copyWith(status: LoginStatus.loading));
    try {
      final res = await _login.call(request);
      if (res.authenticated ?? false) {
        emit(state.copyWith(status: LoginStatus.success, authResponse: res));
      }
    } on AppException catch (e) {
      emit(
        state.copyWith(status: LoginStatus.failure, errorMessage: e.message),
      );
    }
  }
}
