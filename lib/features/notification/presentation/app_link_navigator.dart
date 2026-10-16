import 'package:auto_route/auto_route.dart';

import '../../../core/di/injector.dart';
import '../../../core/enums/app_enums.dart';
import '../../../core/navigation/app_router.dart';
import '../../auth/domain/entities/session.dart';
import '../../auth/presentation/session/session_cubit.dart';
import '../../chat/presentation/chat_hub.dart';
import '../../home/data/models/product_response.dart';
import '../../inventory/domain/entities/inventory.dart';
import '../../auth/presentation/session/session_navigator.dart';
import '../services/app_link.dart';

/// Mở màn tương ứng với deep link từ email hoặc thông báo đẩy.
class AppLinkNavigator {
  const AppLinkNavigator(this._router, this._session);

  final StackRouter _router;
  final SessionCubit _session;

  Future<void> open(AppLink? link) async {
    if (link == null) return;
    final session = await _sessionReady();
    // Liên kết chia sẻ sản phẩm / cửa hàng: ai cũng xem được, không cần đăng nhập.
    switch (link) {
      case ProductLink(:final productId):
        await _router.push(ProductDetailFullRoute(product: ProductResponse(id: productId)));
        return;
      case StoreLink(:final storeId):
        await _router.push(StorePageRoute(storeId: storeId));
        return;
      default:
        break;
    }
    if (session == null) {
      // Chưa đăng nhập: link không có gì để mở ngoài màn đăng nhập.
      if (!_router.isRouteActive(LoginRoute.name)) {
        await _router.push(LoginRoute());
      }
      return;
    }
    switch (link) {
      case OrdersLink():
        if (!_router.isRouteActive(OrdersRoute.name)) {
          await _router.push(OrdersRoute());
        }
      case ReturnsLink():
        if (!_router.isRouteActive(ReturnsRoute.name)) {
          await _router.push(const ReturnsRoute());
        }
      case StoreReviewsLink():
        if (session.role.isStoreRole && !_router.isRouteActive(StoreReviewsRoute.name)) {
          await _router.push(const StoreReviewsRoute());
        }
      case ViolationsLink():
        if (session.role == Role.admin && !_router.isRouteActive(ViolationsRoute.name)) {
          await _router.push(const ViolationsRoute());
        }
      case CartLink():
        if (session.role == Role.user && !_router.isRouteActive(CartPageRoute.name)) {
          await _router.push(const CartPageRoute());
        }
      case CoinsLink():
        if (session.role == Role.user && !_router.isRouteActive(CoinsRoute.name)) {
          await _router.push(const CoinsRoute());
        }
      case StoreQuestionsLink():
        if (session.role.isStoreRole && !_router.isRouteActive(StoreQuestionsRoute.name)) {
          await _router.push(const StoreQuestionsRoute());
        }
      case ProductLink():
      case StoreLink():
        break; // đã mở ở trên
      case InventoryLink():
        // Chỉ chủ / quản lý xem được kho.
        if (session.role.isStoreManager && !_router.isRouteActive(InventoryRoute.name)) {
          await _router.push(InventoryRoute(initialFilter: StockFilter.low));
        }
      case NotificationsLink():
        if (!_router.isRouteActive(NotificationsRoute.name)) {
          await _router.push(const NotificationsRoute());
        }
      case StoreStatusLink():
        // Chủ cửa hàng: về màn theo dõi hồ sơ, hoặc vào khung làm việc nếu đã được duyệt.
        if (session.role == Role.storeOwner) {
          await SessionNavigator.resetToHome(_router, session);
        }
      case StoreRegistrationLink(:final storeId):
        if (session.role == Role.admin) {
          await _router.push(StoreApprovalDetailRoute(id: storeId));
        }
      case ChatLink(:final conversationId):
        // Admin không có chat; đang xem đúng cuộc đó thì không mở lại.
        if (session.role != Role.admin && !getIt<ChatHub>().isViewing(conversationId)) {
          await _router.push(ChatRoute(conversationId: conversationId));
        }
    }
  }

  /// Link mở app lúc khởi động: đợi màn chào khôi phục phiên và điều hướng xong.
  Future<Session?> _sessionReady() async {
    if (_session.state.status == SessionStatus.unknown) {
      await _session.stream.firstWhere((state) => state.status != SessionStatus.unknown);
    }
    for (var i = 0; i < 30 && _router.isRouteActive(SplashRoute.name); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    return _session.state.session;
  }
}
