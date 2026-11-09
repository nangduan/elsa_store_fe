import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../../core/bloc/safe_emit.dart';
import '../../../../../core/network/app_exception.dart';
import '../../../data/models/register_request.dart';
import '../../../domain/usecases/register_use_case.dart';

part 'register_state.dart';
part 'register_cubit.freezed.dart';

class RegisterCubit extends Cubit<RegisterState> with SafeEmit<RegisterState> {
  final RegisterUseCase _register;

  RegisterCubit(this._register) : super(RegisterState());

  Future<void> register(RegisterRequest request) async {
    emit(state.copyWith(status: RegisterStatus.loading));
    try {
      await _register.call(request);
      emit(state.copyWith(status: RegisterStatus.success));
    } on AppException catch (e) {
      emit(
        state.copyWith(status: RegisterStatus.failure, errorMessage: e.message),
      );
    }
  }
}
