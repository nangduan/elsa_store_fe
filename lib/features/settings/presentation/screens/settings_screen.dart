import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/style/style.dart';
import '../../../auth/presentation/session/session_cubit.dart';
import '../../../notification/presentation/notification_setup_screen.dart';

/// Cài đặt của khách hàng: bảo mật tài khoản, nhận thông báo, thông tin ứng dụng.
@RoutePage()
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final signedIn = getIt<SessionCubit>().session != null;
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
              child: ListTile(
                leading: const Icon(Icons.password_rounded, color: AppColors.primary),
                title: const Text('Đổi mật khẩu'),
                subtitle: const Text('Đổi xong, các thiết bị khác sẽ bị đăng xuất'),
                trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
                onTap: () => context.router.push(const ChangePasswordRoute()),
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
