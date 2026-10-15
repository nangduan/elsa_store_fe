import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/component/state_views.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/navigation/router_extensions.dart';
import '../../../../core/text/app_strings.dart';
import '../session/session_cubit.dart';

/// Màn cần tài khoản: khách chưa đăng nhập thấy lời mời đăng nhập thay vì màn thật (và màn thật cũng chưa được
/// dựng nên không gọi API). Đăng nhập xong thì tự hiện màn thật.
class SignedInGate extends StatelessWidget {
  const SignedInGate({
    super.key,
    required this.child,
    required this.title,
    required this.message,
    this.icon = Icons.lock_outline_rounded,
  });

  final Widget child;
  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionCubit, SessionState>(
      buildWhen: (previous, current) =>
          (previous.session == null) != (current.session == null),
      builder: (context, state) {
        if (state.session != null) return child;
        return Scaffold(
          appBar: AppBar(title: Text(title)),
          body: LoginPromptView(
            title: AppStrings.login,
            message: message,
            icon: icon,
            onLogin: () => context.rootRouter.push(LoginRoute(popOnSuccess: true)),
            onRegister: () => context.rootRouter.push(const RegisterRoute()),
          ),
        );
      },
    );
  }
}
