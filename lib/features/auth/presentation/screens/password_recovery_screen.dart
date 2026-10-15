import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/color/status_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/style/style.dart';
import '../../../../core/utils/validators.dart';
import '../password/password_cubits.dart';

/// Quên mật khẩu — bước 1: nhập tên đăng nhập hoặc email, BE gửi mã 6 số tới email của tài khoản.
@RoutePage()
class PasswordRecoveryScreen extends StatelessWidget {
  const PasswordRecoveryScreen({super.key, this.initialIdentifier = ''});

  /// Điền sẵn từ ô tên đăng nhập của màn đăng nhập.
  final String initialIdentifier;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ResetCodeCubit>(),
      child: _RecoveryView(initialIdentifier: initialIdentifier),
    );
  }
}

class _RecoveryView extends StatefulWidget {
  const _RecoveryView({required this.initialIdentifier});

  final String initialIdentifier;

  @override
  State<_RecoveryView> createState() => _RecoveryViewState();
}

class _RecoveryViewState extends State<_RecoveryView> {
  final _form = GlobalKey<FormState>();
  late final _identifier = TextEditingController(text: widget.initialIdentifier.trim());

  @override
  void dispose() {
    _identifier.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    final identifier = _identifier.text.trim();
    final result = await AppAction.run(context, () => context.read<ResetCodeCubit>().send(identifier));
    if (!result.isSuccess || !mounted) return;
    await context.router.push(PasswordCodeRoute(
      identifier: identifier,
      resendAfterSeconds: result.value!.resendAfterSeconds,
      validMinutes: result.value!.validMinutes,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Quên mật khẩu',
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
                child: Icon(Icons.lock_reset_rounded, size: 36, color: AppColors.primary),
              ),
            ),
            const Gap(AppSpacing.md),
            Text('Khôi phục mật khẩu', style: AppTextStyles.headline, textAlign: TextAlign.center),
            const Gap(AppSpacing.xs),
            Text(
              'Nhập tên đăng nhập hoặc email của tài khoản. Chúng tôi sẽ gửi mã gồm 6 chữ số tới email đã đăng ký.',
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
            ),
            const Gap(AppSpacing.lg),
            AppTextField(
              label: 'Tên đăng nhập hoặc email',
              controller: _identifier,
              prefixIcon: Icons.person_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.send,
              autofocus: widget.initialIdentifier.isEmpty,
              validator: (v) => Validators.required(v, 'Tên đăng nhập hoặc email'),
              onSubmitted: (_) => _send(),
            ),
            const Gap(AppSpacing.md),
            AppButton(label: 'Gửi mã', icon: Icons.send_rounded, expand: true, onPressed: _send),
            const Gap(AppSpacing.md),
            const NoticeBanner(
              text: 'Tài khoản chưa có email thì không khôi phục qua email được — hãy nhờ chủ cửa hàng hoặc quản trị viên '
                  'hỗ trợ.',
              tone: StatusTone.neutral,
            ),
          ],
        ),
      ),
    );
  }
}
