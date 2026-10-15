import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/navigation/router_extensions.dart';
import '../../../../core/style/style.dart';
import '../../../../core/utils/formatters.dart';
import '../../../auth/domain/entities/session.dart';
import '../../../auth/presentation/session/session_cubit.dart';
import '../../../chat/presentation/chat_entry.dart';
import '../../../member/domain/entities/member.dart';
import '../../../member/domain/usecases/member_usecases.dart';
import '../../../notification/presentation/notification_setup_screen.dart';
import '../../../shell/presentation/widgets/menu_tab.dart';
import '../widgets/guest_account_view.dart';

@injectable
class ProfileCubit extends LoadCubit<Member> {
  ProfileCubit(this._profile);

  final GetMyProfile _profile;

  @override
  Future<void> load() => guard(_profile.call);
}

/// Tab Tài khoản của khách mua hàng. Khách chưa đăng nhập thấy lời mời đăng nhập / đăng ký / mở cửa hàng.
@RoutePage()
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionCubit, SessionState>(
      buildWhen: (previous, current) => previous.session?.userId != current.session?.userId,
      builder: (context, state) {
        final session = state.session;
        if (session == null) return const GuestAccountView();
        return BlocProvider(
          // Đổi tài khoản thì tải lại hồ sơ.
          key: ValueKey(session.userId),
          create: (_) => getIt<ProfileCubit>()..load(),
          child: _ProfileView(session: session),
        );
      },
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView({required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final router = context.rootRouter;
    return AppPage(
      title: 'Tài khoản',
      automaticallyImplyLeading: false,
      body: RefreshIndicator(
        onRefresh: context.read<ProfileCubit>().load,
        child: ListView(
          padding: AppSpacing.page,
          children: [
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 38,
                    backgroundColor: AppColors.primarySoft,
                    child: Text(
                      Fmt.initials(session.displayName),
                      style: AppTextStyles.headline.colored(AppColors.primary),
                    ),
                  ),
                  const Gap(AppSpacing.sm),
                  Text(session.displayName, style: AppTextStyles.title),
                  const Gap(AppSpacing.xxs),
                  StatusBadge(label: session.role.label),
                  const Gap(AppSpacing.md),
                  BlocBuilder<ProfileCubit, LoadState<Member>>(
                    builder: (context, state) {
                      final profile = state.data;
                      return Column(
                        children: [
                          InfoRow(label: 'Tên đăng nhập', value: session.username, icon: Icons.account_circle_outlined),
                          InfoRow(label: 'Email', value: profile?.email, icon: Icons.mail_outline_rounded),
                          InfoRow(label: 'Điện thoại', value: profile?.phone, icon: Icons.phone_outlined),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            const Gap(AppSpacing.md),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const ChatBadge(child: Icon(Icons.chat_bubble_outline_rounded, color: AppColors.primary)),
                    title: const Text('Tin nhắn'),
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
                    onTap: () => router.push(const ChatInboxRoute()),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.favorite_border_rounded, color: AppColors.primary),
                    title: const Text('Sản phẩm yêu thích'),
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
                    onTap: () => router.push(const WishlistRoute()),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.monetization_on_outlined, color: AppColors.primary),
                    title: const Text('Xu của tôi'),
                    subtitle: const Text('Nhận xu khi đơn hoàn thành, dùng xu giảm giá'),
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
                    onTap: () => router.push(const CoinsRoute()),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.assignment_return_outlined, color: AppColors.primary),
                    title: const Text('Trả hàng của tôi'),
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
                    onTap: () => router.push(const ReturnsRoute()),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.place_outlined, color: AppColors.primary),
                    title: const Text('Sổ địa chỉ'),
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
                    onTap: () => router.push(AddressBookRoute()),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.auto_awesome_rounded, color: AppColors.accent),
                    title: const Text('Trợ lý mua sắm AI'),
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
                    onTap: () => router.push(const ShoppingAssistantRoute()),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.notifications_none_rounded, color: AppColors.primary),
                    title: const Text('Thông báo'),
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
                    onTap: () => router.push(const NotificationsRoute()),
                  ),
                  // Chỉ hiện trên Android (tự kèm đường kẻ phía trên).
                  const NotificationSetupTile(),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.settings_outlined, color: AppColors.primary),
                    title: const Text('Cài đặt'),
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
                    onTap: () => router.push(const SettingsRoute()),
                  ),
                ],
              ),
            ),
            const Gap(AppSpacing.md),
            AppButton(
              label: 'Đăng xuất',
              variant: AppButtonVariant.dangerOutline,
              icon: Icons.logout_rounded,
              expand: true,
              onPressed: () => confirmLogout(context),
            ),
          ],
        ),
      ),
    );
  }
}
