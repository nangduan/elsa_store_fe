import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/color/status_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/style/style.dart';
import '../../../../core/utils/validators.dart';
import 'password_cubits.dart';
import 'password_fields.dart';

/// Đổi mật khẩu khi đang đăng nhập (mọi vai trò). Các thiết bị khác bị đăng xuất; máy này giữ phiên bằng token mới.
@RoutePage()
class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => getIt<PasswordCubit>(), child: const _ChangePasswordView());
  }
}

class _ChangePasswordView extends StatefulWidget {
  const _ChangePasswordView();

  @override
  State<_ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends State<_ChangePasswordView> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    for (final c in [_current, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _validateNew(String? value) {
    final error = Validators.password(value);
    if (error != null) return error;
    return value == _current.text ? 'Mật khẩu mới phải khác mật khẩu hiện tại' : null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final result = await AppAction.run(
      context,
      () => context.read<PasswordCubit>().change(currentPassword: _current.text, newPassword: _password.text),
      successMessage: 'Đã đổi mật khẩu. Các thiết bị khác đã được đăng xuất.',
    );
    if (result.isSuccess && mounted) context.router.maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Đổi mật khẩu',
      body: Form(
        key: _form,
        child: ListView(
          padding: AppSpacing.page,
          children: [
            PasswordField(
              label: 'Mật khẩu hiện tại',
              controller: _current,
              autofocus: true,
              validator: (v) => Validators.required(v, 'Mật khẩu hiện tại'),
            ),
            const Gap(AppSpacing.sm),
            PasswordField(label: 'Mật khẩu mới', controller: _password, validator: _validateNew),
            const Gap(AppSpacing.sm),
            PasswordField(
              label: 'Nhập lại mật khẩu mới',
              controller: _confirm,
              validator: (v) => Validators.confirmPassword(v, _password.text),
              onSubmitted: (_) => _save(),
            ),
            const Gap(AppSpacing.md),
            BlocBuilder<PasswordCubit, bool>(
              builder: (context, saving) => AppButton(
                label: 'Đổi mật khẩu',
                icon: Icons.check_rounded,
                expand: true,
                loading: saving,
                onPressed: saving ? null : _save,
              ),
            ),
            const Gap(AppSpacing.md),
            const NoticeBanner(
              text: 'Sau khi đổi, mọi thiết bị khác đang đăng nhập tài khoản này sẽ bị đăng xuất; máy này vẫn giữ đăng nhập.',
              tone: StatusTone.info,
            ),
          ],
        ),
      ),
    );
  }
}
