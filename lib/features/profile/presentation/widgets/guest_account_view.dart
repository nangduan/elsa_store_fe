import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/navigation/router_extensions.dart';
import '../../../../core/style/style.dart';

/// Tab Tài khoản của khách chưa đăng nhập: đăng nhập, đăng ký, hoặc mở cửa hàng để bán hàng.
class GuestAccountView extends StatelessWidget {
  const GuestAccountView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Tài khoản',
      automaticallyImplyLeading: false,
      body: ListView(
        padding: AppSpacing.page,
        children: [
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                const AppIllustration(type: AppIllustrationType.login),
                const Gap(AppSpacing.sm),
                Text(
                  'Chào mừng đến Elsa Store',
                  style: AppTextStyles.title,
                  textAlign: TextAlign.center,
                ),
                const Gap(AppSpacing.xxs),
                Text(
                  'Bạn có thể xem sản phẩm thoải mái. Đăng nhập để dùng giỏ hàng, đặt hàng và theo dõi đơn.',
                  style: AppTextStyles.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const Gap(AppSpacing.lg),
                AppButton(
                  label: 'Đăng nhập',
                  expand: true,
                  onPressed: () => context.rootRouter.push(LoginRoute(popOnSuccess: true)),
                ),
                const Gap(AppSpacing.xs),
                AppButton.secondary(
                  label: 'Tạo tài khoản',
                  expand: true,
                  onPressed: () => context.rootRouter.push(const RegisterRoute()),
                ),
              ],
            ),
          ),
          const Gap(AppSpacing.md),
          AppCard(
            color: AppColors.primarySoft,
            borderColor: AppColors.primaryLight.withValues(alpha: 0.5),
            onTap: () => context.rootRouter.push(const StoreRegisterRoute()),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.storefront_rounded, color: AppColors.onPrimary),
                ),
                const Gap(AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Mở cửa hàng', style: AppTextStyles.bodyStrong),
                      Text(
                        'Bán hàng trên Elsa Store. Hồ sơ được quản trị viên xét duyệt.',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
