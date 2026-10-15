import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/style/style.dart';
import '../../../../core/utils/validators.dart';
import '../password/password_cubits.dart';
import '../password/password_fields.dart';

/// Quên mật khẩu — bước 3: đặt mật khẩu mới rồi quay về màn đăng nhập.
@RoutePage()
class NewPasswordScreen extends StatelessWidget {
  const NewPasswordScreen({super.key, required this.identifier, required this.code});

  final String identifier;
  final String code;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PasswordCubit>(),
      child: _NewPasswordView(identifier: identifier, code: code),
    );
  }
}

class _NewPasswordView extends StatefulWidget {
  const _NewPasswordView({required this.identifier, required this.code});

  final String identifier;
  final String code;

  @override
  State<_NewPasswordView> createState() => _NewPasswordViewState();
}

class _NewPasswordViewState extends State<_NewPasswordView> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final result = await AppAction.run(
      context,
      () => context.read<PasswordCubit>().reset(widget.identifier, widget.code, _password.text),
      successMessage: 'Đã đặt lại mật khẩu. Hãy đăng nhập bằng mật khẩu mới.',
    );
    if (!result.isSuccess || !mounted) return;
    final router = context.router;
    // Về màn đăng nhập đã mở luồng này (giữ nguyên chỗ quay lại sau khi đăng nhập); không có thì mở mới.
    if (router.stackData.any((r) => r.name == LoginRoute.name)) {
      router.popUntilRouteWithName(LoginRoute.name);
    } else {
      await router.replace(LoginRoute());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Mật khẩu mới',
      body: Form(
        key: _form,
        child: ListView(
          padding: AppSpacing.page,
          children: [
            const Gap(AppSpacing.md),
            const Center(
              child: CircleAvatar(
                radius: 36,
                backgroundColor: AppColors.primarySoft,
                child: Icon(Icons.password_rounded, size: 36, color: AppColors.primary),
              ),
            ),
            const Gap(AppSpacing.md),
            Text(
              'Đặt mật khẩu mới cho tài khoản "${widget.identifier}". Sau khi đổi, mọi thiết bị đang đăng nhập tài khoản này '
              'sẽ bị đăng xuất.',
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
            ),
            const Gap(AppSpacing.lg),
            PasswordField(label: 'Mật khẩu mới', controller: _password, validator: Validators.password),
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
                label: 'Đặt lại mật khẩu',
                icon: Icons.check_rounded,
                expand: true,
                loading: saving,
                onPressed: saving ? null : _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
