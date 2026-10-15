import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/style/style.dart';
import '../../../../core/text/text.dart';
import '../../../auth/presentation/session/session_cubit.dart';
import '../../../auth/presentation/session/session_navigator.dart';
import '../../../chat/presentation/chat_entry.dart';
import '../../../notification/presentation/notification_bell.dart';
import '../../../notification/presentation/notification_setup_screen.dart';

/// Một mục trong tab "Thêm".
class MenuEntry {
  const MenuEntry({required this.label, required this.icon, required this.onTap, this.subtitle});

  final String label;
  final String? subtitle;
  final IconData icon;
  final VoidCallback onTap;
}

/// Hỏi xác nhận rồi đăng xuất, quay về cửa hàng ở chế độ khách.
Future<void> confirmLogout(BuildContext context) async {
  final ok = await AppDialogs.confirm(
    context,
    title: AppStrings.logoutTitle,
    message: AppStrings.logoutMessage,
    confirmLabel: AppStrings.logout,
    icon: Icons.logout_rounded,
  );
  if (ok && context.mounted) await SessionNavigator.logout(context);
}

/// Tab tài khoản: hồ sơ người đăng nhập, các chức năng của vai trò và nút đăng xuất.
class MenuTab extends StatelessWidget {
  const MenuTab({super.key, required this.title, required this.entries});

  final String title;
  final List<MenuEntry> entries;

  @override
  Widget build(BuildContext context) {
    final session = getIt<SessionCubit>().session;
    final storeName = session?.store?.name;
    return AppPage(
      title: title,
      // Quản trị viên không có chat.
      actions: [if (session?.role != Role.admin) const ChatInboxButton(), const NotificationBell()],
      body: ListView(
        padding: AppSpacing.page,
        children: [
          AppCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.primarySoft,
                  child: const Icon(Icons.person_rounded, color: AppColors.primary),
                ),
                const Gap(AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(session?.displayName ?? '', style: AppTextStyles.subtitle),
                      Text(
                        [session?.role.label ?? '', if ((storeName ?? '').isNotEmpty) storeName!].join(' · '),
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Gap(AppSpacing.md),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < entries.length; i++) ...[
                  if (i > 0) const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: Icon(entries[i].icon, color: AppColors.primary),
                    title: Text(entries[i].label),
                    subtitle: entries[i].subtitle == null ? null : Text(entries[i].subtitle!),
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
                    onTap: entries[i].onTap,
                  ),
                ],
                if (entries.isNotEmpty) const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.password_rounded, color: AppColors.primary),
                  title: const Text('Đổi mật khẩu'),
                  trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
                  onTap: () => context.router.root.push(const ChangePasswordRoute()),
                ),
                // Chỉ hiện trên Android: thiết lập để vẫn nhận thông báo khi đã vuốt tắt app.
                const NotificationSetupTile(),
              ],
            ),
          ),
          const Gap(AppSpacing.md),
          AppButton(
            label: AppStrings.logout,
            variant: AppButtonVariant.dangerOutline,
            icon: Icons.logout_rounded,
            expand: true,
            onPressed: () => confirmLogout(context),
          ),
        ],
      ),
    );
  }
}
