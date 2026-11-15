import 'package:auto_route/auto_route.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';

import '../../features/admin/presentation/screens/category_management_screen.dart';
import '../../features/admin/presentation/screens/product_management_screen.dart';
import '../../features/admin/presentation/screens/product_variant_management_screen.dart';
import '../../features/promotion/domain/entities/promotion.dart';
import '../../features/promotion/presentation/promotion_form_screen.dart';
import '../../features/promotion/presentation/promotions_screen.dart';
import '../../features/admin/presentation/screens/supplier_management_screen.dart';
import '../../features/home/data/models/product_response.dart';
import '../../features/cart/presentation/screens/cart_screen.dart';
import '../../features/orders/presentation/screens/orders_screen.dart';
import '../../features/ai/presentation/shopping_assistant_screen.dart';
import '../../features/chat/domain/entities/chat.dart';
import '../../features/chat/presentation/chat/chat_screen.dart';
import '../../features/chat/presentation/inbox/chat_inbox_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/new_password_screen.dart';
import '../../features/auth/presentation/screens/password_code_screen.dart';
import '../../features/auth/presentation/screens/password_recovery_screen.dart';
import '../../features/auth/presentation/password/change_password_screen.dart';
import '../../features/checkout/domain/entities/checkout.dart';
import '../../features/checkout/presentation/address/address_book_screen.dart';
import '../../features/checkout/presentation/address/address_form_screen.dart';
import '../../features/checkout/presentation/checkout_screen.dart';
import '../../features/checkout/presentation/payment/order_result_screen.dart';
import '../../features/checkout/presentation/payment/vnpay_flow.dart';
import '../../features/orders/data/models/order_response.dart';
import '../../features/notification/presentation/notification_setup_screen.dart';
import '../../features/notification/presentation/notifications_screen.dart';
import '../../features/product/presentation/screens/product_detail_full_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/shell/presentation/screens/main_bottom_nav.dart';
import '../../features/customer/presentation/customer_form_screen.dart';
import '../../features/compare/compare.dart';
import '../../features/customer/presentation/customer_segments_screen.dart';
import '../../features/customer/presentation/customers_screen.dart';
import '../../features/customer/domain/entities/customer.dart';
import '../../features/member/presentation/accounts_screen.dart';
import '../../features/member/presentation/member_form_screen.dart';
import '../../features/member/presentation/members_screen.dart';
import '../../features/orders/presentation/screens/create_order_screen.dart';
import '../../features/orders/presentation/screens/order_detail_screen.dart';
import '../../features/report/presentation/reports_screen.dart';
import '../../features/wishlist/wishlist_screen.dart';
import '../../features/notification/presentation/notification_settings_screen.dart';
import '../../features/violation/violations_screen.dart';
import '../../features/home/data/banners_data.dart';
import '../../features/home/presentation/banner_management_screen.dart';
import '../../features/chat/presentation/quick_replies_screen.dart';
import '../../features/question/presentation/product_questions_screen.dart';
import '../../features/question/presentation/store_questions_screen.dart';
import '../../features/review/presentation/product_reviews_screen.dart';
import '../../features/review/presentation/store_reviews_screen.dart';
import '../../features/inventory/domain/entities/inventory.dart';
import '../../features/inventory/presentation/inventory_screen.dart';
import '../../features/inventory/presentation/purchase_order_detail_screen.dart';
import '../../features/inventory/presentation/purchase_order_editor_screen.dart';
import '../../features/inventory/presentation/purchase_orders_screen.dart';
import '../../features/inventory/presentation/stock_history_screen.dart';
import '../../features/shell/presentation/screens/admin_shell_screen.dart';
import '../../features/shell/presentation/screens/staff_shell_screen.dart';
import '../../features/shell/presentation/screens/store_shell_screen.dart';
import '../../features/store/domain/entities/store.dart';
import '../../features/store/presentation/store_approval_detail_screen.dart';
import '../../features/store/presentation/store_approvals_screen.dart';
import '../../features/store/presentation/store_info_screen.dart';
import '../../features/store/presentation/store_page_screen.dart';
import '../../features/coins/coins_screen.dart';
import '../../features/admin/presentation/screens/product_import_screen.dart';
import '../../features/referral/referral_screen.dart';
import '../../features/store/presentation/following_stores_screen.dart';
import '../../features/product_images/presentation/product_images_screen.dart';
import '../../features/returns/presentation/return_detail_screen.dart';
import '../../features/returns/presentation/return_form_screen.dart';
import '../../features/returns/presentation/returns_screen.dart';
import '../../features/store/presentation/store_register_screen.dart';
import '../../features/store/presentation/store_resubmit_screen.dart';
import '../../features/store/presentation/store_status_screen.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(
      page: SplashRoute.page,
      path: '/${SplashRoute.name}',
      initial: true,
    ),
    AutoRoute(page: OrdersRoute.page, path: '/${OrdersRoute.name}'),
    AutoRoute(
      page: CategoryManagementRoute.page,
      path: '/${CategoryManagementRoute.name}',
    ),
    AutoRoute(
      page: SupplierManagementRoute.page,
      path: '/${SupplierManagementRoute.name}',
    ),
    AutoRoute(
      page: ProductManagementRoute.page,
      path: '/${ProductManagementRoute.name}',
    ),
    AutoRoute(
      page: ProductVariantManagementRoute.page,
      path: '/${ProductVariantManagementRoute.name}',
    ),
    AutoRoute(
      page: PromotionManagementRoute.page,
      path: '/${PromotionManagementRoute.name}',
    ),
    AutoRoute(page: PromotionFormRoute.page, path: '/promotions/form'),
    AutoRoute(page: RegisterRoute.page, path: '/${RegisterRoute.name}'),
    AutoRoute(page: LoginRoute.page, path: '/${LoginRoute.name}'),
    AutoRoute(page: ChangePasswordRoute.page, path: '/change-password'),
    AutoRoute(
      page: PasswordRecoveryRoute.page,
      path: '/${PasswordRecoveryRoute.name}-recovery',
    ),
    AutoRoute(
      page: PasswordCodeRoute.page,
      path: '/${PasswordCodeRoute.name}-code',
    ),
    AutoRoute(
      page: NewPasswordRoute.page,
      path: '/${NewPasswordRoute.name}-password',
    ),
    AutoRoute(
      page: MainBottomNavRoute.page,
      path: '/${MainBottomNavRoute.name}',
    ),
    AutoRoute(
      page: ProductDetailFullRoute.page,
      path: '/${ProductDetailFullRoute.name}-detail-full',
    ),
    AutoRoute(page: CartPageRoute.page, path: '/cart'),
    AutoRoute(page: CheckoutRoute.page, path: '/checkout'),
    AutoRoute(page: AddressBookRoute.page, path: '/addresses'),
    AutoRoute(page: AddressFormRoute.page, path: '/addresses/form'),
    AutoRoute(page: VnPayRoute.page, path: '/payment/vnpay'),
    AutoRoute(page: OrderResultRoute.page, path: '/order-result'),
    AutoRoute(page: SearchRoute.page, path: '/${SearchRoute.name}'),
    AutoRoute(page: SettingsRoute.page, path: '/${SettingsRoute.name}'),
    AutoRoute(page: ProfileRoute.page, path: '/${ProfileRoute.name}'),
    // Nhắn tin khách <-> cửa hàng và trợ lý AI
    AutoRoute(page: ChatRoute.page, path: '/chat/:id'),
    AutoRoute(page: ChatInboxRoute.page, path: '/chats'),
    AutoRoute(page: ShoppingAssistantRoute.page, path: '/assistant'),
    AutoRoute(page: HomeRoute.page, path: '/${HomeRoute.name}'),
    // Khung làm việc theo vai trò
    AutoRoute(page: AdminShellRoute.page, path: '/admin'),
    AutoRoute(page: StoreShellRoute.page, path: '/store'),
    AutoRoute(page: StaffShellRoute.page, path: '/staff'),
    // Cửa hàng: đăng ký, theo dõi xét duyệt, thông tin
    AutoRoute(page: StoreRegisterRoute.page, path: '/store-register'),
    AutoRoute(page: StoreStatusRoute.page, path: '/store-status'),
    AutoRoute(page: StoreResubmitRoute.page, path: '/store-resubmit'),
    AutoRoute(page: StoreInfoRoute.page, path: '/store-info'),
    AutoRoute(page: StoreApprovalsRoute.page, path: '/store-approvals'),
    AutoRoute(page: StoreApprovalDetailRoute.page, path: '/store-approvals/:id'),
    // Nhân sự, tài khoản, khách hàng
    AutoRoute(page: MembersRoute.page, path: '/members'),
    AutoRoute(page: MemberFormRoute.page, path: '/members/new'),
    AutoRoute(page: AccountsRoute.page, path: '/accounts'),
    AutoRoute(page: CustomersRoute.page, path: '/customers'),
    AutoRoute(page: CustomerFormRoute.page, path: '/customers/form'),
    // Đơn hàng và báo cáo
    AutoRoute(page: OrderDetailRoute.page, path: '/orders/:id'),
    AutoRoute(page: CreateOrderRoute.page, path: '/orders-new'),
    AutoRoute(page: ReportsRoute.page, path: '/reports'),
    AutoRoute(page: WishlistRoute.page, path: '/wishlist'),
    AutoRoute(page: ProductReviewsRoute.page, path: '/products/reviews'),
    AutoRoute(page: StoreReviewsRoute.page, path: '/store-reviews'),
    AutoRoute(page: ProductQuestionsRoute.page, path: '/products/questions'),
    AutoRoute(page: StoreQuestionsRoute.page, path: '/store-questions'),
    AutoRoute(page: NotificationSettingsRoute.page, path: '/notification-settings'),
    AutoRoute(page: ViolationsRoute.page, path: '/violations'),
    AutoRoute(page: BannerManagementRoute.page, path: '/banners'),
    AutoRoute(page: BannerFormRoute.page, path: '/banners/form'),
    AutoRoute(page: QuickRepliesRoute.page, path: '/quick-replies'),
    AutoRoute(page: ReturnsRoute.page, path: '/returns'),
    AutoRoute(page: ReturnFormRoute.page, path: '/returns/new'),
    AutoRoute(page: ReturnDetailRoute.page, path: '/returns/:id'),
    AutoRoute(page: StorePageRoute.page, path: '/shops/:storeId'),
    AutoRoute(page: ProductImagesRoute.page, path: '/product-images'),
    AutoRoute(page: CoinsRoute.page, path: '/coins'),
    AutoRoute(page: ProductImportRoute.page, path: '/products/import'),
    AutoRoute(page: ReferralRoute.page, path: '/referrals'),
    AutoRoute(page: CustomerSegmentsRoute.page, path: '/customer-segments'),
    AutoRoute(page: CompareRoute.page, path: '/compare'),
    AutoRoute(page: FollowingStoresRoute.page, path: '/following-stores'),
    // Kho hàng và nhập hàng
    AutoRoute(page: InventoryRoute.page, path: '/inventory'),
    AutoRoute(page: StockHistoryRoute.page, path: '/inventory/history'),
    AutoRoute(page: PurchaseOrdersRoute.page, path: '/purchase-orders'),
    AutoRoute(page: PurchaseOrderEditorRoute.page, path: '/purchase-orders/edit'),
    AutoRoute(page: PurchaseOrderDetailRoute.page, path: '/purchase-orders/detail'),
    AutoRoute(
      page: NotificationsRoute.page,
      path: '/${NotificationsRoute.name}',
    ),
    AutoRoute(page: NotificationSetupRoute.page, path: '/notification-setup'),
  ];
}
