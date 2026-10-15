import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../notification/services/push_service.dart';
import '../../domain/entities/session.dart';
import 'session_cubit.dart';

/// Điều hướng theo phiên đăng nhập: vào khung làm việc của từng vai trò, đăng nhập khi cần và đăng xuất.
abstract final class SessionNavigator {
  /// Màn chính của vai trò. Khách chưa đăng nhập vào thẳng cửa hàng; chủ cửa hàng chưa được duyệt
  /// chỉ có màn theo dõi hồ sơ.
  static PageRouteInfo homeFor(Session? session) {
    if (session == null) return const MainBottomNavRoute();
    return switch (session.role) {
      Role.admin => const AdminShellRoute(),
      Role.storeOwner => session.needsStoreApproval ? const StoreStatusRoute() : const StoreShellRoute(),
      Role.storeManager => const StoreShellRoute(),
      Role.staff => const StaffShellRoute(),
      Role.user || Role.unknown => const MainBottomNavRoute(),
    };
  }

  static Future<void> goHome(StackRouter router, Session? session) =>
      router.replace(homeFor(session));

  /// Đưa người dùng tới màn chính của phiên hiện tại, xoá mọi màn phía sau.
  static Future<void> resetToHome(StackRouter router, Session? session) =>
      router.replaceAll([homeFor(session)]);

  /// Việc cần tài khoản (giỏ hàng, đơn hàng, tài khoản…): nếu chưa đăng nhập thì mở màn đăng nhập và
  /// trả `true` khi đã đăng nhập xong (khách hàng quay lại đúng chỗ đang làm).
  static Future<bool> ensureSignedIn(BuildContext context) async {
    final session = getIt<SessionCubit>();
    if (session.state.session != null) return true;
    final result = await context.router.root.push<bool>(LoginRoute(popOnSuccess: true));
    return result == true && session.state.session != null;
  }

  /// Gỡ thiết bị khỏi thông báo đẩy (khi còn token hợp lệ), xoá phiên rồi về cửa hàng ở chế độ khách.
  static Future<void> logout(BuildContext context) async {
    final router = context.router.root;
    await getIt<PushService>().detach();
    await getIt<SessionCubit>().logout();
    await router.replaceAll([const MainBottomNavRoute()]);
  }
}
