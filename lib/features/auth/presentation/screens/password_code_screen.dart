import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/style/style.dart';
import '../password/password_cubits.dart';

/// Quên mật khẩu — bước 2: nhập mã 6 số trong email. Đủ 6 số thì tự kiểm tra; gửi lại được sau thời gian chờ.
@RoutePage()
class PasswordCodeScreen extends StatelessWidget {
  const PasswordCodeScreen({
    super.key,
    required this.identifier,
    this.resendAfterSeconds = 60,
    this.validMinutes = 10,
  });

  final String identifier;
  final int resendAfterSeconds;
  final int validMinutes;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ResetCodeCubit>()..startCooldown(resendAfterSeconds),
      child: _CodeView(identifier: identifier, validMinutes: validMinutes),
    );
  }
}

class _CodeView extends StatefulWidget {
  const _CodeView({required this.identifier, required this.validMinutes});

  final String identifier;
  final int validMinutes;

  @override
  State<_CodeView> createState() => _CodeViewState();
}

class _CodeViewState extends State<_CodeView> {
  final _code = TextEditingController();
  String? _error;
  bool _checking = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final code = _code.text.trim();
    if (_checking) return;
    if (code.length != 6) {
      setState(() => _error = 'Mã gồm 6 chữ số');
      return;
    }
    setState(() {
      _checking = true;
      _error = null;
    });
    final result = await context.read<ResetCodeCubit>().verify(widget.identifier, code);
    if (!mounted) return;
    setState(() {
      _checking = false;
      _error = result.error;
    });
    if (result.isSuccess) {
      await context.router.push(NewPasswordRoute(identifier: widget.identifier, code: code));
    }
  }

  Future<void> _resend() async {
    final result = await AppAction.run(
      context,
      () => context.read<ResetCodeCubit>().send(widget.identifier),
      successMessage: 'Đã gửi mã mới',
    );
    if (result.isSuccess && mounted) {
      _code.clear();
      setState(() => _error = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Nhập mã xác nhận',
      body: ListView(
        padding: AppSpacing.page,
        children: [
          const Gap(AppSpacing.md),
          const Center(
            child: CircleAvatar(
              radius: 36,
              backgroundColor: AppColors.primarySoft,
              child: Icon(Icons.mark_email_read_outlined, size: 36, color: AppColors.primary),
            ),
          ),
          const Gap(AppSpacing.md),
          Text(
            'Nếu tài khoản "${widget.identifier}" có email, mã gồm 6 chữ số vừa được gửi tới email đó. '
            'Mã có hiệu lực trong ${widget.validMinutes} phút.',
            style: AppTextStyles.bodySmall,
            textAlign: TextAlign.center,
          ),
          const Gap(AppSpacing.lg),
          TextField(
            controller: _code,
            autofocus: true,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: AppTextStyles.headline.copyWith(letterSpacing: 12),
            decoration: InputDecoration(
              counterText: '',
              hintText: '••••••',
              errorText: _error,
              filled: true,
              fillColor: AppColors.surfaceSunk,
              border: const OutlineInputBorder(borderRadius: AppRadius.mdAll, borderSide: BorderSide.none),
            ),
            onChanged: (value) {
              if (_error != null) setState(() => _error = null);
              if (value.length == 6) _verify();
            },
          ),
          const Gap(AppSpacing.md),
          AppButton(
            label: 'Tiếp tục',
            icon: Icons.arrow_forward_rounded,
            expand: true,
            loading: _checking,
            onPressed: _checking ? null : _verify,
          ),
          const Gap(AppSpacing.sm),
          BlocBuilder<ResetCodeCubit, int>(
            builder: (context, wait) => Center(
              child: AppButton.text(
                label: wait > 0 ? 'Gửi lại mã sau ${wait}s' : 'Gửi lại mã',
                icon: Icons.refresh_rounded,
                onPressed: wait > 0 ? null : _resend,
              ),
            ),
          ),
          const Gap(AppSpacing.xs),
          Text(
            'Không thấy email? Kiểm tra thư mục Spam / Quảng cáo. Nhập sai 5 lần thì mã hết hiệu lực, hãy gửi lại mã.',
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
