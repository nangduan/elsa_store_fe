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
import '../../../auth/domain/entities/session.dart';
import '../../../auth/presentation/session/session_cubit.dart';
import '../../../chat/presentation/chat_entry.dart';
import '../../../member/domain/entities/member.dart';
import '../../../member/domain/usecases/member_usecases.dart';
import '../../../notification/presentation/notification_setup_screen.dart';
import '../../../shell/presentation/widgets/menu_tab.dart';
import '../widgets/guest_account_view.dart';
import '../../../../core/utils/image_file_picker.dart';

@injectable
class ProfileCubit extends LoadCubit<Member> {
  ProfileCubit(this._profile);

  final GetMyProfile _profile;

  @override
  Future<void> load() => guard(_profile.call);

  /// Đổi / gỡ ảnh đại diện; thành công thì hồ sơ hiện ngay ảnh mới.
  Future<ActionResult<Member>> setAvatar(PickedImage? image) async {
    final result = await runAction(() => getIt<SetMyAvatar>()(image));
    if (result.isSuccess && !isClosed) emit(state.toSuccess(result.value!));
    return result;
  }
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

/// Ảnh đại diện có nút máy ảnh: chọn ảnh mới hoặc gỡ ảnh.
class _AvatarButton extends StatelessWidget {
  const _AvatarButton({required this.name, this.imageUrl});

  final String name;
  final String? imageUrl;

  Future<void> _change(BuildContext context) async {
    final cubit = context.read<ProfileCubit>();
    final hasImage = (imageUrl ?? '').isNotEmpty;
    final choice = await AppDialogs.choose<String>(
      context,
      title: 'Ảnh đại diện',
      choices: [
        const AppChoice(value: 'pick', label: 'Chọn ảnh mới', icon: Icons.photo_library_outlined),
        if (hasImage)
          const AppChoice(value: 'remove', label: 'Gỡ ảnh', icon: Icons.delete_outline_rounded, destructive: true),
      ],
    );
    if (choice == null || !context.mounted) return;
    PickedImage? image;
    if (choice == 'pick') {
      final picked = await getIt<ImageFilePicker>().pick(multiple: false);
      if (picked.isEmpty || !context.mounted) return;
      if (picked.first.tooLarge) {
        AppToast.error(context, 'Ảnh lớn hơn 5MB');
        return;
      }
      image = picked.first;
    }
    await AppAction.run(
      context,
      () => cubit.setAvatar(image),
      successMessage: image == null ? 'Đã gỡ ảnh đại diện' : 'Đã đổi ảnh đại diện',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Đổi ảnh đại diện',
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => _change(context),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AppAvatar(name: name, imageUrl: imageUrl, size: 76),
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.line),
                ),
                child: const Icon(Icons.photo_camera_outlined, size: 16, color: AppColors.inkSecondary),
              ),
            ),
          ],
        ),
      ),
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
                  BlocBuilder<ProfileCubit, LoadState<Member>>(
                    builder: (context, state) => _AvatarButton(
                      name: session.displayName,
                      imageUrl: state.data?.avatarUrl,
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
                    subtitle: const Text('Điểm danh mỗi ngày, nhận xu khi đơn hoàn thành'),
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
                    onTap: () => router.push(const CoinsRoute()),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.card_giftcard_rounded, color: AppColors.primary),
                    title: const Text('Mời bạn bè'),
                    subtitle: const Text('Bạn bè mua hàng, bạn nhận xu'),
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
                    onTap: () => router.push(const ReferralRoute()),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.storefront_outlined, color: AppColors.primary),
                    title: const Text('Cửa hàng đang theo dõi'),
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
                    onTap: () => router.push(const FollowingStoresRoute()),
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
