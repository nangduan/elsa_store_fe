import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/navigation/app_router.dart';
import '../../../admin/presentation/screens/product_management_screen.dart';
import '../../../customer/presentation/customers_screen.dart';
import '../../../orders/presentation/screens/orders_screen.dart';
import '../widgets/menu_tab.dart';
import '../widgets/role_shell.dart';

/// Khung làm việc của nhân viên: quản lý khách hàng, tạo đơn mới, thêm / sửa sản phẩm (không được xoá).
/// Không có báo cáo, nhà cung cấp, khuyến mãi hay quản lý nhân sự.
@RoutePage()
class StaffShellScreen extends StatelessWidget {
  const StaffShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final router = context.router.root;
    return RoleShell(
      tabs: [
        ShellTab(
          label: 'Đơn hàng',
          icon: Icons.receipt_long_outlined,
          activeIcon: Icons.receipt_long_rounded,
          builder: (_) => const OrdersScreen(embedded: true),
        ),
        ShellTab(
          label: 'Sản phẩm',
          icon: Icons.inventory_2_outlined,
          activeIcon: Icons.inventory_2_rounded,
          builder: (_) => const ProductManagementScreen(),
        ),
        ShellTab(
          label: 'Khách hàng',
          icon: Icons.people_outline_rounded,
          activeIcon: Icons.people_rounded,
          builder: (_) => const CustomersScreen(embedded: true),
        ),
        ShellTab(
          label: 'Tài khoản',
          icon: Icons.person_outline_rounded,
          activeIcon: Icons.person_rounded,
          builder: (_) => MenuTab(
            title: 'Tài khoản',
            entries: [
              MenuEntry(
                label: 'Thông tin cửa hàng',
                icon: Icons.storefront_outlined,
                onTap: () => router.push(const StoreInfoRoute()),
              ),
              MenuEntry(
                label: 'Yêu cầu trả hàng',
                subtitle: 'Duyệt, từ chối, hoàn tiền',
                icon: Icons.assignment_return_outlined,
                onTap: () => router.push(const ReturnsRoute()),
              ),
              MenuEntry(
                label: 'Đánh giá của khách',
                subtitle: 'Xem và trả lời đánh giá sản phẩm',
                icon: Icons.reviews_outlined,
                onTap: () => router.push(const StoreReviewsRoute()),
              ),
              MenuEntry(
                label: 'Câu hỏi của khách',
                subtitle: 'Trả lời câu hỏi về sản phẩm',
                icon: Icons.contact_support_outlined,
                onTap: () => router.push(const StoreQuestionsRoute()),
              ),
              MenuEntry(
                label: 'Câu trả lời nhanh',
                subtitle: 'Mẫu tin nhắn hay dùng khi chat với khách',
                icon: Icons.bolt_rounded,
                onTap: () => router.push(const QuickRepliesRoute()),
              ),
              MenuEntry(
                label: 'Tuỳ chọn thông báo',
                subtitle: 'Bật / tắt tin đánh giá và câu hỏi mới',
                icon: Icons.tune_rounded,
                onTap: () => router.push(const NotificationSettingsRoute()),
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
