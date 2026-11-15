import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/navigation/app_router.dart';
import '../../../admin/presentation/screens/product_management_screen.dart';
import '../../../customer/presentation/customers_screen.dart';
import '../../../orders/presentation/screens/orders_screen.dart';
import '../../../report/presentation/dashboard_tab.dart';
import '../widgets/menu_tab.dart';
import '../widgets/role_shell.dart';

/// Khung làm việc của chủ cửa hàng và quản lý: đủ quyền vận hành cửa hàng — báo cáo, sản phẩm, đơn hàng,
/// khách hàng, nhà cung cấp, khuyến mãi, nhân sự.
@RoutePage()
class StoreShellScreen extends StatelessWidget {
  const StoreShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final router = context.router.root;
    return RoleShell(
      tabs: [
        ShellTab(
          label: 'Tổng quan',
          icon: Icons.dashboard_outlined,
          activeIcon: Icons.dashboard_rounded,
          builder: (_) => DashboardTab(admin: false, onOpenApprovals: () {}),
        ),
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
          label: 'Thêm',
          icon: Icons.menu_rounded,
          activeIcon: Icons.menu_open_rounded,
          builder: (_) => MenuTab(
            title: 'Thêm',
            entries: [
              MenuEntry(
                label: 'Báo cáo',
                subtitle: 'Doanh thu, lợi nhuận, kênh bán, sản phẩm bán chạy, khách hàng',
                icon: Icons.insights_rounded,
                onTap: () => router.push(ReportsRoute()),
              ),
              MenuEntry(
                label: 'Danh mục sản phẩm',
                subtitle: 'Danh mục riêng của cửa hàng: danh mục cha và danh mục con',
                icon: Icons.category_outlined,
                onTap: () => router.push(const CategoryManagementRoute()),
              ),
              MenuEntry(
                label: 'Kho hàng',
                subtitle: 'Tồn kho, giá vốn, kiểm kê, thẻ kho',
                icon: Icons.warehouse_outlined,
                onTap: () => router.push(InventoryRoute()),
              ),
              MenuEntry(
                label: 'Nhập hàng',
                subtitle: 'Phiếu nhập từ nhà cung cấp, tự cộng kho và tính giá vốn',
                icon: Icons.move_to_inbox_outlined,
                onTap: () => router.push(const PurchaseOrdersRoute()),
              ),
              MenuEntry(
                label: 'Nhà cung cấp',
                icon: Icons.local_shipping_outlined,
                onTap: () => router.push(const SupplierManagementRoute()),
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
                label: 'Khuyến mãi',
                icon: Icons.local_offer_outlined,
                onTap: () => router.push(const PromotionManagementRoute()),
              ),
              MenuEntry(
                label: 'Nhân sự',
                subtitle: 'Tạo và quản lý tài khoản quản lý, nhân viên',
                icon: Icons.badge_outlined,
                onTap: () => router.push(const MembersRoute()),
              ),
              MenuEntry(
                label: 'Thông tin cửa hàng',
                icon: Icons.storefront_outlined,
                onTap: () => router.push(const StoreInfoRoute()),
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
