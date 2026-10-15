import 'package:dio/dio.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/network/network_status.dart';
import 'package:flutter_skeleton/core/network/session_events.dart';
import 'package:flutter_skeleton/core/storage/token_storage.dart';
import 'package:flutter_skeleton/features/admin/data/datasources/product_api.dart';
import 'package:flutter_skeleton/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_skeleton/features/auth/presentation/session/session_cubit.dart';
import 'package:flutter_skeleton/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:flutter_skeleton/features/home/presentation/cubit/home_cubit.dart';
import 'package:flutter_skeleton/features/notification/domain/repositories/notification_repository.dart';
import 'package:flutter_skeleton/features/notification/presentation/notification_badge_cubit.dart';
import 'package:flutter_skeleton/features/notification/presentation/notifications_screen.dart';
import 'package:flutter_skeleton/features/notification/services/deep_link_service.dart';
import 'package:flutter_skeleton/features/notification/services/notification_events.dart';
import 'package:flutter_skeleton/features/notification/services/push_service.dart';
import 'package:flutter_skeleton/features/orders/presentation/cubit/order_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('đồ thị DI dựng được và resolve được các đối tượng chính', () async {
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();

    // Hạ tầng dùng chung
    expect(getIt<Dio>().options.baseUrl, isNotEmpty);
    expect(getIt<Dio>().interceptors.length, greaterThanOrEqualTo(3));
    getIt<TokenStorage>();
    getIt<SessionEvents>();
    getIt<NetworkStatus>();

    // Phiên và thông báo
    getIt<AuthRepository>();
    getIt<SessionCubit>();
    getIt<NotificationRepository>();
    getIt<NotificationBadgeCubit>();
    getIt<NotificationsCubit>();
    getIt<NotificationEvents>();
    getIt<DeepLinkService>();
    getIt<PushService>();

    // Các feature cũ vẫn còn được đăng ký sau khi đổi cấu trúc thư mục
    getIt<CartCubit>();
    getIt<HomeCubit>();
    getIt<OrdersCubit>();
    getIt<AdminProductApi>();
  });
}
