import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/bloc/load_state.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/style/style.dart';
import '../../../auth/domain/repositories/password_repository.dart';
import '../../../auth/presentation/session/session_cubit.dart';
import '../../../auth/presentation/session/session_navigator.dart';
import '../../../notification/presentation/notification_setup_screen.dart';

/// Xác nhận bằng mật khẩu rồi xoá tài khoản; thành công thì đăng xuất về cửa hàng ở chế độ khách.
Future<void> deleteAccount(BuildContext context) async {
  final password = await AppDialogs.sheet<String>(
    context,
    title: 'Xoá tài khoản',
    builder: (_) => const DeleteAccountForm(),
  );
  if (password == null || !context.mounted) return;
  final result = await AppAction.run(
    context,
    () => runAction(() => getIt<PasswordRepository>().deleteAccount(password)),
  );
  if (!result.isSuccess || !context.mounted) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  await SessionNavigator.logout(context);
  messenger?.showSnackBar(const SnackBar(content: Text('Đã xoá tài khoản. Cảm ơn bạn đã dùng Elsa Store.')));
}

/// Giải thích hậu quả và nhập lại mật khẩu; bấm xoá thì trả mật khẩu.
class DeleteAccountForm extends StatefulWidget {
  const DeleteAccountForm({super.key});

  @override
  State<DeleteAccountForm> createState() => _DeleteAccountFormState();
}

class _DeleteAccountFormState extends State<DeleteAccountForm> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Tên, email, số điện thoại, ảnh đại diện và sổ địa chỉ sẽ bị xoá; giỏ hàng, sản phẩm yêu thích, cửa hàng theo dõi '
          'và xu thưởng cũng mất. Đơn hàng đã mua được giữ ẩn danh cho sổ sách của cửa hàng. Không thể khôi phục.',
          style: AppTextStyles.bodySmall,
        ),
        const Gap(AppSpacing.sm),
        AppTextField(label: 'Mật khẩu hiện tại', controller: _password, obscure: true, autofocus: true),
        const Gap(AppSpacing.sm),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _password,
          builder: (context, value, _) => AppButton.danger(
            label: 'Xoá vĩnh viễn tài khoản',
            expand: true,
            onPressed: value.text.isEmpty ? null : () => Navigator.of(context).pop(value.text),
          ),
        ),
      ],
    );
  }
}

/// Cài đặt của khách hàng: bảo mật tài khoản, nhận thông báo, thông tin ứng dụng.
@RoutePage()
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = getIt<SessionCubit>().session;
    final signedIn = session != null;
    final customer = session?.role == Role.user;
    return AppPage(
      title: 'Cài đặt',
      body: ListView(
        padding: AppSpacing.page,
        children: [
          if (signedIn) ...[
            Text('Tài khoản', style: AppTextStyles.subtitle),
            const Gap(AppSpacing.xs),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.password_rounded, color: AppColors.primary),
                    title: const Text('Đổi mật khẩu'),
                    subtitle: const Text('Đổi xong, các thiết bị khác sẽ bị đăng xuất'),
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
                    onTap: () => context.router.push(const ChangePasswordRoute()),
                  ),
                  if (customer) ...[
                    const Divider(height: 1, indent: 56),
                    ListTile(
                      leading: const Icon(Icons.person_remove_outlined, color: AppColors.danger),
                      title: Text('Xoá tài khoản', style: AppTextStyles.body.colored(AppColors.danger)),
                      subtitle: const Text('Xoá thông tin cá nhân và đăng xuất khỏi mọi thiết bị'),
                      onTap: () => deleteAccount(context),
                    ),
                  ],
                ],
              ),
            ),
            const Gap(AppSpacing.md),
          ],
          Text('Thông báo', style: AppTextStyles.subtitle),
          const Gap(AppSpacing.xs),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.notifications_none_rounded, color: AppColors.primary),
                  title: const Text('Hộp thông báo'),
                  trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
                  onTap: () => context.router.push(const NotificationsRoute()),
                ),
                if (signedIn) ...[
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.tune_rounded, color: AppColors.primary),
                    title: const Text('Tuỳ chọn thông báo'),
                    subtitle: const Text('Chọn loại tin khuyến mãi, sản phẩm mới muốn nhận'),
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
                    onTap: () => context.router.push(const NotificationSettingsRoute()),
                  ),
                ],
                // Chỉ hiện trên Android (tự kèm đường kẻ phía trên).
                const NotificationSetupTile(),
              ],
            ),
          ),
          const Gap(AppSpacing.md),
          Text('Ứng dụng', style: AppTextStyles.subtitle),
          const Gap(AppSpacing.xs),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Elsa Store', style: AppTextStyles.bodyStrong),
                Text('Ứng dụng bán hàng thời trang — đồ án tốt nghiệp.', style: AppTextStyles.bodySmall),
                const Gap(AppSpacing.xs),
                InfoRow(label: 'Máy chủ', value: AppConfig.baseUrl, icon: Icons.dns_outlined),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
