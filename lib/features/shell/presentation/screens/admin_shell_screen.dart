import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/component/component.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../member/presentation/accounts_screen.dart';
import '../../../notification/presentation/notification_bell.dart';
import '../../../report/presentation/dashboard_tab.dart';
import '../../../store/presentation/store_approvals_screen.dart';
import '../widgets/menu_tab.dart';
import '../widgets/role_shell.dart';

/// Khung làm việc của quản trị viên: xét duyệt cửa hàng, quản lý tài khoản và danh mục; xem đơn hàng và báo cáo
/// (chỉ xem, không sửa dữ liệu của cửa hàng).
@RoutePage()
class AdminShellScreen extends StatelessWidget {
  const AdminShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final router = context.router.root;
    return RoleShell(
      tabs: [
        ShellTab(
          label: 'Tổng quan',
          icon: Icons.dashboard_outlined,
          activeIcon: Icons.dashboard_rounded,
          builder: (_) => DashboardTab(
            admin: true,
            onOpenApprovals: () => router.push(const StoreApprovalsRoute()),
          ),
        ),
        ShellTab(
          label: 'Xét duyệt',
          icon: Icons.fact_check_outlined,
          activeIcon: Icons.fact_check_rounded,
          builder: (_) => const AppPage(
            title: 'Xét duyệt cửa hàng',
            actions: [NotificationBell()],
            body: StoreApprovalsView(),
          ),
        ),
        ShellTab(
          label: 'Tài khoản',
          icon: Icons.manage_accounts_outlined,
          activeIcon: Icons.manage_accounts_rounded,
          builder: (_) => const AppPage(
            title: 'Tài khoản',
            actions: [NotificationBell()],
            body: AccountsView(),
          ),
        ),
        ShellTab(
          label: 'Thêm',
          icon: Icons.menu_rounded,
          activeIcon: Icons.menu_open_rounded,
          builder: (_) => MenuTab(
            title: 'Thêm',
            entries: [
              MenuEntry(
                label: 'Danh mục sản phẩm',
                subtitle: 'Danh mục dùng chung cho mọi cửa hàng',
                icon: Icons.category_outlined,
                onTap: () => router.push(const CategoryManagementRoute()),
              ),
              MenuEntry(
                label: 'Đơn hàng',
                subtitle: 'Xem đơn hàng toàn hệ thống',
                icon: Icons.receipt_long_rounded,
                onTap: () => router.push(OrdersRoute()),
              ),
              MenuEntry(
                label: 'Báo cáo',
                subtitle: 'Doanh thu và sản phẩm toàn hệ thống',
                icon: Icons.insights_rounded,
                onTap: () => router.push(ReportsRoute()),
              ),
              MenuEntry(
                label: 'Banner trang chủ',
                subtitle: 'Băng chuyền khuyến mãi ở đầu trang chủ',
                icon: Icons.view_carousel_outlined,
                onTap: () => router.push(const BannerManagementRoute()),
              ),
              MenuEntry(
                label: 'Báo cáo vi phạm',
                subtitle: 'Khách báo cáo sản phẩm vi phạm',
                icon: Icons.flag_outlined,
                onTap: () => router.push(const ViolationsRoute()),
              ),
              MenuEntry(
                label: 'Thông báo',
                icon: Icons.notifications_none_rounded,
                onTap: () => router.push(const NotificationsRoute()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
