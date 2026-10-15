import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/style/style.dart';
import '../../../core/utils/validators.dart';
import '../../auth/data/models/login_request.dart';
import '../../auth/domain/entities/session.dart';
import '../../auth/domain/usecases/login_use_case.dart';
import '../../auth/presentation/session/session_cubit.dart';
import '../../auth/presentation/session/session_navigator.dart';
import '../domain/usecases/store_usecases.dart';
import 'widgets/store_details_fields.dart';

/// Đăng ký mở cửa hàng: tạo tài khoản chủ cửa hàng cùng hồ sơ cửa hàng. Xong thì đăng nhập luôn và mở màn
/// theo dõi xét duyệt — cửa hàng chỉ bán được sau khi quản trị viên duyệt.
@RoutePage()
class StoreRegisterScreen extends StatefulWidget {
  const StoreRegisterScreen({super.key});

  @override
  State<StoreRegisterScreen> createState() => _StoreRegisterScreenState();
}

class _StoreRegisterScreenState extends State<StoreRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _details = StoreDetailsControllers();
  bool _submitting = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _confirm.dispose();
    _details.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false) || _submitting) return;
    setState(() => _submitting = true);
    try {
      await getIt<RegisterStore>()(
        username: _username.text,
        password: _password.text,
        details: _details.toDetails(),
      );
      final auth = await getIt<LoginUseCase>()(
        LoginRequest(username: _username.text.trim(), password: _password.text),
      );
      final session = Session.fromAuth(auth);
      getIt<SessionCubit>().signedIn(session);
      if (!mounted) return;
      AppToast.success(context, 'Đã gửi hồ sơ. Quản trị viên sẽ xét duyệt cửa hàng của bạn.');
      await SessionNavigator.resetToHome(context.router.root, session);
    } catch (error) {
      if (mounted) AppToast.error(context, AppException.from(error).message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Mở cửa hàng',
      body: Form(
        key: _formKey,
        child: ListView(
          padding: AppSpacing.page,
          children: [
            Text(
              'Bán hàng trên Elsa Store',
              style: AppTextStyles.headline,
            ),
            const Gap(AppSpacing.xxs),
            Text(
              'Tạo tài khoản chủ cửa hàng và gửi hồ sơ. Sau khi quản trị viên duyệt, bạn có thể thêm sản phẩm, '
              'tạo tài khoản quản lý và nhân viên.',
              style: AppTextStyles.bodySmall,
            ),
            const Gap(AppSpacing.lg),
            Text('Tài khoản đăng nhập', style: AppTextStyles.subtitle),
            const Gap(AppSpacing.sm),
            AppTextField(
              label: 'Tên đăng nhập',
              controller: _username,
              prefixIcon: Icons.account_circle_outlined,
              textInputAction: TextInputAction.next,
              validator: Validators.username,
            ),
            const Gap(AppSpacing.sm),
            AppTextField(
              label: 'Mật khẩu',
              controller: _password,
              obscure: true,
              prefixIcon: Icons.lock_outline_rounded,
              textInputAction: TextInputAction.next,
              validator: Validators.password,
            ),
            const Gap(AppSpacing.sm),
            AppTextField(
              label: 'Nhập lại mật khẩu',
              controller: _confirm,
              obscure: true,
              prefixIcon: Icons.lock_outline_rounded,
              textInputAction: TextInputAction.next,
              validator: (v) => Validators.confirmPassword(v, _password.text),
            ),
            const Gap(AppSpacing.lg),
            Text('Thông tin cửa hàng', style: AppTextStyles.subtitle),
            const Gap(AppSpacing.sm),
            StoreDetailsFields(controllers: _details),
            const Gap(AppSpacing.xl),
            AppButton(
              label: 'Gửi đăng ký',
              icon: Icons.send_rounded,
              loading: _submitting,
              expand: true,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
